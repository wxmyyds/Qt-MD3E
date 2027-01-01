#pragma once

#include "../Style/Defaults.h"
#include "../TimePickerColors/TimePickerColors.h"
#include "../TimePickerLayoutType/TimePickerLayoutType.h"
#include "../TimePickerShapes/TimePickerShapes.h"

namespace md3e {

class TimePickerDefaults : public style::Defaults {
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON

  public:
    using style::Defaults::Defaults;
    static TimePickerDefaults *instance()
    {
        static TimePickerDefaults defaults;
        return &defaults;
    }
    Q_INVOKABLE TimePickerColors * colors(const QVariantMap &overrides = {}) const;
    Q_INVOKABLE TimePickerColors * vibrantColors(const QVariantMap &overrides = {}) const;
    Q_INVOKABLE int layoutType() const;
    Q_INVOKABLE TimePickerShapes * shapes(const QVariantMap &overrides = {}) const;
};

} // namespace md3e
