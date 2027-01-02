#include "SearchBarState.h"

#include "Appearance.h"
#include "../Style/StateMotion.h"

#include <QQmlInfo>

namespace md3e {

SearchBarState::SearchBarState(QObject *parent)
    : QObject(parent), m_motion(this, "_position")
{
    connect(&m_motion, &QAbstractAnimation::stateChanged, this, [this] {
        updatePresent();
        emit isAnimatingChanged();
    });
    connect(Appearance::instance(), &Appearance::tokensChanged, this, &SearchBarState::refreshMotion);
    refreshMotion();
}

void SearchBarState::componentComplete()
{
    snapTo(m_initialValue == Expanded ? 1 : 0);
}

void SearchBarState::setInitialValue(int value)
{
    if (m_initialValue == value)
        return;
    m_initialValue = value;
    // Native instances have no parser completion callback.
    if (m_usesInitial) {
        setTarget(value == Expanded ? 1 : 0);
        setPosition(m_target);
    }
    emit initialValueChanged();
}

void SearchBarState::setAnimationSpecForExpand(QObject *spec)
{
    m_expand.overridden = true;
    updateSpec(m_expand, spec, &SearchBarState::animationSpecForExpandChanged);
}

void SearchBarState::setAnimationSpecForCollapse(QObject *spec)
{
    m_collapse.overridden = true;
    updateSpec(m_collapse, spec, &SearchBarState::animationSpecForCollapseChanged);
}

void SearchBarState::refreshMotion()
{
    if (m_expand.overridden && m_collapse.overridden)
        return;
    auto *motion = Appearance::token("search.motion").value<QObject *>();
    if (!m_expand.overridden)
        updateSpec(m_expand, motion, &SearchBarState::animationSpecForExpandChanged);
    if (!m_collapse.overridden)
        updateSpec(m_collapse, motion, &SearchBarState::animationSpecForCollapseChanged);
}

void SearchBarState::updateSpec(Motion &motion, QObject *spec, void (SearchBarState::*changed)())
{
    if (motion.spec == spec)
        return;
    disconnect(motion.destroyed);
    motion.spec = spec;
    if (spec)
        motion.destroyed = connect(spec, &QObject::destroyed, this, changed);
    emit (this->*changed)();
}

void SearchBarState::setBar(QQuickItem *bar)
{
    if (m_bar == bar)
        return;
    disconnect(m_barDestroyed);
    m_bar = bar;
    if (bar)
        m_barDestroyed = connect(bar, &QObject::destroyed, this, &SearchBarState::_barChanged);
    emit _barChanged();
}

void SearchBarState::setPosition(qreal position)
{
    if (m_position == position)
        return;
    const qreal previousProgress = progress();
    const int previousValue = currentValue();
    // Keep spring overshoot for reversals; only the public progress is clamped.
    m_position = position;
    updatePresent();
    if (previousValue != currentValue())
        emit currentValueChanged();
    if (previousProgress != progress())
        emit progressChanged();
    emit _positionChanged();
}

void SearchBarState::setTarget(qreal target)
{
    if (m_target == target)
        return;
    const int previousValue = targetValue();
    m_target = target;
    updatePresent();
    if (previousValue != targetValue())
        emit targetValueChanged();
    emit _targetChanged();
}

void SearchBarState::updatePresent()
{
    const bool present = m_target > 0 || m_position > 0 || isAnimating();
    if (m_present == present)
        return;
    m_present = present;
    emit _presentChanged();
}

void SearchBarState::animateToExpanded()
{
    animate(1, m_expand.spec);
}

void SearchBarState::animateToCollapsed()
{
    animate(0, m_collapse.spec);
}

void SearchBarState::animate(qreal to, QObject *spec)
{
    m_usesInitial = false;
    if (m_target == to && (isAnimating() || m_position == to))
        return;
    if (!spec) {
        qmlWarning(this) << "Search motion requires an animation spec";
        return;
    }
    const int duration = spec->property("duration").toInt();
    const auto type = QEasingCurve::Type(spec->property("type").toInt());
    const auto easing = detail::stateMotionCurve(type, spec->property("bezierCurve"));
    // Stopping and publishing the target both run user handlers synchronously.
    // A newer snap or reversal must win over this pending animation.
    const auto request = ++m_motionRequest;
    m_motion.stop();
    if (request != m_motionRequest)
        return;
    setTarget(to);
    if (request != m_motionRequest)
        return;
    m_motion.setStartValue(m_position);
    m_motion.setEndValue(to);
    m_motion.setDuration(duration);
    m_motion.setEasingCurve(easing);
    m_motion.start();
}

void SearchBarState::snapTo(qreal fraction)
{
    m_usesInitial = false;
    const auto request = ++m_motionRequest;
    m_motion.stop();
    if (request != m_motionRequest)
        return;
    setTarget(qBound<qreal>(0, fraction, 1));
    if (request == m_motionRequest)
        setPosition(m_target);
}

} // namespace md3e
