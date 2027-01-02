#include "ToggleButtonElevation.h"

namespace md3e {

ToggleButtonElevation::ToggleButtonElevation(QObject *parent) : ButtonElevation(parent)
{
}

ToggleButtonElevation *ToggleButtonElevation::copy(const QVariantMap &overrides) const
{
    auto *result = new ToggleButtonElevation;
    style::copyProperties(this, result, overrides);
    return result;
}

} // namespace md3e
