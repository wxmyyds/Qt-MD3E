#include "WideNavigationRailItemDefaults.h"

namespace md3e {

NavigationItemColors * WideNavigationRailItemDefaults::colors(const QVariantMap &overrides) const
{
    return style::make<NavigationItemColors>(overrides);
}

int WideNavigationRailItemDefaults::iconPositionFor(bool railExpanded) const
{
    return railExpanded ? NavigationItemIconPosition::Start : NavigationItemIconPosition::Top;
}

QVariantMap WideNavigationRailItemDefaults::indicatorPadding(bool railExpanded) const
{
    return {{QStringLiteral("horizontal"), 16}, {QStringLiteral("vertical"), railExpanded ? 16 : 4}};
}

} // namespace md3e
