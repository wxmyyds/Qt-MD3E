#pragma once

#include "../Style/StyleValues.h"
#include "../ButtonElevation/ButtonElevation.h"

namespace md3e {

class ToggleButtonElevation : public ButtonElevation {
    Q_OBJECT
    QML_ELEMENT


  public:
    explicit ToggleButtonElevation(QObject *parent = nullptr);
    Q_INVOKABLE ToggleButtonElevation *copy(const QVariantMap &overrides = {}) const override;
};

} // namespace md3e
