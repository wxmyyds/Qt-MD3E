#include "SwitchDefaults.h"

namespace md3e {

SwitchColors * SwitchDefaults::colors(const QVariantMap &overrides) const
{
    return style::make<SwitchColors>(overrides);
}

} // namespace md3e
