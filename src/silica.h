#ifndef SOARR_SILICA_H
#define SOARR_SILICA_H

// The native parts of Soarr's Silica on Android (qml/Sailfish/Silica draws the rest with Material):
// Silica's EnterKey attached object, Clipboard, and the theme icons (image://theme/icon-m-…).
#include <QObject>
#include <QQuickImageProvider>
#include <QString>
#include <QtQml>

class EnterKeyAttached : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QString iconSource READ iconSource WRITE setIconSource NOTIFY iconSourceChanged)
    Q_PROPERTY(QString text READ text WRITE setText NOTIFY textChanged)
    Q_PROPERTY(bool enabled READ enabled WRITE setEnabled NOTIFY enabledChanged)
    Q_PROPERTY(bool highlighted READ highlighted WRITE setHighlighted NOTIFY highlightedChanged)
public:
    explicit EnterKeyAttached(QObject *parent) : QObject(parent) {}
    QString iconSource() const { return m_icon; }
    void setIconSource(const QString &s) { if (s != m_icon) { m_icon = s; emit iconSourceChanged(); } }
    QString text() const { return m_text; }
    void setText(const QString &s) { if (s != m_text) { m_text = s; emit textChanged(); } }
    bool enabled() const { return m_enabled; }
    void setEnabled(bool on) { if (on != m_enabled) { m_enabled = on; emit enabledChanged(); } }
    bool highlighted() const { return m_highlighted; }
    void setHighlighted(bool on) { if (on != m_highlighted) { m_highlighted = on; emit highlightedChanged(); } }
signals:
    void clicked();
    void iconSourceChanged();
    void textChanged();
    void enabledChanged();
    void highlightedChanged();
private:
    QString m_icon;
    QString m_text;
    bool m_enabled = true;
    bool m_highlighted = false;
};

class EnterKey : public QObject
{
    Q_OBJECT
    QML_ATTACHED(EnterKeyAttached)
public:
    static EnterKeyAttached *qmlAttachedProperties(QObject *o) { return new EnterKeyAttached(o); }
};

class Clipboard : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QString text READ text WRITE setText NOTIFY textChanged)
    Q_PROPERTY(bool hasText READ hasText NOTIFY textChanged)
public:
    explicit Clipboard(QObject *parent = nullptr);
    QString text() const;
    void setText(const QString &s);
    bool hasText() const { return !text().isEmpty(); }
signals:
    void textChanged();
};

// image://theme/<Sailfish icon name>[?colour]: the matching Material icon (qrc:/qml/images/theme), drawn at the
// size asked for, in that colour (white by default; Controls' icons tint it anyway)
class ThemeImageProvider : public QQuickImageProvider
{
public:
    ThemeImageProvider() : QQuickImageProvider(QQuickImageProvider::Image) {}
    QImage requestImage(const QString &id, QSize *size, const QSize &requestedSize) override;
    static QString fileFor(const QString &name);
};

// Creates a page as Qt 5 does: initial properties the page doesn't have are skipped (Qt 6 refuses or warns),
// all of them set before the page completes (its Component.onCompleted sees them). PageStack uses it.
class SilicaHelper : public QObject
{
    Q_OBJECT
public:
    explicit SilicaHelper(QQmlEngine *engine) : QObject(engine), m_engine(engine) {}
    Q_INVOKABLE QObject *create(QObject *component, QObject *parent, const QJSValue &props);
private:
    QQmlEngine *m_engine;
};

namespace Silica {
void registerTypes(QQmlEngine *engine);
// A QVariant as plain JavaScript values, as Qt 5's toScriptValue made them: lists become real arrays
// (Array.isArray), maps plain objects. Qt 6's toScriptValue makes list-like wrappers instead.
QJSValue toJs(QJSEngine *engine, const QVariant &v);
}

#endif
