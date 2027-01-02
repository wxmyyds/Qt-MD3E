#pragma once

#include "../NavigationItemColors/NavigationItemColors.h"
#include "../Style/Defaults.h"

namespace md3e {

class ShortNavigationBarItemDefaults : public style::Defaults {
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON

  public:
    using style::Defaults::Defaults;
    static ShortNavigationBarItemDefaults *instance()
    {
        static ShortNavigationBarItemDefaults defaults;
        return &defaults;
    }
    Q_INVOKABLE NavigationItemColors * colors(const QVariantMap &overrides = {}) const;
};

} // namespace md3e
