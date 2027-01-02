#include "BarItem.h"

#include <QAccessible>
#include <QGuiApplication>
#include <QQmlContext>
#include <QQmlProperty>
#include <QScopedValueRollback>
#include <QStyleHints>

namespace md3e {

BarItem::BarItem(QQuickItem *parent) : QQuickItem(parent)
{
    setAcceptedMouseButtons(Qt::LeftButton);
    setAcceptTouchEvents(true);
    setFiltersChildMouseEvents(true);
    connect(this, &QQuickItem::enabledChanged, this, &BarItem::relayout);
    connect(this, &QQuickItem::visibleChanged, this, &BarItem::relayout);
}

BarItem::~BarItem()
{
    // QQuickItem detaches from its parent/window after derived data is gone.
    disconnect(this, nullptr, this, nullptr);
    detachBehavior();
}

void BarItem::detachBehavior()
{
    if (!m_behavior)
        return;
    disconnect(m_behavior, nullptr, this, nullptr);
    if (m_behavior->m_bar == this) {
        m_behavior->m_bar.clear();
        m_behavior->setLimit(0);
    }
    m_behavior.set(this, nullptr);
}

void BarItem::componentComplete()
{
    QQuickItem::componentComplete();
    auto *context = qmlContext(this);
    QQmlProperty::write(this, QStringLiteral("LayoutMirroring.childrenInherit"), true, context);
    QQmlProperty::write(this, QStringLiteral("Accessible.role"), int(QAccessible::ToolBar), context);
    QQmlProperty(this, QStringLiteral("LayoutMirroring.enabled"), context).connectNotifySignal(this, SLOT(updateMirroring()));
    updateMirroring();
    relayout();
}

void BarItem::updateMirroring()
{
    auto *context = qmlContext(this);
    if (!context || !context->isValid())
        return;
    const bool mirrored = QQmlProperty::read(this, QStringLiteral("LayoutMirroring.enabled"), context).toBool();
    if (m_rtl == mirrored)
        return;
    m_rtl = mirrored;
    relayout();
}

void BarItem::geometryChange(const QRectF &geometry, const QRectF &old)
{
    QQuickItem::geometryChange(geometry, old);
    if (old.size() != geometry.size())
        relayout();
}

void BarItem::relayout()
{
    if (!isComponentComplete())
        return;
    if (m_busy) {
        polish();
        return;
    }
    QScopedValueRollback guard(m_busy, true);
    if (!isEnabled() || !isVisible())
        release(false);
    layout();
}

void BarItem::updatePolish() { relayout(); }

void BarItem::setBehavior(AppBarScrollBehavior *value)
{
    if (m_behavior == value)
        return;
    release(false);
    detachBehavior();
    m_behavior.set(this, value);
    if (value) {
        value->m_bar = this;
        connect(value, &AppBarScrollBehavior::offsetChanged, this, &BarItem::relayout);
        connect(value, &AppBarScrollBehavior::scrolledChanged, this, &BarItem::relayout);
        connect(value, &AppBarScrollBehavior::draggableChanged, this, [this] {
            if (!m_behavior || !m_behavior->draggable())
                release(false);
        });
        connect(value, &QObject::destroyed, this, [this] {
            m_behavior.set(this, nullptr);
            release(false);
            relayout();
            emit scrollBehaviorChanged();
        });
    }
    relayout();
    emit scrollBehaviorChanged();
}

void BarItem::setDragAxis(bool horizontal, bool negativeEdge)
{
    if (m_horizontal != horizontal || m_negativeEdge != negativeEdge)
        release(false);
    m_horizontal = horizontal;
    m_negativeEdge = negativeEdge;
}

void BarItem::press(const QPointF &point)
{
    emit pointerPressed();
    m_tracking = m_behavior && m_behavior->draggable();
    m_press = point;
    m_dragging = false;
}

bool BarItem::move(const QPointF &point, int touchId)
{
    if (!m_tracking || !m_behavior || !m_behavior->draggable())
        return false;
    // Scene coordinates remain stable when the toolbar itself is translated.
    const auto delta = point - m_press;
    const qreal travel = m_horizontal ? delta.x() : delta.y();
    if (!m_dragging) {
        if (qAbs(travel) < QGuiApplication::styleHints()->startDragDistance())
            return false;
        if (qAbs(travel) < qAbs(m_horizontal ? delta.y() : delta.x())) {
            m_tracking = false;
            return false;
        }
        m_dragging = true;
        m_behavior->stop();
        m_start = m_behavior->offset();
        // Like DragHandler, active translation starts at grab, not press.
        m_press = point;
        if (touchId < 0) {
            setKeepMouseGrab(true);
            grabMouse();
        } else {
            setKeepTouchGrab(true);
            grabTouchPoints({touchId});
        }
        return true;
    }
    m_behavior->barState()->setPosition(m_start + (m_negativeEdge ? travel : -travel));
    return true;
}

bool BarItem::release(bool settle)
{
    const bool dragged = m_dragging;
    m_tracking = m_dragging = false;
    setKeepMouseGrab(false);
    setKeepTouchGrab(false);
    if (dragged && settle && m_behavior)
        m_behavior->_settle();
    return dragged;
}

bool BarItem::handleTouch(QTouchEvent *event)
{
    if (event->type() == QEvent::TouchCancel || event->pointCount() != 1)
        return release(false);
    const auto &point = event->point(0);
    if (point.state() == QEventPoint::Pressed)
        press(point.scenePosition());
    else if (point.state() == QEventPoint::Updated)
        return move(point.scenePosition(), point.id());
    else if (point.state() == QEventPoint::Released)
        return release(true);
    return false;
}

bool BarItem::childMouseEventFilter(QQuickItem *, QEvent *event)
{
    switch (event->type()) {
    case QEvent::MouseButtonPress:
        if (auto *mouse = static_cast<QMouseEvent *>(event); mouse->button() == Qt::LeftButton)
            press(mouse->scenePosition());
        break;
    case QEvent::MouseMove:
        return move(static_cast<QMouseEvent *>(event)->scenePosition());
    case QEvent::MouseButtonRelease:
        return release(true);
    case QEvent::TouchBegin:
    case QEvent::TouchUpdate:
    case QEvent::TouchEnd:
    case QEvent::TouchCancel:
        return handleTouch(static_cast<QTouchEvent *>(event));
    default:
        break;
    }
    return false;
}

void BarItem::mousePressEvent(QMouseEvent *event) { press(event->scenePosition()); event->accept(); }
void BarItem::mouseMoveEvent(QMouseEvent *event) { move(event->scenePosition()); }
void BarItem::mouseReleaseEvent(QMouseEvent *) { release(true); }
void BarItem::mouseUngrabEvent() { release(false); }
void BarItem::touchEvent(QTouchEvent *event) { handleTouch(event); event->accept(); }
void BarItem::touchUngrabEvent() { release(false); }

} // namespace md3e
