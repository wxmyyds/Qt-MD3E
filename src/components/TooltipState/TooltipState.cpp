#include "TooltipState.h"

namespace md3e {

void TooltipState::setInitialIsVisible(bool visible)
{
    if (m_initialIsVisible == visible)
        return;
    m_initialIsVisible = visible;
    if (m_followsInitial) {
        m_isVisible = visible;
        emit isVisibleChanged();
    }
    emit initialIsVisibleChanged();
}

void TooltipState::setIsPersistent(bool persistent)
{
    if (m_isPersistent == persistent)
        return;
    m_isPersistent = persistent;
    emit isPersistentChanged();
}

void TooltipState::setIsVisible(bool visible)
{
    // An explicit show/dismiss takes ownership even if visibility didn't change.
    m_followsInitial = false;
    if (m_isVisible == visible)
        return;
    m_isVisible = visible;
    emit isVisibleChanged();
}

} // namespace md3e
