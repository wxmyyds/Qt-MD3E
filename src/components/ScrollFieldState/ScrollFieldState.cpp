#include "ScrollFieldState.h"

#include "../TooltipBox/MessageItems.h"

#include <QAbstractAnimation>
#include <QPropertyAnimation>
#include <QtGlobal>

namespace md3e {
namespace {

int clampOption(int option, int count)
{
    if (count <= 0)
        return -1;
    return qBound(0, option, count - 1);
}

} // namespace

ScrollFieldState::ScrollFieldState(QObject *parent) : QObject(parent), m_snap(new QPropertyAnimation(this, "_position", this))
{
    connect(m_snap, &QAbstractAnimation::finished, this, &ScrollFieldState::finishSnap);
}

ScrollFieldState::~ScrollFieldState() = default;

void ScrollFieldState::componentComplete()
{
    m_ready = true;
    scrollToOption(m_index);
}

void ScrollFieldState::setItemCount(int value)
{
    value = qMax(0, value);
    if (m_itemCount == value)
        return;
    m_itemCount = value;
    emit itemCountChanged();
    emit targetOptionChanged();
    if (m_ready)
        scrollToOption(m_selectedOption);
}

void ScrollFieldState::setIndex(int value)
{
    if (m_index == value)
        return;
    m_index = value;
    emit indexChanged();
    // index is an initialization parameter by design.
}

void ScrollFieldState::setSelectedOption(int value)
{
    if (m_ready) {
        scrollToOption(value);
        return;
    }
    if (m_selectedOption == value) return;
    m_selectedOption = value;
    emit selectedOptionChanged();
}

int ScrollFieldState::targetOption() const
{
    return wrappedPage(m_snapRunning ? m_snapTo : qRound64(m_position));
}

int ScrollFieldState::_wrap(int page) const
{
    return wrappedPage(page);
}

int ScrollFieldState::wrappedPage(qint64 page) const
{
    if (m_itemCount <= 0) return -1;
    const int option = int(page % m_itemCount);
    return option < 0 ? option + m_itemCount : option;
}

int ScrollFieldState::_clamp(int option) const
{
    return clampOption(option, m_itemCount);
}

void ScrollFieldState::setPosition(qreal value)
{
    if (qFuzzyCompare(m_position, value))
        return;
    const int oldTarget = targetOption();
    m_position = value;
    emit positionChanged();
    syncSelected();
    if (oldTarget != targetOption())
        emit targetOptionChanged();
}

void ScrollFieldState::setDragging(bool value)
{
    if (m_dragging == value)
        return;
    const bool oldProgress = isScrollInProgress();
    m_dragging = value;
    emit draggingChanged();
    if (oldProgress != isScrollInProgress())
        emit isScrollInProgressChanged();
}

void ScrollFieldState::syncSelected()
{
    const int option = wrappedPage(qRound64(m_position));
    if (option < 0 || option == m_selectedOption)
        return;
    m_selectedOption = option;
    emit selectedOptionChanged();
}

void ScrollFieldState::setSnapRunning(bool running)
{
    if (m_snapRunning == running)
        return;
    const bool oldProgress = isScrollInProgress();
    const int oldTarget = targetOption();
    m_snapRunning = running;
    if (oldTarget != targetOption()) emit targetOptionChanged();
    if (oldProgress != isScrollInProgress())
        emit isScrollInProgressChanged();
}

void ScrollFieldState::stopSnap()
{
    if (m_snap->state() != QAbstractAnimation::Stopped)
        m_snap->stop();
    setSnapRunning(false);
}

void ScrollFieldState::scrollToOption(int option)
{
    stopSnap();
    setDragging(false);
    const int target = _clamp(option);
    setPosition(target);
    syncSelected();
    if (target < 0 && m_selectedOption != -1) {
        m_selectedOption = -1;
        emit selectedOptionChanged();
    }
}

void ScrollFieldState::animateScrollToOption(int option)
{
    if (m_itemCount <= 0)
        return;
    const int target = _clamp(option);
    settle(qRound64(m_position) + target - m_selectedOption);
}

void ScrollFieldState::_step(int delta)
{
    if (m_itemCount <= 1)
        return;
    const qint64 page = m_snapRunning ? m_snapTo : qRound64(m_position);
    settle(page + delta);
}

void ScrollFieldState::_settle(int page)
{
    settle(page);
}

void ScrollFieldState::settle(qint64 page)
{
    if (m_itemCount <= 0)
        return;
    stopSnap();
    setDragging(false);
    m_snapTo = page;
    if (qFuzzyCompare(m_position, qreal(page))) {
        finishSnap();
        return;
    }
    message::motion(*m_snap, "scrollField.snapMotion", m_position, qreal(page));
    setSnapRunning(true);
    // A target/progress observer may already have canceled or replaced this snap.
    if (m_snapRunning && m_snap->state() == QAbstractAnimation::Stopped)
        m_snap->start();
}

void ScrollFieldState::finishSnap()
{
    setSnapRunning(false);
    setDragging(false);
    syncSelected();
    emit _settled(selectedOption());
}

} // namespace md3e
