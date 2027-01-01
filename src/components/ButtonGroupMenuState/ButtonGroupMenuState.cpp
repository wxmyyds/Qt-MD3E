#include "ButtonGroupMenuState.h"

namespace md3e {

void ButtonGroupMenuState::setInitialIsExpanded(bool expanded)
{
    if (m_initial == expanded)
        return;
    m_initial = expanded;
    if (!m_explicit) {
        m_expanded = expanded;
        emit isExpandedChanged();
    }
    emit initialIsExpandedChanged();
}

void ButtonGroupMenuState::setIsExpanded(bool expanded)
{
    m_explicit = true;
    if (m_expanded == expanded)
        return;
    m_expanded = expanded;
    emit isExpandedChanged();
}

} // namespace md3e
