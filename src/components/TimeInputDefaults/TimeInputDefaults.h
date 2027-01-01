#pragma once

#include "../Style/Defaults.h"
#include "../TimeInputColors/TimeInputColors.h"

namespace md3e {

class TimeInputDefaults : public style::Defaults {
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON

  public:
    using style::Defaults::Defaults;
    static TimeInputDefaults *instance()
    {
        static TimeInputDefaults defaults;
        return &defaults;
    }
    Q_INVOKABLE TimeInputColors * colors(const QVariantMap &overrides = {}) const;
    Q_INVOKABLE TimeInputColors * vibrantColors(const QVariantMap &overrides = {}) const;
};

} // namespace md3e
