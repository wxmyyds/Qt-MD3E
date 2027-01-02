#pragma once

#include "../Button/ButtonReference.h"
#include "../ScrollFieldState/ScrollFieldState.h"
#include "../ScrollFieldColors/ScrollFieldColors.h"
#include <QLocale>
#include <QQmlComponent>
#include <QQuickItem>

namespace md3e {

class InkRect;
class RippleEffect;
class StateLayer;
class WheelSlot;
class WheelInput;

class ScrollField : public QQuickItem {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(ScrollFieldState *state READ state WRITE setState NOTIFY stateChanged REQUIRED FINAL)
    Q_PROPERTY(QVariant contentDescription READ contentDescription WRITE setContentDescription NOTIFY contentDescriptionChanged REQUIRED FINAL)
    Q_PROPERTY(QJSValue fieldAccessibilityDescription READ fieldAccessibilityDescription WRITE setFieldAccessibilityDescription NOTIFY fieldAccessibilityDescriptionChanged FINAL)
    Q_PROPERTY(qreal shape READ shape WRITE setShape NOTIFY shapeChanged FINAL)
    Q_PROPERTY(ScrollFieldColors *colors READ colors WRITE setColors NOTIFY colorsChanged FINAL)
    Q_PROPERTY(QObject *interactionSource READ interactionSource WRITE setInteractionSource NOTIFY interactionSourceChanged FINAL)
    Q_PROPERTY(QQmlComponent *field READ field WRITE setField NOTIFY fieldChanged FINAL)
    Q_PROPERTY(QLocale locale READ locale WRITE setLocale NOTIFY localeChanged FINAL)
    Q_PROPERTY(QQuickItem *background READ background CONSTANT FINAL)
    Q_PROPERTY(QQuickItem *contentItem READ contentItem CONSTANT FINAL)
    Q_PROPERTY(bool visualFocus READ visualFocus NOTIFY visualFocusChanged FINAL)
    Q_PROPERTY(bool hovered READ hovered NOTIFY hoveredChanged FINAL)
    Q_PROPERTY(Qt::FocusReason focusReason READ focusReason WRITE setFocusReason NOTIFY focusReasonChanged FINAL)
  public:
    explicit ScrollField(QQuickItem *parent = nullptr);
    ~ScrollField() override;
    ScrollFieldState *state() const { return m_state; }
    void setState(ScrollFieldState *value);
    QVariant contentDescription() const { return m_description; }
    void setContentDescription(const QVariant &value);
    QJSValue fieldAccessibilityDescription() const { return m_formatter; }
    void setFieldAccessibilityDescription(const QJSValue &value);
    qreal shape() const { return m_shape.get(); }
    void setShape(qreal value);
    ScrollFieldColors *colors() const { return m_colors; }
    void setColors(ScrollFieldColors *value);
    QObject *interactionSource() const { return m_source; }
    void setInteractionSource(QObject *value);
    QQmlComponent *field() const { return m_field; }
    void setField(QQmlComponent *value);
    QLocale locale() const { return m_locale; }
    void setLocale(const QLocale &locale);
    QQuickItem *background() const;
    QQuickItem *contentItem() const { return m_view; }
    bool visualFocus() const { return m_visual; }
    bool hovered() const { return m_hover; }
    Qt::FocusReason focusReason() const { return m_reason; }
    void setFocusReason(Qt::FocusReason reason);
  signals:
    void stateChanged();
    void contentDescriptionChanged();
    void fieldAccessibilityDescriptionChanged();
    void shapeChanged();
    void colorsChanged();
    void interactionSourceChanged();
    void fieldChanged();
    void localeChanged();
    void visualFocusChanged();
    void hoveredChanged();
    void focusReasonChanged();
  protected:
    void componentComplete() override;
    void updatePolish() override { updateFields(); }
    void geometryChange(const QRectF &now, const QRectF &old) override;
    void keyPressEvent(QKeyEvent *event) override;
    void focusInEvent(QFocusEvent *event) override;
    void focusOutEvent(QFocusEvent *event) override;
    void hoverEnterEvent(QHoverEvent *event) override;
    void hoverLeaveEvent(QHoverEvent *event) override;
  private slots:
    void refresh();
    void increase();
    void decrease();
    void activate();
  private:
    friend class WheelInput;
    friend class WheelSlot;
    friend class TimeScroll;
    void setNumberOffset(int offset);
    int m_numberOffset = 0;
    void press(QPointF point);
    void move(qreal y);
    void release(qreal y);
    void wheel(QWheelEvent *event);
    void updateAccessibility();
    void layout();
    void updateFields();
    void detachSource();
    void updateSource();
    void feedback();
    void cancel();
    void resetPool();
    InkRect *const m_background;
    StateLayer *const m_layer;
    RippleEffect *const m_ripple;
    InkRect *const m_ring;
    QQuickItem *const m_view;
    WheelInput *const m_input;
    QList<WheelSlot *> m_pool;
    QPointer<ScrollFieldState> m_state;
    button::Reference<ScrollFieldColors> m_colors;
    QPointer<QObject> m_source, m_accessible;
    QPointer<QQmlComponent> m_field;
    QLocale m_locale;
    QVariant m_description;
    QJSValue m_formatter;
    style::Value<qreal> m_shape;
    qreal m_step = 0, m_remainder = 0, m_start = 0, m_origin = 0;
    bool m_hover = false, m_visual = false, m_pressed = false, m_empty = false, m_updating = false;
    bool m_resetPending = false;
    Qt::FocusReason m_reason = Qt::OtherFocusReason;
};

} // namespace md3e
