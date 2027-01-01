#pragma once

#include "../ButtonDefaults/ButtonDefaults.h"
#include "../Style/Defaults.h"
#include "../ToggleButtonColors/ToggleButtonColors.h"
#include "../ToggleButtonDefaults/ToggleButtonDefaults.h"
#include "../ToggleButtonElevation/ToggleButtonElevation.h"
#include "../ToggleButtonShapes/ToggleButtonShapes.h"

namespace md3e {

class FilledTonalToggleButtonDefaults : public style::Defaults {
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    Q_PROPERTY(qreal size READ size NOTIFY tokensChanged FINAL)

  public:
    using style::Defaults::Defaults;
    static FilledTonalToggleButtonDefaults *instance()
    {
        static FilledTonalToggleButtonDefaults defaults;
        return &defaults;
    }
    qreal size() const { return Appearance::token("button.sizes.small.height").toReal(); }
    Q_INVOKABLE ToggleButtonColors * colors(const QVariantMap &overrides = {}) const;
    Q_INVOKABLE ToggleButtonElevation * elevation(const QVariantMap &overrides = {}) const;
    Q_INVOKABLE QVariantMap contentPaddingFor(qreal height = -1, bool start = false, bool end = false) const;
    Q_INVOKABLE ToggleButtonShapes * shapesFor(qreal height = -1) const;
    Q_INVOKABLE ToggleButtonShapes * squareShapesFor(qreal height = -1) const;
};

} // namespace md3e
