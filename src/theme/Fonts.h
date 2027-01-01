#pragma once

#include <QObject>
#include <QtQml/qqmlregistration.h>
#include <optional>

class QQmlEngine;
class QJSEngine;

namespace md3e {

class Fonts : public QObject {
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    Q_PROPERTY(QString defaultUi READ defaultUi NOTIFY defaultUiChanged FINAL)
    Q_PROPERTY(QString defaultMono READ defaultMono CONSTANT FINAL)
    Q_PROPERTY(QString ui READ ui WRITE setUi RESET resetUi NOTIFY uiChanged FINAL)
    Q_PROPERTY(QString mono READ mono WRITE setMono RESET resetMono NOTIFY monoChanged FINAL)
    Q_PROPERTY(QString numeric READ mono NOTIFY monoChanged FINAL)
    Q_PROPERTY(QString expressive READ ui NOTIFY uiChanged FINAL)
    Q_PROPERTY(QString materialSymbolsRounded READ materialSymbolsRounded CONSTANT FINAL)
    Q_PROPERTY(QString materialSymbolsOutlined READ materialSymbolsOutlined CONSTANT FINAL)

  public:
    static Fonts *instance();
    static Fonts *create(QQmlEngine *, QJSEngine *);
    QString defaultUi() const { return m_defaultUi; }
    QString defaultMono() const;
    QString ui() const { return m_ui.value_or(m_defaultUi); }
    QString mono() const { return m_mono ? *m_mono : defaultMono(); }
    void setUi(const QString &family);
    void setMono(const QString &family);
    void resetUi();
    void resetMono();
    QString materialSymbolsRounded() const { return QStringLiteral("Material Symbols Rounded"); }
    QString materialSymbolsOutlined() const { return QStringLiteral("Material Symbols Outlined"); }
    Q_INVOKABLE bool familyAvailable(const QString &family) const;

  signals:
    void uiChanged();
    void monoChanged();
    void defaultUiChanged();

  private:
    Fonts();
    bool eventFilter(QObject *watched, QEvent *event) override;
    QString m_defaultUi;
    std::optional<QString> m_ui, m_mono;
};

} // namespace md3e
