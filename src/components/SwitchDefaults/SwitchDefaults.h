#pragma once

#include "../Style/Defaults.h"
#include "../SwitchColors/SwitchColors.h"

namespace md3e {

class SwitchDefaults : public style::Defaults {
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    Q_PROPERTY(qreal iconSize READ iconSize NOTIFY tokensChanged FINAL)

  public:
    using style::Defaults::Defaults;
    static SwitchDefaults *instance()
    {
        static SwitchDefaults defaults;
        return &defaults;
    }
    qreal iconSize() const { return Appearance::token("switchControl.iconSize").toReal(); }
    Q_INVOKABLE SwitchColors * colors(const QVariantMap &overrides = {}) const;
};

} // namespace md3e
