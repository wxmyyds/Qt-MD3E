#include "TooltipDefaults.h"

namespace md3e {

RichTooltipColors * TooltipDefaults::richTooltipColors(const QVariantMap &overrides) const
{
    return style::make<RichTooltipColors>(overrides);
}

} // namespace md3e
