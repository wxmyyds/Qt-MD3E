#include "ShortNavigationBarItemDefaults.h"

namespace md3e {

NavigationItemColors * ShortNavigationBarItemDefaults::colors(const QVariantMap &overrides) const
{
    return style::make<NavigationItemColors>(overrides);
}

} // namespace md3e
