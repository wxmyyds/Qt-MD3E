#pragma once

#include "../NavigationItemColors/NavigationItemColors.h"
#include "../NavigationItemIconPosition/NavigationItemIconPosition.h"
#include "../Style/Defaults.h"

namespace md3e {

class WideNavigationRailItemDefaults : public style::Defaults {
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON

  public:
    using style::Defaults::Defaults;
    static WideNavigationRailItemDefaults *instance()
    {
        static WideNavigationRailItemDefaults defaults;
        return &defaults;
    }
    Q_INVOKABLE NavigationItemColors * colors(const QVariantMap &overrides = {}) const;
    Q_INVOKABLE int iconPositionFor(bool railExpanded) const;
    Q_INVOKABLE QVariantMap indicatorPadding(bool railExpanded) const;
};

} // namespace md3e
