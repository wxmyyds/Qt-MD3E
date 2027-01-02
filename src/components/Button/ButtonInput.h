#pragma once

#include "ButtonReference.h"
#include <QQuickItem>
#include <QTimer>
#include <QtQml/qqmlregistration.h>

#include <array>

namespace md3e {

class ButtonSurface;
class ButtonToggle;

// Common input host for Material button surfaces. The content and action belong
// to the variant; hit testing uses the full host, not the inset background.
class ButtonInput : public QQuickItem {
    Q_OBJECT
    QML_ANONYMOUS
    Q_PROPERTY(bool hovered READ hovered NOTIFY hoveredChanged FINAL)
    Q_PROPERTY(bool hoverEnabled READ acceptHoverEvents WRITE setHoverEnabled NOTIFY hoverEnabledChanged FINAL)
    Q_PROPERTY(bool pressed READ isPressed NOTIFY pressedChanged FINAL)
    Q_PROPERTY(bool down READ down WRITE setDown RESET resetDown NOTIFY downChanged FINAL)
    Q_PROPERTY(qreal pressX READ pressX NOTIFY pressXChanged FINAL)
    Q_PROPERTY(qreal pressY READ pressY NOTIFY pressYChanged FINAL)
    Q_PROPERTY(bool visualFocus READ visualFocus NOTIFY visualFocusChanged FINAL)
    Q_PROPERTY(Qt::FocusReason focusReason READ focusReason WRITE setFocusReason NOTIFY focusReasonChanged FINAL)
    Q_PROPERTY(bool mirrored READ mirrored NOTIFY mirroredChanged FINAL)
    Q_PROPERTY(QObject *interactionSource READ interactionSource WRITE setInteractionSource NOTIFY interactionSourceChanged FINAL)
    Q_PROPERTY(QQuickItem *background READ backgroundItem CONSTANT FINAL)
    Q_PROPERTY(qreal topInset READ topInset NOTIFY insetChanged FINAL)
    Q_PROPERTY(qreal bottomInset READ bottomInset NOTIFY insetChanged FINAL)
    Q_PROPERTY(qreal leftInset READ leftInset NOTIFY insetChanged FINAL)
    Q_PROPERTY(qreal rightInset READ rightInset NOTIFY insetChanged FINAL)

  public:
    explicit ButtonInput(QQuickItem *parent = nullptr);
    ~ButtonInput() override;

    ButtonSurface *background() const { return m_background; }
    QQuickItem *backgroundItem() const;
    qreal topInset() const { return m_insets.top(); }
    qreal bottomInset() const { return m_insets.bottom(); }
    qreal leftInset() const { return m_insets.left(); }
    qreal rightInset() const { return m_insets.right(); }
    bool hovered() const { return m_hovered; }
    void setHoverEnabled(bool value);
    bool isPressed() const { return m_pressed; }
    bool down() const { return m_down; }
    void setDown(bool value);
    void resetDown();
    qreal pressX() const { return m_press.x(); }
    qreal pressY() const { return m_press.y(); }
    bool visualFocus() const { return m_visualFocus; }
    Qt::FocusReason focusReason() const { return m_reason; }
    void setFocusReason(Qt::FocusReason reason);
    bool mirrored() const { return m_mirrored; }
    QObject *interactionSource() const { return m_source; }
    void setInteractionSource(QObject *source);
    Q_INVOKABLE void click();
    Q_INVOKABLE void animateClick();

  signals:
    void insetChanged();
    void hoveredChanged();
    void hoverEnabledChanged();
    void pressedChanged();
    void downChanged();
    void pressXChanged();
    void pressYChanged();
    void visualFocusChanged();
    void focusReasonChanged();
    void mirroredChanged();
    void interactionSourceChanged();
    void pressed();
    void released();
    void canceled();
    void clicked();
    void doubleClicked();
    void pressAndHold();

  protected:
    void classBegin() override;
    void componentComplete() override;
    void geometryChange(const QRectF &geometry, const QRectF &oldGeometry) override;
    void focusInEvent(QFocusEvent *event) override;
    void focusOutEvent(QFocusEvent *event) override;
    void keyPressEvent(QKeyEvent *event) override;
    void keyReleaseEvent(QKeyEvent *event) override;
    void mousePressEvent(QMouseEvent *event) override;
    void mouseMoveEvent(QMouseEvent *event) override;
    void mouseReleaseEvent(QMouseEvent *event) override;
    void mouseDoubleClickEvent(QMouseEvent *event) override;
    void mouseUngrabEvent() override;
    void touchEvent(QTouchEvent *event) override;
    void touchUngrabEvent() override;
    void hoverEnterEvent(QHoverEvent *event) override;
    void hoverMoveEvent(QHoverEvent *event) override;
    void hoverLeaveEvent(QHoverEvent *event) override;
    void setBackgroundInsets(const QMarginsF &insets);
    void setAccessibleRole(QAccessible::Role role);
    void setAccessibleName(const QString &name);
    void setLayoutMinimum(const QSizeF &size);

  private slots:
    void updateMirrored();
    void activateAccessible();

  private:
    friend class ButtonToggle;
    friend class IconButtonContent;
    void initializeAttached();
    enum class Device { None, Mouse, Touch, Keyboard, Program };
    void setHovered(bool hovered);
    void setPressed(bool pressed);
    void updateDown(bool down);
    void updateFocus();
    void updateAvailability();
    void updateSource();
    void releaseSource();
    void resizeBackground();
    bool begin(Device device, const QPointF &position);
    void move(const QPointF &position);
    void end(bool inside);
    void cancel();

    ButtonSurface *const m_background;
    QMarginsF m_insets;
    Device m_device = Device::None;
    quint64 m_pressId = 0;
    int m_touchId = -1;
    QPointF m_press;
    bool m_hovered = false;
    bool m_pressed = false;
    bool m_down = false;
    bool m_explicitDown = false;
    bool m_held = false;
    bool m_visualFocus = false;
    bool m_mirrored = false;
    Qt::FocusReason m_reason = Qt::OtherFocusReason;
    QTimer m_holdTimer;
    QTimer m_animateTimer;
    button::Reference<QObject> m_source;
    QMetaObject::Connection m_sourceDestroyed;
    std::array<QVariant, 3> m_previous;
    QAccessible::Role m_accessibleRole = QAccessible::Button;
    QString m_name;
    QSizeF m_minimum;
};

} // namespace md3e
