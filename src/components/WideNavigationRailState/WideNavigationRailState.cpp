#include "WideNavigationRailState.h"

#include "Appearance.h"
#include "../Style/StateMotion.h"

namespace md3e {

// Integer values of the public WideNavigationRailValue.Value contract.
static constexpr int Collapsed = 0;
static constexpr int Expanded = 1;

WideNavigationRailState::WideNavigationRailState(QObject *parent)
    : QObject(parent), m_initialValue(Collapsed),
      m_currentValue(m_initialValue), m_targetValue(m_initialValue), m_motion(this, "_progress")
{
    connect(&m_motion, &QAbstractAnimation::stateChanged, this, &WideNavigationRailState::isAnimatingChanged);
    connect(&m_motion, &QAbstractAnimation::finished, this, [this] { setCurrentValue(m_targetValue); });
}

void WideNavigationRailState::setInitialValue(int value)
{
    if (m_initialValue == value)
        return;
    m_initialValue = value;
    if (m_usesInitial)
        applyValue(value);
    emit initialValueChanged();
}

void WideNavigationRailState::setCurrentValue(int value)
{
    if (m_currentValue == value)
        return;
    m_currentValue = value;
    emit currentValueChanged();
}

void WideNavigationRailState::setTargetValue(int value)
{
    if (m_targetValue == value)
        return;
    m_targetValue = value;
    emit targetValueChanged();
}

void WideNavigationRailState::setProgress(qreal progress)
{
    if (m_progress == progress)
        return;
    m_progress = progress;
    emit _progressChanged();
}

void WideNavigationRailState::expand()
{
    animateTo(Expanded);
}

void WideNavigationRailState::collapse()
{
    animateTo(Collapsed);
}

void WideNavigationRailState::toggle()
{
    if (m_targetValue == Expanded)
        collapse();
    else
        expand();
}

void WideNavigationRailState::applyValue(int value)
{
    setTargetValue(value);
    if (m_targetValue != value)
        return;
    setCurrentValue(value);
    if (m_targetValue == value)
        setProgress(value == Expanded ? 1 : 0);
}

void WideNavigationRailState::snapTo(int value)
{
    m_usesInitial = false;
    m_motion.stop();
    applyValue(value);
}

void WideNavigationRailState::animateTo(int value)
{
    m_usesInitial = false;
    // A target or animation notification can synchronously reverse the request.
    setTargetValue(value);
    if (m_targetValue != value)
        return;
    m_motion.stop();
    if (m_targetValue != value)
        return;
    const qreal goal = value == Expanded ? 1 : 0;
    if (qAbs(m_progress - goal) < 0.001) {
        setProgress(goal);
        if (m_targetValue == value)
            setCurrentValue(value);
        return;
    }
    // Sample the active theme at each start, including an in-flight reversal.
    m_motion.setDuration(Appearance::token("defaultSpatial.duration").toInt());
    m_motion.setEasingCurve(detail::stateMotionCurve(QEasingCurve::BezierSpline,
                                                     Appearance::token("defaultSpatial.curve")));
    m_motion.setStartValue(m_progress);
    m_motion.setEndValue(goal);
    m_motion.start();
}

} // namespace md3e
