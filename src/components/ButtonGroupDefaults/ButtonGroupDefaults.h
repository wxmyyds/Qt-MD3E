#pragma once

#include "../Style/Defaults.h"
#include "../ToggleButtonShapes/ToggleButtonShapes.h"

namespace md3e {

class ButtonGroupDefaults : public style::Defaults {
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    Q_PROPERTY(qreal expandedRatio READ expandedRatio NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal betweenSpace READ betweenSpace NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal connectedSpaceBetween READ connectedSpaceBetween NOTIFY tokensChanged FINAL)
    Q_PROPERTY(QVariantMap horizontalArrangement READ horizontalArrangement NOTIFY tokensChanged FINAL)
    Q_PROPERTY(QVariantMap connectedSpaceBetweenArrangement READ connectedSpaceBetweenArrangement NOTIFY tokensChanged FINAL)
    Q_PROPERTY(QVariant connectedLeadingButtonPressShape READ connectedLeadingButtonPressShape NOTIFY tokensChanged FINAL)
    Q_PROPERTY(QVariant connectedMiddleButtonPressShape READ connectedMiddleButtonPressShape NOTIFY tokensChanged FINAL)
    Q_PROPERTY(QVariant connectedTrailingButtonPressShape READ connectedTrailingButtonPressShape NOTIFY tokensChanged FINAL)

  public:
    using style::Defaults::Defaults;
    static ButtonGroupDefaults *instance()
    {
        static ButtonGroupDefaults defaults;
        return &defaults;
    }
    qreal expandedRatio() const { return Appearance::token("buttonGroup.expandedRatio").toReal(); }
    qreal betweenSpace() const { return Appearance::token("buttonGroup.sizes.small.spacing").toReal(); }
    qreal connectedSpaceBetween() const { return Appearance::token("buttonGroup.connectedSpacing").toReal(); }
    QVariantMap horizontalArrangement() const { return {{QStringLiteral("spacing"), betweenSpace()}}; }
    QVariantMap connectedSpaceBetweenArrangement() const { return {{QStringLiteral("spacing"), connectedSpaceBetween()}}; }
    QVariant connectedLeadingButtonPressShape() const;
    QVariant connectedMiddleButtonPressShape() const;
    QVariant connectedTrailingButtonPressShape() const;
    Q_INVOKABLE ToggleButtonShapes *connectedLeadingButtonShapes(const QVariantMap &overrides = {}) const;
    Q_INVOKABLE ToggleButtonShapes *connectedMiddleButtonShapes(const QVariantMap &overrides = {}) const;
    Q_INVOKABLE ToggleButtonShapes *connectedTrailingButtonShapes(const QVariantMap &overrides = {}) const;
    Q_INVOKABLE qreal spacingFor(qreal buttonSize = -1) const;
};

} // namespace md3e
