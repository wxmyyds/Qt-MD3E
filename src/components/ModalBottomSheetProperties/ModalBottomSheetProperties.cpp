#include "ModalBottomSheetProperties.h"

namespace md3e {

void ModalBottomSheetProperties::setShouldDismissOnBackPress(bool value)
{
    if (m_back == value)
        return;
    m_back = value;
    emit shouldDismissOnBackPressChanged();
}

void ModalBottomSheetProperties::setShouldDismissOnClickOutside(bool value)
{
    if (m_outside == value)
        return;
    m_outside = value;
    emit shouldDismissOnClickOutsideChanged();
}

} // namespace md3e
