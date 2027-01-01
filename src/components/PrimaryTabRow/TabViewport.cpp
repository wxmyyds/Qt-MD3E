#include "TabViewport.h"
#include "../TooltipBox/MessageItems.h"
#include <QGuiApplication>
#include <QPointerEvent>
#include <QStyleHints>

namespace md3e {

void TabScrollState::setValue(qreal value)
{
    if (value == m_value) return;
    m_value = value;
    emit valueChanged();
}

void TabScrollState::update(qreal maximum, bool moving)
{
    if (m_maximum != maximum) {
        m_maximum = maximum;
        emit maximumChanged();
    }
    if (m_moving != moving) {
        m_moving = moving;
        emit movingChanged();
    }
}

TabViewport::TabViewport(QQuickItem *parent) : QQuickItem(parent), m_content(new QQuickItem(this))
{
    setObjectName(QStringLiteral("tabViewport"));
    setFiltersChildMouseEvents(true);
    setAcceptTouchEvents(true);
    setAcceptedMouseButtons(Qt::LeftButton);
    connect(&m_motion, &QVariantAnimation::valueChanged, this, [this](const QVariant &v) { setOffset(v.toReal()); });
    connect(&m_motion, &QVariantAnimation::stateChanged, this, &TabViewport::changed);
    connect(&m_motion, &QVariantAnimation::finished, this, [this] { setOffset(m_motion.endValue().toReal()); });
}

void TabViewport::resize(QSizeF view, qreal width)
{
    if (view == size() && width == extent()) return;
    setSize(view);
    m_content->setSize({width, height()});
    setOffset(offset());
    emit changed();
}

void TabViewport::setOffset(qreal x)
{
    x = qBound(0., x, range());
    if (x == offset()) return;
    m_content->setX(-x);
    emit changed();
}

void TabViewport::stop()
{
    m_motion.stop();
    m_timer.invalidate();
    if (std::exchange(m_dragging, false)) emit changed();
}

void TabViewport::scroll(qreal x, bool animate)
{
    stop();
    x = qBound(0., x, range());
    if (!animate || x == offset()) {
        setOffset(x);
        return;
    }
    message::motion(m_motion, "tabs.spatialMotion", offset(), x);
    m_motion.start();
}

bool TabViewport::drag(QPointerEvent *event)
{
    if (range() <= 0 || !event->pointCount()) return false;
    const auto &point = event->point(0);
    const auto pos = mapFromScene(point.scenePosition());
    if (event->isBeginEvent()) {
        stop();
        m_start = pos;
        m_last = pos.x();
        m_velocity = 0;
        m_timer.start();
    } else if (!m_timer.isValid()) {
        return false;
    } else if (event->isEndEvent()) {
        m_timer.invalidate();
        if (!std::exchange(m_dragging, false)) return false;
        if (qAbs(m_velocity) > .1) {
            const int duration = qBound(100, int(qAbs(m_velocity) * 200), 640);
            m_motion.setDuration(duration);
            m_motion.setEasingCurve(QEasingCurve::OutQuad);
            m_motion.setStartValue(offset());
            m_motion.setEndValue(qBound(0., offset() + m_velocity * duration / 2, range()));
            m_motion.start();
        }
        emit changed();
        return true;
    } else {
        const auto delta = pos - m_start;
        if (!m_dragging && qAbs(delta.x()) > QGuiApplication::styleHints()->startDragDistance()
            && qAbs(delta.x()) > qAbs(delta.y())) {
            m_dragging = true;
            event->setExclusiveGrabber(point, this);
            emit changed();
        }
        if (m_dragging) {
            m_velocity = (m_last - pos.x()) / qMax<qint64>(1, m_timer.restart());
            setOffset(offset() + m_last - pos.x());
            m_last = pos.x();
        }
    }
    return m_dragging;
}

bool TabViewport::childMouseEventFilter(QQuickItem *child, QEvent *event)
{
    if (child->keepMouseGrab() || child->keepTouchGrab()) return false;
    switch (event->type()) {
    case QEvent::TouchBegin:
    case QEvent::TouchUpdate:
    case QEvent::TouchEnd:
    case QEvent::MouseButtonPress:
    case QEvent::MouseMove:
    case QEvent::MouseButtonRelease:
        return drag(static_cast<QPointerEvent *>(event));
    default: return false;
    }
}

void TabViewport::mousePressEvent(QMouseEvent *event) { drag(event); event->setAccepted(range() > 0); }
void TabViewport::mouseMoveEvent(QMouseEvent *event) { drag(event); }
void TabViewport::mouseReleaseEvent(QMouseEvent *event) { drag(event); }
void TabViewport::mouseUngrabEvent() { if (m_dragging) stop(); }
void TabViewport::touchEvent(QTouchEvent *event) { drag(event); event->setAccepted(range() > 0); }
void TabViewport::touchUngrabEvent() { if (m_dragging) stop(); }
void TabViewport::wheelEvent(QWheelEvent *event)
{
    const bool pixels = !event->pixelDelta().isNull();
    const auto delta = pixels ? event->pixelDelta() : event->angleDelta();
    const int amount = delta.x() ? delta.x() : delta.y();
    if (!amount || range() <= 0) { event->ignore(); return; }
    scroll(offset() - (pixels ? amount : amount * message::metric("tabs.minTabWidth") / 120), false);
    event->accept();
}

} // namespace md3e
