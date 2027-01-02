#pragma once

#include "../FilledTonalButton/FilledTonalButton.h"
#include "../FilledTonalToggleButton/FilledTonalToggleButton.h"

namespace md3e {

class ButtonGroupLabel;
class ComponentSlot;

class ButtonGroupClickableItem : public QQuickItem {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(QJSValue onClick READ onClick WRITE setOnClick NOTIFY onClickChanged REQUIRED FINAL)
    Q_PROPERTY(QString label READ label WRITE setLabel NOTIFY labelChanged REQUIRED FINAL)
    Q_PROPERTY(QQmlComponent *icon READ icon WRITE setIcon NOTIFY iconChanged FINAL)
    Q_PROPERTY(qreal weight READ weight WRITE setWeight NOTIFY weightChanged FINAL)
    Q_PROPERTY(bool down READ down NOTIFY downChanged FINAL)

  public:
    explicit ButtonGroupClickableItem(QQuickItem *parent = nullptr);
    ~ButtonGroupClickableItem() override;
    QJSValue onClick() const { return m_button->onClick(); }
    void setOnClick(const QJSValue &callback) { m_button->setOnClick(callback); }
    QString label() const;
    void setLabel(const QString &text);
    QQmlComponent *icon() const { return m_icon; }
    void setIcon(QQmlComponent *component);
    qreal weight() const { return m_weight; }
    void setWeight(qreal value);
    bool down() const { return m_button->down(); }

  signals:
    void onClickChanged();
    void labelChanged();
    void iconChanged();
    void weightChanged();
    void downChanged();

  protected:
    void componentComplete() override;
    void geometryChange(const QRectF &now, const QRectF &old) override;

  private:
    void updateIcon();
    void updateSize();
    FilledTonalButton *const m_button;
    ComponentSlot *const m_slot;
    ButtonGroupLabel *const m_label;
    button::Reference<QQmlComponent> m_icon;
    QMetaObject::Connection m_iconDestroyed;
    qreal m_weight = qQNaN();
};

class ButtonGroupToggleableItem : public FilledTonalToggleButton {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(QString label READ label WRITE setLabel NOTIFY labelChanged REQUIRED FINAL)
    Q_PROPERTY(qreal weight READ weight WRITE setWeight NOTIFY weightChanged FINAL)

  public:
    explicit ButtonGroupToggleableItem(QQuickItem *parent = nullptr);
    QString label() const;
    void setLabel(const QString &text);
    qreal weight() const { return m_weight; }
    void setWeight(qreal value);

  signals:
    void labelChanged();
    void weightChanged();

  protected:
    void componentComplete() override;

  private:
    ButtonGroupLabel *const m_label;
    qreal m_weight = qQNaN();
};

} // namespace md3e
