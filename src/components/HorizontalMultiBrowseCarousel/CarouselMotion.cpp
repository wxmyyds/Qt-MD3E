#include "CarouselBase.h"

#include "Appearance.h"

#include <QGuiApplication>
#include <QStyleHints>
#include <QWheelEvent>
#include <cmath>

namespace md3e {

bool CarouselBase::interactive() const
{
    return isEnabled() && m_scrollEnabled && m_maxScroll > 0;
}

void CarouselBase::handleDisabled()
{
    if (!interactive() && m_state && (m_pressed || m_state->isScrollInProgress()))
        positionAt(m_state->currentItem(), false);
}

void CarouselBase::setOffset(qreal offset)
{
    const qreal previous = m_offset;
    m_offset = qBound(0., offset, m_maxScroll);
    m_page = pageAt(m_offset);
    updateDelegates();
    if (previous != m_offset)
        emit scrollOffsetChanged();
}

void CarouselBase::positionAt(int item, bool animated)
{
    if (!isComponentComplete())
        return;
    const int stop = stopForItem(item);
    const bool jump = qAbs(stop - m_page) > 3;
    animated = animated && isVisible();
    if (!animated || jump || m_flicking || m_pressed)
        interrupt();
    m_wheelEnd.stop();
    m_requested = item;
    if (animated && jump)
        setOffset(offsetAt(stop + (stop > m_page ? -2 : 2)));
    settle(offsetAt(stop), m_animation.state() == QAbstractAnimation::Running ? m_speed : 0, animated);
}

void CarouselBase::interrupt()
{
    m_animation.stop();
    m_wheelEnd.stop();
    m_dragging = m_pressed = m_flicking = false;
    setKeepMouseGrab(false);
}

void CarouselBase::settle(qreal destination, qreal speed, bool animated)
{
    m_destination = qBound(0., destination, m_maxScroll);
    const qreal distance = m_destination - m_offset;
    m_flicking = false;
    const qreal stiffness = Appearance::token("carousel.snapStiffness").toReal();
    if (!animated || qAbs(distance) < .25 || stiffness <= 0) {
        m_animation.stop();
        setOffset(m_destination);
    } else {
        const qreal sign = distance > 0 ? 1 : -1;
        m_speed = sign * qBound(0., sign * speed, qAbs(distance) * std::sqrt(stiffness));
        if (m_animation.state() != QAbstractAnimation::Running) {
            m_previousTime = 0;
            m_animation.start();
        }
    }
    sync();
}

void CarouselBase::tick(int time)
{
    const qreal t = (time - m_previousTime) / 1000.;
    m_previousTime = time;
    if (t <= 0)
        return;
    if (m_flicking) {
        const qreal deceleration = Appearance::token("carousel.decelerationPagesPerSecondSquared").toReal() * m_step;
        const qreal speed = qAbs(m_speed);
        const qreal sign = m_speed > 0 ? 1 : -1;
        const qreal dt = deceleration > 0 ? qMin(t, speed / deceleration) : t;
        setOffset(m_offset + sign * (speed - deceleration * dt / 2) * dt);
        m_speed = sign * qMax(0., speed - deceleration * dt);
        if (!m_speed || m_offset <= 0 || m_offset >= m_maxScroll) {
            interrupt();
            if (m_fling != QLatin1String("noSnap")) {
                settle(offsetAt(qRound(m_page)), 0);
                return;
            }
        } else if (m_fling == QLatin1String("multiBrowse") && deceleration > 0) {
            const qreal end = qBound(0., m_offset + m_speed * qAbs(m_speed) / (2 * deceleration), m_maxScroll);
            const qreal destination = offsetAt(qRound(pageAt(end)));
            const qreal travel = destination - m_offset;
            if (travel * m_speed > 0 && qAbs(travel) <= m_step) {
                settle(destination, m_speed);
                return;
            }
        }
    } else {
        // Exact solution of a critically damped spring. Retargeting preserves
        // both the current position and the component of velocity toward it.
        const qreal frequency = std::sqrt(qMax(0., Appearance::token("carousel.snapStiffness").toReal()));
        const qreal delta = m_offset - m_destination;
        const qreal c = m_speed + frequency * delta;
        const qreal decay = std::exp(-frequency * t);
        const qreal remaining = (delta + c * t) * decay;
        m_speed = (m_speed - frequency * c * t) * decay;
        if (qAbs(remaining) < .25 || !frequency) {
            m_animation.stop();
            setOffset(m_destination);
        } else {
            setOffset(m_destination + remaining);
        }
    }
    sync();
}

void CarouselBase::keyPressEvent(QKeyEvent *event)
{
    const int key = event->key();
    const bool forward = key == (m_rtl ? Qt::Key_Left : Qt::Key_Right);
    const bool back = key == (m_rtl ? Qt::Key_Right : Qt::Key_Left);
    if (!m_state || !isVisible() || !m_scrollEnabled || m_count < 2
        || (!forward && !back && key != Qt::Key_Home && key != Qt::Key_End)) {
        event->ignore();
        return;
    }
    event->accept();
    int from = m_animation.state() == QAbstractAnimation::Running && m_requested >= 0
        ? m_requested : m_state->currentItem();
    for (auto it = m_slots.cbegin(); it != m_slots.cend(); ++it) {
        auto *clip = it.value()->parentItem();
        if (clip->hasActiveFocus()) {
            from = it.key();
            clip->setFocus(false);
            break;
        }
    }
    m_focusReason = Qt::TabFocusReason;
    m_state->animateScrollToItem(key == Qt::Key_Home ? 0 : key == Qt::Key_End ? m_count - 1 : from + (forward ? 1 : -1));
}

void CarouselBase::wheelEvent(QWheelEvent *event)
{
    if (!interactive()) {
        event->ignore();
        return;
    }
    const QPoint pixel = event->pixelDelta(), angle = event->angleDelta();
    const bool horizontal = pixel.x() || (!pixel.y() && angle.x());
    const int sign = horizontal && m_rtl ? 1 : -1;
    const int pixels = horizontal ? pixel.x() : pixel.y();
    const int amount = horizontal ? angle.x() : angle.y();
    event->setAccepted(pixels || amount);
    if (!event->isAccepted())
        return;
    m_focusReason = Qt::MouseFocusReason;
    if (pixels) {
        interrupt();
        m_requested = -1;
        m_wheelEnd.start(Appearance::token("carousel.wheelSettleDelay").toInt());
        setOffset(m_offset + sign * pixels);
        sync();
        return;
    }
    const qreal notches = sign * amount / 120.;
    const bool free = m_fling == QLatin1String("noSnap");
    m_remainder += free ? 0 : notches;
    const int steps = int(m_remainder);
    m_remainder -= steps;
    if (!free && !steps)
        return;
    const bool running = m_animation.state() == QAbstractAnimation::Running && !m_flicking;
    const qreal base = running ? m_destination : m_offset;
    m_wheelEnd.stop();
    m_requested = -1;
    const qreal target = free ? base + notches * QGuiApplication::styleHints()->wheelScrollLines()
                                          * Appearance::token("carousel.wheelLineHeight").toReal()
                              : offsetAt(qRound(pageAt(base)) + steps);
    settle(target, running ? m_speed : 0);
}

bool CarouselBase::press(const QPointF &point, quint64 time)
{
    if (!interactive() || !m_view->contains(m_view->mapFromItem(this, point)))
        return false;
    m_interrupted = m_animation.state() == QAbstractAnimation::Running || m_wheelEnd.isActive();
    interrupt();
    m_pressed = true;
    m_origin = point;
    m_originOffset = m_offset;
    m_lastX = point.x();
    m_velocity = 0;
    m_lastTime = time;
    m_focusReason = Qt::MouseFocusReason;
    if (m_interrupted)
        sync();
    return true;
}

bool CarouselBase::move(const QPointF &point, quint64 time)
{
    if (!m_pressed)
        return false;
    const qreal sign = m_rtl ? 1 : -1;
    const qreal dx = point.x() - m_origin.x();
    if (!m_dragging) {
        if (qAbs(dx) < QGuiApplication::styleHints()->startDragDistance() || qAbs(dx) < qAbs(point.y() - m_origin.y()))
            return false;
        m_dragging = true;
        m_requested = -1;
        setKeepMouseGrab(true);
    }
    if (time > m_lastTime) {
        const qreal sample = sign * (point.x() - m_lastX) * 1000. / (time - m_lastTime);
        m_velocity = m_velocity == 0 ? sample : .6 * sample + .4 * m_velocity;
    }
    m_lastTime = time;
    m_lastX = point.x();
    setOffset(m_originOffset + sign * dx);
    sync();
    return true;
}

void CarouselBase::release(quint64 time)
{
    if (!m_pressed)
        return;
    const bool drag = m_dragging;
    m_dragging = m_pressed = false;
    setKeepMouseGrab(false);
    if (!drag && !m_interrupted)
        return;
    const qreal limit = qMax(0., Appearance::token("carousel.maxFlickPagesPerSecond").toReal() * m_step);
    const qreal velocity = qBound(-limit, m_velocity, limit);
    if (drag && time - m_lastTime < 100 && qAbs(velocity) > 75) {
        if (m_fling == QLatin1String("singleAdvance")) {
            const int stop = velocity > 0 ? int(std::floor(m_page)) + 1 : int(std::ceil(m_page)) - 1;
            settle(offsetAt(stop), velocity);
        } else {
            m_speed = velocity;
            m_previousTime = 0;
            m_flicking = true;
            m_animation.start();
            sync();
        }
    } else if (m_fling == QLatin1String("noSnap")) {
        sync();
    } else {
        settle(offsetAt(qRound(m_page)), 0);
    }
}

void CarouselBase::mousePressEvent(QMouseEvent *event)
{
    event->setAccepted(press(event->position(), event->timestamp()));
}

void CarouselBase::mouseMoveEvent(QMouseEvent *event)
{
    move(event->position(), event->timestamp());
}

void CarouselBase::mouseReleaseEvent(QMouseEvent *event)
{
    release(event->timestamp());
}

void CarouselBase::mouseUngrabEvent()
{
    release(m_lastTime + 100);
}

bool CarouselBase::childMouseEventFilter(QQuickItem *child, QEvent *event)
{
    if (event->type() == QEvent::Wheel && interactive()) {
        wheelEvent(static_cast<QWheelEvent *>(event));
        return event->isAccepted();
    }
    if (!event->isSinglePointEvent() || child->keepMouseGrab())
        return false;
    auto *pointer = static_cast<QSinglePointEvent *>(event);
    const auto point = mapFromScene(pointer->scenePosition());
    switch (event->type()) {
    case QEvent::MouseButtonPress:
        if (pointer->button() == Qt::LeftButton)
            press(point, pointer->timestamp());
        break;
    case QEvent::MouseMove:
        if (move(point, pointer->timestamp())) {
            grabMouse();
            return true;
        }
        break;
    case QEvent::MouseButtonRelease:
        release(pointer->timestamp());
        break;
    default:
        break;
    }
    return false;
}

} // namespace md3e
