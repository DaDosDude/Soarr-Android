// Soarr for Android: the same core as Soarr on Sailfish OS (ApiClient, ServiceManager, SecretStore, mDNS,
// LinkHandler, LogBuffer) and its JavaScript logic; a Qt Quick Controls (Material) interface instead of Silica.
#include <QDebug>
#include <QGuiApplication>
#include <QLoggingCategory>
#include <QQmlComponent>
#include <QQmlEngine>
#include <QQmlContext>
#include <QQuickStyle>
#include <QScopedPointer>
#include <QQuickWindow>
#include <QTimer>
#ifdef SOARR_WEBVIEW
#include <QtWebView>
#endif

#include "apiclient.h"
#include "linkhandler.h"
#include "logbuffer.h"
#include "networkfactory.h"
#include "servicemanager.h"
#include "silica.h"

#ifdef Q_OS_ANDROID
#include <QJniEnvironment>
#include <QJniObject>
#include <QtCore/qnativeinterface.h>
#include <QCoreApplication>

// Android drops multicast packets unless the app holds a Wi-Fi multicast lock: Soarr's own mDNS lookup of .local
// names needs the answers. Held only while Soarr is in the foreground (it costs battery).
// Links from other apps (SoarrActivity.java): handed to the LinkHandler on Qt's thread
static LinkHandler *g_links = nullptr;
static void JNICALL linkReceived(JNIEnv *, jclass, jstring link)
{
    const QString s = QJniObject(link).toString();
    if (g_links)
        QMetaObject::invokeMethod(g_links, [s]() { if (g_links) g_links->open(QStringList() << s); }, Qt::QueuedConnection);
}
static void startLinks(LinkHandler *links)
{
    g_links = links;
    QJniEnvironment env;
    const JNINativeMethod methods[] = { { "linkReceived", "(Ljava/lang/String;)V", reinterpret_cast<void *>(linkReceived) } };
    env.registerNativeMethods("io/github/dadosdude/soarr/SoarrActivity", methods, 1);
    // the ones that came with Soarr's start
    const QJniObject first = QJniObject::callStaticObjectMethod("io/github/dadosdude/soarr/SoarrActivity", "takePending",
                                                                "()[Ljava/lang/String;");
    jobjectArray arr = first.object<jobjectArray>();
    QStringList out;
    for (jsize i = 0, n = arr ? env->GetArrayLength(arr) : 0; i < n; ++i)
        out << QJniObject(env->GetObjectArrayElement(arr, i)).toString();
    if (!out.isEmpty())
        links->open(out);
}

static void setMulticastLock(bool on)
{
    static QJniObject lock;
    if (!lock.isValid()) {
        const QJniObject ctx = QNativeInterface::QAndroidApplication::context();
        const QJniObject wifi = ctx.callObjectMethod("getSystemService", "(Ljava/lang/String;)Ljava/lang/Object;",
                                                     QJniObject::fromString(QStringLiteral("wifi")).object<jstring>());
        if (!wifi.isValid())
            return;
        lock = wifi.callObjectMethod("createMulticastLock", "(Ljava/lang/String;)Landroid/net/wifi/WifiManager$MulticastLock;",
                                     QJniObject::fromString(QStringLiteral("soarr-mdns")).object<jstring>());
        if (!lock.isValid())
            return;
        lock.callMethod<void>("setReferenceCounted", "(Z)V", jboolean(false));
    }
    lock.callMethod<void>(on ? "acquire" : "release");
}
#endif

int main(int argc, char *argv[])
{
    // Soarr's QML is shared with Soarr on Sailfish (Qt 5.6): it keeps Connections' older onFoo: form
    QLoggingCategory::setFilterRules(QStringLiteral("qt.qml.connections.warning=false"));
    LogBuffer::install();           // Soarr's recent log for "Copy log" (About), kept in memory only
#ifdef SOARR_WEBVIEW
    QtWebView::initialize();        // before the application: Android's WebView for pages opened inside Soarr
#endif
    QGuiApplication app(argc, argv);
    app.setOrganizationName(QStringLiteral("soarr"));
    app.setApplicationName(QStringLiteral("soarr"));
#ifdef APP_VERSION
    app.setApplicationVersion(QStringLiteral(APP_VERSION));
#endif
    QQuickStyle::setStyle(QStringLiteral("Material"));
#ifdef Q_OS_ANDROID
    QObject::connect(&app, &QGuiApplication::applicationStateChanged, &app, [](Qt::ApplicationState st) {
        setMulticastLock(st == Qt::ApplicationActive);
    });
    setMulticastLock(true);
#endif

    LinkHandler links;
    links.open(app.arguments().mid(1));
    ServiceManager services;
    LogBuffer log;
    QScopedPointer<QQmlEngine> engine(new QQmlEngine);
    engine->addImportPath(QStringLiteral("qrc:/qml"));          // Sailfish.Silica (Material), Nemo.Notifications
#ifdef SOARR_WEBVIEW
    engine->addImportPath(QStringLiteral("qrc:/qml-android"));  // added last, so found first: Android's WebView
#endif
    engine->setNetworkAccessManagerFactory(new NetworkFactory);
    Silica::registerTypes(engine.data());
    services.setEngine(engine.data());
    ApiClient api(engine.data());
    QQmlContext *ctx = engine->rootContext();
    ctx->setContextProperty(QStringLiteral("Services"), &services);
    ctx->setContextProperty(QStringLiteral("Api"), &api);
    ctx->setContextProperty(QStringLiteral("Links"), &links);
    ctx->setContextProperty(QStringLiteral("Log"), &log);
    QObject::connect(engine.data(), &QQmlEngine::quit, &app, &QGuiApplication::quit);

    // The window in two steps: pages (created by its page stack) reach it as `app` and the stack as `pageStack`,
    // as on Sailfish; both must be there before its Component.onCompleted pushes the first pages.
    QQmlComponent main(engine.data(), QUrl(QStringLiteral("qrc:/qml/harbour-soarr.qml")));
    QScopedPointer<QObject> root(main.beginCreate(ctx));
    if (!root) {
        qWarning() << "Soarr:" << main.errorString();
        return 1;
    }
    ctx->setContextProperty(QStringLiteral("app"), root.data());
    ctx->setContextProperty(QStringLiteral("pageStack"), root->property("pageStack").value<QObject *>());
    main.completeCreate();
#ifdef Q_OS_ANDROID
    startLinks(&links);           // after the window: harbour-soarr.qml listens to Links (pendingChanged)
#endif
    if (main.isError()) {
        qWarning() << "Soarr:" << main.errorString();
        return 1;
    }
#ifndef Q_OS_ANDROID
    // Development: SOARR_SHOT=file.png saves the window after SOARR_SHOT_MS (3000) and quits
    const QString shot = qEnvironmentVariable("SOARR_SHOT");
    if (!shot.isEmpty()) {
        QTimer::singleShot(qEnvironmentVariableIntValue("SOARR_SHOT_MS") > 0 ? qEnvironmentVariableIntValue("SOARR_SHOT_MS") : 3000,
                           &app, [&root, shot]() {
            if (QQuickWindow *w = qobject_cast<QQuickWindow *>(root.data()))
                w->grabWindow().save(shot);
            QCoreApplication::quit();
        });
    }
#endif
    const int rc = app.exec();
    // The window and the engine (and their QML) go first: Services, Api and Links are context properties they can
    // still reach while they are torn down; as locals they would otherwise be destroyed before them.
#ifdef Q_OS_ANDROID
    g_links = nullptr;            // links arriving from now on have nowhere to go
#endif
    root.reset();
    engine.reset();
    return rc;
}
