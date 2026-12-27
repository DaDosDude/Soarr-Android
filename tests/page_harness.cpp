// Desktop page test for Soarr on Android: real ApiClient / ServiceManager / NetworkFactory and the real
// Silica-on-Material components (qml/Sailfish/Silica, test mode: no slides, short countdowns), against Soarr's
// mock server (../Soarr/tests/mock_server.py) with Soarr's own steps (../Soarr/tests/page_steps.js).
// Loads the app, runs the steps in tests/page_steps.js (separated by "---"),
// and fails on any QML warning, JS error or "EXPECT FAILED".
#include <QDir>
#include <QElapsedTimer>
#include <QFile>
#include <QGuiApplication>
#include <QNetworkProxy>
#include <QQmlComponent>
#include <QQmlContext>
#include <QQmlEngine>
#include <QQuickItem>
#include <QQuickWindow>
#include <QStandardPaths>
#include <QtQml>

#include "apiclient.h"
#include "linkhandler.h"
#include "logbuffer.h"
#include "networkfactory.h"
#include "servicemanager.h"
#include "silica.h"
#include <QQuickStyle>

// shot(path) from a step: saves the offscreen window as PNG (layout check by eye).
class Shooter : public QObject
{
    Q_OBJECT
public:
    explicit Shooter(QQuickWindow *w) : m_w(w) {}
    Q_INVOKABLE bool save(const QString &path) { return m_w->grabWindow().save(path); }
private:
    QQuickWindow *m_w;
};

static QStringList g_problems;

static void handler(QtMsgType t, const QMessageLogContext &ctx, const QString &msg)
{
    const QString line = QStringLiteral("[%1] %2 (%3:%4)").arg(t).arg(msg).arg(ctx.file).arg(ctx.line);
    fprintf(stderr, "%s\n", qPrintable(line));
    if ((t == QtWarningMsg || t == QtCriticalMsg)
            && !msg.contains(QLatin1String("XDG_RUNTIME_DIR"))
            && !msg.contains(QLatin1String("qt.qml.connections"))
            && !msg.contains(QLatin1String("QML Image: "))                           // mock serves no images
            && !msg.contains(QLatin1String("QML QQuickImage"))                       // (Qt 6's wording)
            && !msg.contains(QLatin1String("Injection of parameters into signal handlers"))   // Qt 5.6 needs it
            // Qt-internal, when failing image loads are cancelled as pages are destroyed (~1 run in 5)
            && !msg.contains(QLatin1String("QNetworkReplyImplPrivate::error: Internal problem"))
            && !msg.contains(QLatin1String("Implicitly defined onFoo")))             // Qt 5.15 only; 5.6 needs it
        g_problems << line;
}

static void spin(int ms)
{
    QElapsedTimer t;
    t.start();
    while (t.elapsed() < ms)
        QCoreApplication::processEvents(QEventLoop::AllEvents, 20);
}

int main(int argc, char **argv)
{
    qInstallMessageHandler(handler);
    QGuiApplication app(argc, argv);
    QQuickStyle::setStyle(QStringLiteral("Material"));      // as the app (main.cpp)
    QNetworkProxy::setApplicationProxy(QNetworkProxy::NoProxy);
    QStandardPaths::setTestModeEnabled(true);
    app.setOrganizationName(QStringLiteral("harbour-soarr-pagetest"));
    app.setApplicationName(QStringLiteral("harbour-soarr-pagetest"));
    QFile::remove(QStandardPaths::writableLocation(QStandardPaths::AppConfigLocation) + QStringLiteral("/services.conf"));

    // Default: both services on the mock. SOARR_TEST_SONARR / SOARR_TEST_RADARR = "url|apikey"
    // point them at real servers (use with STEPS=tests/page_steps_readonly.js only).
    const QString mock = QStringLiteral("http://127.0.0.1:8765");
    ServiceManager services;
    for (const char *type : {"sonarr", "radarr"}) {
        const QString env = QString::fromLocal8Bit(qgetenv(QByteArray("SOARR_TEST_") + QByteArray(type).toUpper()));
        QVariantMap s;
        s.insert(QStringLiteral("type"), QString::fromLatin1(type));
        s.insert(QStringLiteral("name"), QStringLiteral("Test ") + QString::fromLatin1(type));
        s.insert(QStringLiteral("url"), env.isEmpty() ? mock : env.section(QLatin1Char('|'), 0, 0));
        s.insert(QStringLiteral("apiKey"), env.isEmpty() ? QStringLiteral("k1") : env.section(QLatin1Char('|'), 1));
        services.save(s);
    }
    services.setSetupDone(true);      // the welcome dialog is tested on its own (page_steps.js)
    services.setStartPage(QStringLiteral("dashboard"));
    // Downloaders on the mock (NZBGet and qBittorrent 5); left out against real servers.
    if (qEnvironmentVariableIsEmpty("SOARR_TEST_SONARR") && qEnvironmentVariableIsEmpty("SOARR_TEST_RADARR")) {
        QVariantMap n;
        n.insert(QStringLiteral("type"), QStringLiteral("nzbget"));
        n.insert(QStringLiteral("name"), QStringLiteral("Test nzbget"));
        n.insert(QStringLiteral("url"), mock);
        n.insert(QStringLiteral("username"), QStringLiteral("u"));
        n.insert(QStringLiteral("password"), QStringLiteral("p"));
        services.save(n);
        QVariantMap q;
        q.insert(QStringLiteral("type"), QStringLiteral("qbittorrent"));
        q.insert(QStringLiteral("name"), QStringLiteral("Test qbittorrent"));
        q.insert(QStringLiteral("url"), mock);
        q.insert(QStringLiteral("username"), QStringLiteral("admin"));
        q.insert(QStringLiteral("password"), QStringLiteral("p+ss w&rd"));
        services.save(q);
        QVariantMap sab;
        sab.insert(QStringLiteral("type"), QStringLiteral("sabnzbd"));
        sab.insert(QStringLiteral("name"), QStringLiteral("Test sabnzbd"));
        sab.insert(QStringLiteral("url"), mock);
        sab.insert(QStringLiteral("apiKey"), QStringLiteral("sab"));
        services.save(sab);
    }

    QQmlEngine engine;
    engine.addImportPath(QStringLiteral("qrc:/qml"));
    Silica::registerTypes(&engine);
    engine.rootContext()->setContextProperty(QStringLiteral("__silicaTest"), true);
    services.setEngine(&engine);
    engine.setNetworkAccessManagerFactory(new NetworkFactory);
    ApiClient api(&engine);
    engine.rootContext()->setContextProperty(QStringLiteral("Services"), &services);
    engine.rootContext()->setContextProperty(QStringLiteral("Api"), &api);
    LinkHandler links;   // magnet links; the D-Bus side (AppService) is not part of the harness
    engine.rootContext()->setContextProperty(QStringLiteral("Links"), &links);
    LogBuffer::install();
    LogBuffer log;
    engine.rootContext()->setContextProperty(QStringLiteral("Log"), &log);

    QQmlComponent main(&engine, QUrl(QStringLiteral("qrc:/qml/harbour-soarr.qml")));
    QObject *root = main.beginCreate(engine.rootContext());
    if (!root) {
        fprintf(stderr, "harbour-soarr.qml failed: %s\n", qPrintable(main.errorString()));
        return 2;
    }
    QObject *pageStack = root->property("pageStack").value<QObject *>();
    engine.rootContext()->setContextProperty(QStringLiteral("app"), root);
    engine.rootContext()->setContextProperty(QStringLiteral("pageStack"), pageStack);
    main.completeCreate();
    // The app's own window, offscreen
    QQuickWindow &window = *qobject_cast<QQuickWindow *>(root);
    window.resize(412, 892);
    window.show();
    spin(800);

    QJSValue g = engine.globalObject();
    g.setProperty(QStringLiteral("app"), engine.newQObject(root));
    g.setProperty(QStringLiteral("pageStack"), engine.newQObject(pageStack));
    g.setProperty(QStringLiteral("Services"), engine.newQObject(&services));
    g.setProperty(QStringLiteral("Api"), engine.newQObject(&api));
    g.setProperty(QStringLiteral("Links"), engine.newQObject(&links));
    QQmlEngine::setObjectOwnership(&links, QQmlEngine::CppOwnership);
    g.setProperty(QStringLiteral("Log"), engine.newQObject(&log));
    QQmlEngine::setObjectOwnership(&log, QQmlEngine::CppOwnership);
    Shooter shooter(&window);
    g.setProperty(QStringLiteral("Shooter"), engine.newQObject(&shooter));
    QQmlEngine::setObjectOwnership(&shooter, QQmlEngine::CppOwnership);
    QQmlEngine::setObjectOwnership(root, QQmlEngine::CppOwnership);
    QQmlEngine::setObjectOwnership(pageStack, QQmlEngine::CppOwnership);
    QQmlEngine::setObjectOwnership(&services, QQmlEngine::CppOwnership);
    QQmlEngine::setObjectOwnership(&api, QQmlEngine::CppOwnership);
    engine.evaluate(QStringLiteral(
        "var T = {};"
        "function expect(c, m) { if (!c) console.warn('EXPECT FAILED: ' + m); else console.log('ok: ' + m) }"
        "function top() { return pageStack.currentPage }"
        "function shot(p) { if (!Shooter.save(p)) console.warn('shot failed: ' + p) }"));
    QJSValue driverFn = engine.evaluate(QStringLiteral("(function(script) { return eval(script) })"));

    const QString P = QStringLiteral("qrc:/qml/pages");
    const QByteArray stepsEnv = qgetenv("STEPS");
    QFile script(stepsEnv.isEmpty() ? QStringLiteral(SCRIPT_FILE) : QString::fromLocal8Bit(stepsEnv));
    script.open(QIODevice::ReadOnly);
    const QStringList steps = QString::fromUtf8(script.readAll()).replace(QStringLiteral("$P"), P)
            .split(QStringLiteral("\n---\n"));
    for (const QString &step : steps) {
        if (step.trimmed().isEmpty())
            continue;
        fprintf(stderr, ">>> %s\n", qPrintable(step.trimmed().split(QLatin1Char('\n')).first()));
        const QJSValue r = driverFn.call(QJSValueList() << step);
        if (r.isError())
            g_problems << QStringLiteral("JS ERROR in step: %1 :: %2").arg(r.toString(), step.trimmed().left(100));
        spin(qEnvironmentVariableIntValue("STEP_MS") > 0 ? qEnvironmentVariableIntValue("STEP_MS") : 600);
    }
    spin(300);

    fprintf(stderr, "\n==== %d problem(s) ====\n", g_problems.size());
    for (const QString &p : g_problems)
        fprintf(stderr, "  %s\n", qPrintable(p));
    delete root;
    return g_problems.isEmpty() ? 0 : 1;
}

#include "page_harness.moc"
