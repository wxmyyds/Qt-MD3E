#pragma once

#include "../AlertDialog/AlertDialog.h"
#include "../Badge/ComponentSlot.h"
#include "../Button/ButtonReference.h"
#include "../Style/StyleValues.h"

namespace md3e {

// Common picker chrome only. The dialog overlay owns the modal lifecycle, focus,
// transitions and dismissal policy; the caller owns the picker's state and actions.
class PickerDialog : public DialogOverlay {
    Q_OBJECT
    QML_ANONYMOUS
    Q_CLASSINFO("DefaultProperty", "content")
    Q_PROPERTY(QQmlListProperty<QObject> content READ content FINAL)
    Q_PROPERTY(QQmlComponent *confirmButton READ confirmButton WRITE setConfirmButton NOTIFY confirmButtonChanged REQUIRED FINAL)
    Q_PROPERTY(QQmlComponent *dismissButton READ dismissButton WRITE setDismissButton NOTIFY dismissButtonChanged FINAL)
    Q_PROPERTY(qreal shape READ shape WRITE setShape NOTIFY shapeChanged FINAL)

  public:
    QQmlListProperty<QObject> content() { return message::data(m_body); }
    QQmlComponent *confirmButton() const { return m_confirm; }
    void setConfirmButton(QQmlComponent *value);
    QQmlComponent *dismissButton() const { return m_dismiss; }
    void setDismissButton(QQmlComponent *value);
    qreal shape() const { return m_shape.get(); }
    void setShape(qreal value);

  signals:
    void confirmButtonChanged();
    void dismissButtonChanged();
    void shapeChanged();

  protected:
    PickerDialog(bool date, QQuickItem *parent);
    ComponentSlot *makeSlot(QQuickItem *host);
    void prepare(qreal defaultShape, const QColor &fill, qreal tone = 0);
    message::Surface *const m_surface;
    QQuickItem *const m_panel;
    QQuickItem *const m_actions;
    QQuickItem *m_body = nullptr;

  private:
    void updateScrim();
    const char *const m_scrimToken;
    ComponentSlot *const m_dismissSlot;
    ComponentSlot *const m_confirmSlot;
    button::Reference<QQmlComponent> m_confirm;
    button::Reference<QQmlComponent> m_dismiss;
    style::Value<qreal> m_shape;
};

} // namespace md3e
