#include "CarouselState.h"

#include <QQmlInfo>

#include <cmath>
#include <limits>

namespace md3e {

void CarouselState::setInitialItem(int item)
{
    if (m_initialItem == item)
        return;
    m_initialItem = item;
    if (m_followsInitial)
        updateCurrentItem(item);
    emit initialItemChanged();
}

void CarouselState::setItemCount(const QJSValue &itemCount)
{
    if (m_itemCount.strictlyEquals(itemCount))
        return;
    const int oldCount = count();
    m_itemCount = itemCount;
    const int newCount = count();
    if (boundedItem(m_currentItem, oldCount) != boundedItem(m_currentItem, newCount))
        emit currentItemChanged();
    if (newCount != oldCount)
        emit _countChanged();
    emit itemCountChanged();
}

int CarouselState::count() const
{
    // Invoke a supplied count provider at the point of use, so bindings reading
    // count or currentItem also observe the model properties it reads.
    const QJSValue result = m_itemCount.isCallable() ? m_itemCount.call() : m_itemCount;
    if (result.isError()) {
        qmlWarning(this) << result.toString();
        return 0;
    }
    const qreal value = result.toNumber();
    if (!(value > 0))
        return 0;
    return int(qMin<qreal>(value, std::numeric_limits<int>::max()));
}

int CarouselState::boundedItem(qreal item, int count)
{
    if (count <= 1 || !(item > 0))
        return 0;
    return int(std::round(qMin<qreal>(item, count - 1)));
}

int CarouselState::currentItem() const
{
    return boundedItem(m_currentItem, count());
}

void CarouselState::setCurrentItem(int item)
{
    m_followsInitial = false;
    updateCurrentItem(item);
}

void CarouselState::updateCurrentItem(int item)
{
    if (m_currentItem == item)
        return;
    const int size = count();
    const int before = boundedItem(m_currentItem, size);
    m_currentItem = item;
    if (boundedItem(item, size) != before)
        emit currentItemChanged();
    emit _currentItemChanged();
}

void CarouselState::setOffsetFraction(qreal fraction)
{
    if (m_offsetFraction == fraction)
        return;
    m_offsetFraction = fraction;
    emit currentItemOffsetFractionChanged();
}

void CarouselState::setScrolling(bool scrolling)
{
    if (m_scrolling == scrolling)
        return;
    m_scrolling = scrolling;
    emit isScrollInProgressChanged();
}

void CarouselState::scrollToItem(qreal item)
{
    const int target = boundedItem(item, count());
    setCurrentItem(target);
    setOffsetFraction(0);
    emit _jumpRequested(target, false);
}

void CarouselState::animateScrollToItem(qreal item)
{
    // The carousel owns the spring and reports the nearest item as it moves.
    emit _jumpRequested(boundedItem(item, count()), true);
}

} // namespace md3e
