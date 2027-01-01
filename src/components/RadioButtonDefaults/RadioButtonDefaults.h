#pragma once

#include "../RadioButtonColors/RadioButtonColors.h"
#include "../Style/Defaults.h"

namespace md3e {

class RadioButtonDefaults : public style::Defaults {
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON

  public:
    using style::Defaults::Defaults;
    static RadioButtonDefaults *instance()
    {
        static RadioButtonDefaults defaults;
        return &defaults;
    }
    Q_INVOKABLE RadioButtonColors * colors(const QVariantMap &overrides = {}) const;
};

} // namespace md3e
