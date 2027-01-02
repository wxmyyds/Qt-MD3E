#include "InkControl.h"
#include "../RippleEffect/RippleEffect.h"

#include <QCursor>
#include <QGuiApplication>
#include <QStyleHints>

namespace md3e {

InkInput::InkInput(InkControl *owner) : m_owner(owner)
{
    setAcceptedMouseButtons(Qt::LeftButton);
    setAcceptTouchEvents(true);
    setAcceptHoverEvents(true);
#if QT_CONFIG(cursor)
    setCursor(Qt::PointingHandCursor);
#endif
    m_hold.setSingleShot(true);
    connect(&m_hold, &QTimer::timeout, this, [this] {
        if (m_down && m_owner->hasLongPress()) {
            m_held = true;
            m_owner->longPress();
        }
    });
    connect(this, &QQuickItem::activeFocusChanged, this, &InkInput::interactionChanged);
    const auto available = [this] {
        if (!isVisible() || !isEnabled()) {
            m_hover = false;
            m_keyboard = false;
            if (!isVisible() && hasActiveFocus())
                m_owner->setFocus(false);
            setFocus(false);
            cancel();
            emit interactionChanged();
        } else {
            setFocus(true);
        }
    };
    connect(this, &QQuickItem::enabledChanged, this, available);
    connect(this, &QQuickItem::visibleChanged, this, available);
}

void InkInput::configure(bool interactive)
{
    setVisible(interactive);
    setEnabled(interactive);
    setFocusPolicy(interactive ? Qt::StrongFocus : Qt::NoFocus);
    setFocus(interactive && isVisible() && isEnabled());
}

void InkInput::setChecked(bool value)
{
    if (m_checked != value) {
        m_checked = value;
        emit checkedChanged();
    }
}

bool InkInput::start(Device device, const QPointF &point)
{
    if (!isEnabled() || !isVisible() || m_device != None)
        return false;
    m_start = point;
    m_device = device;
    m_held = false;
    if (device == Mouse || device == Touch) {
        m_keyboard = false;
        forceActiveFocus(Qt::MouseFocusReason);
        if (m_owner->hasLongPress())
            m_hold.start(QGuiApplication::styleHints()->mousePressAndHoldInterval());
    }
    m_down = true;
    emit interactionChanged();
    if (m_owner->m_ripple->bounded() && m_down)
        m_owner->m_ripple->startAt(point.x(), point.y());
    return true;
}

void InkInput::moveTo(const QPointF &point)
{
    if ((point - m_start).manhattanLength() > QGuiApplication::styleHints()->startDragDistance())
        m_hold.stop();
    const bool drag = m_owner->handleMove(m_start.x(), point.x());
    if (drag) {
        setKeepMouseGrab(true);
        setKeepTouchGrab(true);
    }
    const bool down = drag || contains(point);
    if (m_down != down) {
        m_down = down;
        emit interactionChanged();
    }
}

void InkInput::finish(bool inside)
{
    if (m_device == None)
        return;
    const bool accepted = inside && m_down && isVisible() && isEnabled();
    const bool activate = accepted && !m_held;
    m_device = None;
    m_hold.stop();
    setKeepMouseGrab(false);
    setKeepTouchGrab(false);
    m_down = false;
    if (m_owner->m_ripple->bounded()) {
        if (accepted)
            m_owner->m_ripple->finish();
        else
            m_owner->m_ripple->clear();
    }
    m_owner->endMove(activate);
    emit interactionChanged();
    // The release notification can disable the control or remove its action.
    if (activate && isVisible() && isEnabled() && m_owner->interactive())
        m_owner->activate();
}

void InkInput::cancel() { finish(false); }

void InkInput::click()
{
    if (start(Program, boundingRect().center()))
        finish(true);
}

void InkInput::mousePressEvent(QMouseEvent *event)
{
    event->setAccepted(event->button() == Qt::LeftButton && start(Mouse, event->position()));
}

void InkInput::mouseMoveEvent(QMouseEvent *event)
{
    if (m_device == Mouse)
        moveTo(event->position());
}

void InkInput::mouseReleaseEvent(QMouseEvent *event)
{
    if (m_device == Mouse && event->button() == Qt::LeftButton) {
        if (keepMouseGrab())
            moveTo(event->position());
        finish(keepMouseGrab() || contains(event->position()));
    }
}

void InkInput::mouseUngrabEvent()
{
    if (m_device == Mouse)
        cancel();
}

void InkInput::touchEvent(QTouchEvent *event)
{
    if (event->type() == QEvent::TouchCancel) {
        touchUngrabEvent();
        return;
    }
    for (const auto &point : event->points()) {
        if (point.state() == QEventPoint::Pressed && contains(point.position()) && start(Touch, point.position()))
            m_touchId = point.id();
        if (m_device != Touch || m_touchId != point.id())
            continue;
        if (point.state() == QEventPoint::Updated)
            moveTo(point.position());
        else if (point.state() == QEventPoint::Released) {
            if (keepTouchGrab())
                moveTo(point.position());
            finish(keepTouchGrab() || contains(point.position()));
        }
        event->accept();
        return;
    }
    event->ignore();
}

void InkInput::touchUngrabEvent()
{
    if (m_device == Touch)
        cancel();
}

void InkInput::hoverEnterEvent(QHoverEvent *)
{
    m_hover = true;
    emit interactionChanged();
}

void InkInput::hoverLeaveEvent(QHoverEvent *)
{
    m_hover = false;
    emit interactionChanged();
}

void InkInput::focusInEvent(QFocusEvent *event)
{
    QQuickItem::focusInEvent(event);
    m_keyboard = event->reason() == Qt::TabFocusReason || event->reason() == Qt::BacktabFocusReason
        || event->reason() == Qt::ShortcutFocusReason;
    emit interactionChanged();
}

void InkInput::focusOutEvent(QFocusEvent *event)
{
    QQuickItem::focusOutEvent(event);
    if (m_device == Space)
        cancel();
    m_keyboard = false;
    emit interactionChanged();
}

void InkInput::keyPressEvent(QKeyEvent *event)
{
    if (m_owner->handleKey(event)) {
        event->accept();
        return;
    }
    const int key = event->key();
    if (key != Qt::Key_Space && key != Qt::Key_Return && key != Qt::Key_Enter) {
        QQuickItem::keyPressEvent(event);
        return;
    }
    event->accept();
    if (event->isAutoRepeat())
        return;
    m_keyboard = true;
    if (key == Qt::Key_Space)
        start(Space, boundingRect().center());
    else
        click();
}

void InkInput::keyReleaseEvent(QKeyEvent *event)
{
    if (event->key() == Qt::Key_Space && m_device == Space) {
        event->accept();
        if (!event->isAutoRepeat())
            finish(true);
    } else {
        QQuickItem::keyReleaseEvent(event);
    }
}

} // namespace md3e
