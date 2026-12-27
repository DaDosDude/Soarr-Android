#include "silica.h"

#include <QClipboard>
#include <QColor>
#include <QFile>
#include <QGuiApplication>
#include <QHash>
#include <QPainter>
#include <QSvgRenderer>
#include <QJSValueIterator>
#include <QQmlComponent>
#include <QQmlContext>
#include <QQmlProperty>
#include <QQuickItem>

Clipboard::Clipboard(QObject *parent) : QObject(parent)
{
    connect(QGuiApplication::clipboard(), &QClipboard::dataChanged, this, &Clipboard::textChanged);
}
QString Clipboard::text() const { return QGuiApplication::clipboard()->text(); }
void Clipboard::setText(const QString &s) { QGuiApplication::clipboard()->setText(s); }

QString ThemeImageProvider::fileFor(const QString &name)
{
    static const QHash<QString, QString> map = {
        {"icon-m-search", "search"}, {"icon-m-enter-close", "close"}, {"icon-m-enter-next", "arrow_forward"},
        {"icon-m-enter-accept", "check"}, {"icon-m-time", "schedule"}, {"icon-m-acknowledge", "check"},
        {"icon-m-remove", "remove"}, {"icon-m-dismiss", "close"}, {"icon-m-clear", "close"},
        {"icon-m-cloud-download", "cloud_download"}, {"icon-s-warning", "warning"}, {"icon-m-warning", "warning"},
        {"icon-s-installed", "check_circle"}, {"icon-m-website", "language"}, {"icon-m-video", "movie"},
        {"icon-m-up", "arrow_upward"}, {"icon-m-down", "arrow_downward"}, {"icon-m-play", "play_arrow"},
        {"icon-m-pause", "pause"}, {"icon-m-media", "perm_media"}, {"icon-m-date", "calendar_today"},
        {"icon-m-add", "add"}, {"icon-m-about", "info"}, {"icon-m-back", "arrow_back"},
        {"icon-m-forward", "arrow_forward"}, {"icon-m-more", "more_vert"}, {"icon-m-refresh", "refresh"},
        {"icon-m-show", "visibility"}, {"icon-m-hide", "visibility_off"}, {"icon-m-undo", "undo"},
        {"icon-cover-refresh", "refresh"}, {"icon-cover-play", "play_arrow"}, {"icon-cover-pause", "pause"},
        {"icon-cover-cancel", "close"},
    };
    const QString file = map.value(name);
    if (!file.isEmpty())
        return QStringLiteral(":/qml/images/theme/%1.svg").arg(file);
    QString bare = name;
    bare.remove(QRegularExpression(QStringLiteral("^icon-[a-z]+-")));
    bare.replace(QLatin1Char('-'), QLatin1Char('_'));
    const QString guess = QStringLiteral(":/qml/images/theme/%1.svg").arg(bare);
    return QFile::exists(guess) ? guess : QStringLiteral(":/qml/images/theme/info.svg");
}

QImage ThemeImageProvider::requestImage(const QString &id, QSize *size, const QSize &requestedSize)
{
    const int q = id.indexOf(QLatin1Char('?'));
    const QString name = q < 0 ? id : id.left(q);
    QColor colour = q < 0 ? QColor(Qt::white) : QColor(id.mid(q + 1));
    if (!colour.isValid())
        colour = Qt::white;
    const QSize want(requestedSize.width() > 0 ? requestedSize.width() : 72,
                     requestedSize.height() > 0 ? requestedSize.height() : (requestedSize.width() > 0 ? requestedSize.width() : 72));
    QImage img(want, QImage::Format_ARGB32_Premultiplied);
    img.fill(Qt::transparent);
    QSvgRenderer svg(fileFor(name));
    QPainter p(&img);
    svg.render(&p);
    p.setCompositionMode(QPainter::CompositionMode_SourceIn);
    p.fillRect(img.rect(), colour);
    p.end();
    if (size)
        *size = want;
    return img;
}

QObject *SilicaHelper::create(QObject *component, QObject *parent, const QJSValue &props)
{
    QQmlComponent *c = qobject_cast<QQmlComponent *>(component);
    if (!c || c->isError())
        return nullptr;
    QQmlContext *ctx = c->creationContext() ? c->creationContext() : m_engine->rootContext();
    QObject *o = c->beginCreate(ctx);
    if (!o) {
        qWarning() << "PageStack:" << c->errorString();
        return nullptr;
    }
    o->setParent(parent);
    if (QQuickItem *item = qobject_cast<QQuickItem *>(o))
        item->setParentItem(qobject_cast<QQuickItem *>(parent));
    if (props.isObject()) {
        QJSValueIterator it(props);
        while (it.hasNext()) {
            it.next();
            QQmlProperty p(o, it.name());
            if (!p.isValid() || !p.isWritable())
                continue;                                  // Qt 5: an unknown initial property is skipped
            const QJSValue v = it.value();
            if (p.propertyMetaType() == QMetaType::fromType<QVariant>())
                p.write(QVariant::fromValue(v));           // var: the very JS value (objects, functions)
            else
                p.write(v.toVariant());
        }
    }
    QQmlEngine::setObjectOwnership(o, QQmlEngine::JavaScriptOwnership);
    c->completeCreate();
    return o;
}

namespace Silica {
QJSValue toJs(QJSEngine *engine, const QVariant &v)
{
    switch (v.typeId()) {
    case QMetaType::QVariantList:
    case QMetaType::QStringList: {
        const QVariantList l = v.toList();
        QJSValue a = engine->newArray(uint(l.size()));
        for (int i = 0; i < l.size(); ++i)
            a.setProperty(quint32(i), toJs(engine, l.at(i)));
        return a;
    }
    case QMetaType::QVariantMap: {
        const QVariantMap m = v.toMap();
        QJSValue o = engine->newObject();
        for (auto it = m.constBegin(); it != m.constEnd(); ++it)
            o.setProperty(it.key(), toJs(engine, it.value()));
        return o;
    }
    case QMetaType::QVariantHash: {
        const QVariantHash m = v.toHash();
        QJSValue o = engine->newObject();
        for (auto it = m.constBegin(); it != m.constEnd(); ++it)
            o.setProperty(it.key(), toJs(engine, it.value()));
        return o;
    }
    case QMetaType::Nullptr:
        return QJSValue(QJSValue::NullValue);
    case QMetaType::UnknownType:
        return QJSValue(QJSValue::UndefinedValue);
    default:
        return engine->toScriptValue(v);
    }
}

void registerTypes(QQmlEngine *engine)
{
    engine->rootContext()->setContextProperty(QStringLiteral("__silica"), new SilicaHelper(engine));
    qmlRegisterUncreatableType<EnterKey>("Sailfish.Silica", 1, 0, "EnterKey", QStringLiteral("attached only"));
    qmlRegisterSingletonType<Clipboard>("Sailfish.Silica", 1, 0, "Clipboard",
                                        [](QQmlEngine *, QJSEngine *) -> QObject * { return new Clipboard; });
    engine->addImageProvider(QStringLiteral("theme"), new ThemeImageProvider);
}
}
