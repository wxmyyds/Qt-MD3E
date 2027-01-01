#include "SheetSurface.h"

#include "SheetHost.h"
#include "SheetScroll.h"
#include "ThemeController.h"
#include "../Button/SurfaceShadow.h"

#include <QGuiApplication>
#include <QMouseEvent>
#include <QPainter>
#include <QStyleHints>
#include <cmath>

namespace md3e {

SheetSurface::SheetSurface(SheetHost *owner) : QQuickPaintedItem(owner), m_owner(owner)
{
    setAntialiasing(true);
    setAcceptedMouseButtons(Qt::AllButtons);
    setAcceptTouchEvents(true);
    setFiltersChildMouseEvents(true);
    setVisible(false);
    connect(this, &QQuickItem::enabledChanged, this, [this] { if (!isEnabled()) cancel(); });
}

void SheetSurface::updateSurface(qreal extent, const button::Corners &corners)
{
    if (extent != m_extent) {
        m_extent = extent;
        emit extentChanged();
    }
    if (m_corners != corners) {
        m_corners = corners;
        emit cornersChanged();
        update();
    }
    QColor next = m_owner->containerColor();
    const auto *colors = ThemeController::instance()->colors();
    if (m_owner->tonalElevation() > 0 && next == colors->surface()) {
        const qreal alpha = qMin<qreal>(1, (4.5 * std::log1p(m_owner->tonalElevation()) + 2) / 100);
        const QColor tint = colors->surfaceTint();
        next = QColor::fromRgbF(next.redF() * (1 - alpha) + tint.redF() * alpha,
                                next.greenF() * (1 - alpha) + tint.greenF() * alpha,
                                next.blueF() * (1 - alpha) + tint.blueF() * alpha);
    }
    if (next != m_color) {
        m_color = next;
        emit colorChanged();
        update();
    }
    if (!m_shadow && m_owner->shadow() > 0)
        m_shadow = new SurfaceShadow(this);
    if (m_shadow) {
        m_shadow->setCorners(corners);
        m_shadow->setTint(m_owner->ink("shadowColor"));
        m_shadow->setTargetElevation(m_owner->shadow());
    }
}

void SheetSurface::paint(QPainter *painter)
{
    painter->setRenderHint(QPainter::Antialiasing);
    painter->fillPath(button::outline(boundingRect(), m_corners), m_color);
}

void SheetSurface::focusFirst(Qt::FocusReason reason)
{
    auto *first = nextItemInFocusChain(true);
    (first && isAncestorOf(first) ? first : this)->forceActiveFocus(reason);
}

void SheetSurface::wheelEvent(QWheelEvent *event)
{
    if (!m_scroll || !m_scroll->contains(m_scroll->mapFromScene(event->scenePosition()))) {
        event->ignore();
        return;
    }
    const auto pixels = event->pixelDelta().y();
    const qreal step = m_owner->horizontal() ? m_owner->metric("iconSize") * 2 : m_owner->metric("handleTarget");
    const qreal delta = pixels ? pixels : event->angleDelta().y() / 120.0 * step;
    m_scroll->cancelFlick();
    m_scroll->moveTo(m_scroll->contentY() - delta);
    event->setAccepted(delta != 0);
}

void SheetSurface::press(const QPointF &scene)
{
    if (!m_scroll || !m_owner->sheetState()) return;
    m_scroll->cancelFlick();
    m_sheetDrag = m_owner->gestures();
    m_fromHandle = mapFromScene(scene).y() < m_scroll->y();
    m_pressed = m_sheetDrag || m_scroll->contains(m_scroll->mapFromScene(scene));
    m_start = m_last = scene;
    m_initialY = m_fromHandle ? 0 : m_scroll->contentY();
    m_origin = extent();
    m_active = false;
    m_velocity = 0;
    m_elapsed.start();
}

bool SheetSurface::move(const QPointF &scene, qreal velocity)
{
    auto *state = m_owner->sheetState();
    if (!m_pressed || !state) return false;
    const qreal delta = m_start.y() - scene.y();
    if (!m_active) {
        if (qAbs(delta) < QGuiApplication::styleHints()->startDragDistance()
            || qAbs(delta) < qAbs(m_start.x() - scene.x())) return false;
        m_active = true;
        if (m_sheetDrag) state->beginDrag();
    }
    const qint64 elapsed = m_elapsed.restart();
    if (velocity != 0) m_velocity = -velocity;
    else if (elapsed > 0) m_velocity = (m_last.y() - scene.y()) * 1000 / elapsed;
    m_last = scene;
    if (m_sheetDrag) {
        // A downward gesture first consumes the body's scroll offset. In the
        // other direction only the remainder past the expanded anchor scrolls.
        const qreal consumed = qBound<qreal>(-m_initialY, delta, 0);
        const qreal position = m_origin + delta - consumed;
        state->dragTo(position);
        if (!m_fromHandle)
            m_scroll->moveTo(m_initialY + consumed + qMax<qreal>(0, position - height()));
    } else {
        m_scroll->moveTo(m_initialY + delta);
    }
    return true;
}

void SheetSurface::release()
{
    const bool active = m_active;
    m_pressed = m_active = false;
    if (!active || !m_owner->sheetState()) return;
    if (m_elapsed.elapsed() > 100) m_velocity = 0;
    if (m_sheetDrag) m_owner->sheetState()->settle(m_velocity);
    else m_scroll->flick(m_velocity);
}

void SheetSurface::cancel()
{
    m_pressed = m_active = false;
    if (m_scroll) m_scroll->cancelFlick();
    if (auto *state = m_owner->sheetState()) state->cancelDrag();
}

void SheetSurface::mousePressEvent(QMouseEvent *event) { press(event->scenePosition()); }
void SheetSurface::mouseMoveEvent(QMouseEvent *event) { move(event->scenePosition(), event->point(0).velocity().y()); }
void SheetSurface::mouseReleaseEvent(QMouseEvent *) { release(); }
void SheetSurface::mouseUngrabEvent() { cancel(); }
void SheetSurface::touchUngrabEvent() { cancel(); }

void SheetSurface::touchEvent(QTouchEvent *event)
{
    if (event->type() == QEvent::TouchCancel) return cancel();
    if (event->points().isEmpty()) return;
    const auto &point = event->point(0);
    if (event->type() == QEvent::TouchBegin) press(point.scenePosition());
    else if (event->type() == QEvent::TouchUpdate) move(point.scenePosition(), point.velocity().y());
    else if (event->type() == QEvent::TouchEnd) release();
    event->accept();
}

bool SheetSurface::childMouseEventFilter(QQuickItem *, QEvent *event)
{
    if (!isEnabled()) return false;
    switch (event->type()) {
    case QEvent::MouseButtonPress:
        press(static_cast<QMouseEvent *>(event)->scenePosition());
        break;
    case QEvent::MouseMove: {
        auto *mouse = static_cast<QMouseEvent *>(event);
        if (move(mouse->scenePosition(), mouse->point(0).velocity().y())) {
            grabMouse();
            return true;
        }
        break;
    }
    case QEvent::TouchBegin:
        press(static_cast<QTouchEvent *>(event)->point(0).scenePosition());
        break;
    case QEvent::TouchUpdate: {
        auto *touch = static_cast<QTouchEvent *>(event);
        const auto &point = touch->point(0);
        if (move(point.scenePosition(), point.velocity().y())) {
            touch->setExclusiveGrabber(point, this);
            return true;
        }
        break;
    }
    case QEvent::TouchEnd:
    case QEvent::MouseButtonRelease: {
        const bool intercepted = m_active;
        release();
        return intercepted;
    }
    case QEvent::TouchCancel: cancel(); break;
    default: break;
    }
    return false;
}

} // namespace md3e
