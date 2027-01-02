#pragma once

#include "../DatePickerDialog/PickerDialog.h"

namespace md3e {

class TimePickerDialogBase : public PickerDialog {
    Q_OBJECT
    QML_ANONYMOUS
    Q_PROPERTY(QQmlComponent *title READ title WRITE setTitle NOTIFY titleChanged FINAL)
    Q_PROPERTY(QQmlComponent *modeToggleButton READ modeToggleButton WRITE setModeToggleButton NOTIFY modeToggleButtonChanged FINAL)
    Q_PROPERTY(QColor containerColor READ containerColor WRITE setContainerColor NOTIFY containerColorChanged FINAL)

  public:
    ~TimePickerDialogBase() override;
    QQmlComponent *title() const { return m_title; }
    void setTitle(QQmlComponent *value);
    QQmlComponent *modeToggleButton() const { return m_toggle; }
    void setModeToggleButton(QQmlComponent *value);
    QColor containerColor() const { return m_color.get(); }
    void setContainerColor(const QColor &value);

  signals:
    void titleChanged();
    void modeToggleButtonChanged();
    void containerColorChanged();

  protected:
    TimePickerDialogBase(bool vibrant, QQuickItem *parent);

  private slots:
    void updateTitleName();

  private:
    QSizeF layout(qreal maximumWidth) override;
    void watchContent();
    void arrangeContent();
    ComponentSlot *const m_titleSlot;
    ComponentSlot *const m_toggleSlot;
    button::Reference<QQmlComponent> m_title;
    button::Reference<QQmlComponent> m_toggle;
    style::Value<QColor> m_color;
    QList<QMetaObject::Connection> m_observers;
    QMetaObject::Connection m_titleObserver;
};

class TimePickerDialog : public TimePickerDialogBase {
    Q_OBJECT
    QML_ELEMENT
  public:
    explicit TimePickerDialog(QQuickItem *parent = nullptr);
};

} // namespace md3e
