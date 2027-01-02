#pragma once

#include "../ButtonDefaults/ButtonDefaults.h"
#include "../Style/Defaults.h"
#include "../ToggleButtonColors/ToggleButtonColors.h"
#include "../ToggleButtonElevation/ToggleButtonElevation.h"
#include "../ToggleButtonShapes/ToggleButtonShapes.h"

namespace md3e {

class ToggleButtonDefaults : public style::Defaults {
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    Q_PROPERTY(qreal minWidth READ minWidth NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal minHeight READ minHeight NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal size READ size NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal iconSize READ iconSize NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal iconSpacing READ iconSpacing NOTIFY tokensChanged FINAL)

  public:
    using style::Defaults::Defaults;
    static ToggleButtonDefaults *instance()
    {
        static ToggleButtonDefaults defaults;
        return &defaults;
    }
    qreal minWidth() const { return Appearance::token("button.minimumTarget").toReal(); }
    qreal minHeight() const { return Appearance::token("button.sizes.small.height").toReal(); }
    qreal size() const { return Appearance::token("button.sizes.small.height").toReal(); }
    qreal iconSize() const { return ButtonDefaults::instance()->smallIconSize(); }
    qreal iconSpacing() const { return ButtonDefaults::instance()->iconSpacing(); }
    Q_INVOKABLE ToggleButtonColors * colors(const QVariantMap &overrides = {}) const;
    Q_INVOKABLE ToggleButtonElevation * elevation(const QVariantMap &overrides = {}) const;
    Q_INVOKABLE ToggleButtonShapes * shapes(const QVariantMap &overrides = {}) const;
    Q_INVOKABLE qreal iconSizeFor(qreal height = -1) const;
    Q_INVOKABLE qreal iconSpacingFor(qreal height = -1) const;
    Q_INVOKABLE QObject * textStyleFor(qreal height = -1) const;
    Q_INVOKABLE QVariantMap contentPaddingFor(qreal height = -1, bool start = false, bool end = false) const;
    Q_INVOKABLE ToggleButtonShapes * shapesFor(qreal height = -1) const;
    Q_INVOKABLE ToggleButtonShapes * squareShapesFor(qreal height = -1) const;
};

} // namespace md3e
