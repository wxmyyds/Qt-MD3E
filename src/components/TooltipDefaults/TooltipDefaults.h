#pragma once

#include "../RichTooltipColors/RichTooltipColors.h"
#include "../Style/Defaults.h"

namespace md3e {

class TooltipDefaults : public style::Defaults {
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    Q_PROPERTY(QSizeF caretSize READ caretSize NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal plainTooltipMaxWidth READ plainTooltipMaxWidth NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal plainTooltipContainerShape READ plainTooltipContainerShape NOTIFY tokensChanged FINAL)
    Q_PROPERTY(QColor plainTooltipContainerColor READ plainTooltipContainerColor NOTIFY tokensChanged FINAL)
    Q_PROPERTY(QColor plainTooltipContentColor READ plainTooltipContentColor NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal richTooltipMaxWidth READ richTooltipMaxWidth NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal richTooltipContainerShape READ richTooltipContainerShape NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal spacingBetweenTooltipAndAnchor READ spacingBetweenTooltipAndAnchor NOTIFY tokensChanged FINAL)

  public:
    using style::Defaults::Defaults;
    static TooltipDefaults *instance()
    {
        static TooltipDefaults defaults;
        return &defaults;
    }
    QSizeF caretSize() const { return QSizeF(Appearance::token("tooltip.caretWidth").toReal(), Appearance::token("tooltip.caretHeight").toReal()); }
    qreal plainTooltipMaxWidth() const { return Appearance::token("tooltip.plainMaximumWidth").toReal(); }
    qreal plainTooltipContainerShape() const { return Appearance::token("tooltip.radius").toReal(); }
    QColor plainTooltipContainerColor() const { return ThemeController::instance()->colors()->inverseSurface(); }
    QColor plainTooltipContentColor() const { return ThemeController::instance()->colors()->inverseOnSurface(); }
    qreal richTooltipMaxWidth() const { return Appearance::token("tooltip.maximumWidth").toReal(); }
    qreal richTooltipContainerShape() const { return Appearance::token("tooltip.richRadius").toReal(); }
    qreal spacingBetweenTooltipAndAnchor() const { return Appearance::token("tooltip.gap").toReal(); }
    Q_INVOKABLE RichTooltipColors * richTooltipColors(const QVariantMap &overrides = {}) const;
};

} // namespace md3e
