#pragma once

#include "../ButtonColors/ButtonColors.h"
#include "../ButtonElevation/ButtonElevation.h"
#include "../ButtonShapes/ButtonShapes.h"
#include "../Style/Defaults.h"

namespace md3e {

class ButtonDefaults : public style::Defaults {
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    Q_PROPERTY(qreal minWidth READ minWidth NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal minHeight READ minHeight NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal extraSmallContainerHeight READ extraSmallContainerHeight NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal mediumContainerHeight READ mediumContainerHeight NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal largeContainerHeight READ largeContainerHeight NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal extraLargeContainerHeight READ extraLargeContainerHeight NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal iconSize READ iconSize NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal extraSmallIconSize READ extraSmallIconSize NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal smallIconSize READ smallIconSize NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal mediumIconSize READ mediumIconSize NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal largeIconSize READ largeIconSize NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal extraLargeIconSize READ extraLargeIconSize NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal extraSmallIconSpacing READ extraSmallIconSpacing NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal iconSpacing READ iconSpacing NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal mediumIconSpacing READ mediumIconSpacing NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal largeIconSpacing READ largeIconSpacing NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal extraLargeIconSpacing READ extraLargeIconSpacing NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal shape READ shape NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal elevatedShape READ elevatedShape NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal filledTonalShape READ filledTonalShape NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal outlinedShape READ outlinedShape NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal textShape READ textShape NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal squareShape READ squareShape NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal extraSmallPressedShape READ extraSmallPressedShape NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal pressedShape READ pressedShape NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal mediumPressedShape READ mediumPressedShape NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal largePressedShape READ largePressedShape NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal extraLargePressedShape READ extraLargePressedShape NOTIFY tokensChanged FINAL)
    Q_PROPERTY(QVariantMap contentPadding READ contentPadding NOTIFY tokensChanged FINAL)
    Q_PROPERTY(QVariantMap buttonWithIconContentPadding READ buttonWithIconContentPadding NOTIFY tokensChanged FINAL)
    Q_PROPERTY(QVariantMap textButtonContentPadding READ textButtonContentPadding NOTIFY tokensChanged FINAL)
    Q_PROPERTY(QVariantMap textButtonWithIconContentPadding READ textButtonWithIconContentPadding NOTIFY tokensChanged FINAL)
    Q_PROPERTY(QVariantMap extraSmallContentPadding READ extraSmallContentPadding NOTIFY tokensChanged FINAL)
    Q_PROPERTY(QVariantMap smallContentPadding READ smallContentPadding NOTIFY tokensChanged FINAL)
    Q_PROPERTY(QVariantMap mediumContentPadding READ mediumContentPadding NOTIFY tokensChanged FINAL)
    Q_PROPERTY(QVariantMap largeContentPadding READ largeContentPadding NOTIFY tokensChanged FINAL)
    Q_PROPERTY(QVariantMap extraLargeContentPadding READ extraLargeContentPadding NOTIFY tokensChanged FINAL)

  public:
    using style::Defaults::Defaults;
    static ButtonDefaults *instance()
    {
        static ButtonDefaults defaults;
        return &defaults;
    }
    qreal minWidth() const { return Appearance::token("button.minWidth").toReal(); }
    qreal minHeight() const { return Appearance::token("button.minHeight").toReal(); }
    qreal extraSmallContainerHeight() const { return Appearance::token("button.sizes.extraSmall.height").toReal(); }
    qreal mediumContainerHeight() const { return Appearance::token("button.sizes.medium.height").toReal(); }
    qreal largeContainerHeight() const { return Appearance::token("button.sizes.large.height").toReal(); }
    qreal extraLargeContainerHeight() const { return Appearance::token("button.sizes.extraLarge.height").toReal(); }
    qreal iconSize() const { return Appearance::token("button.classicIconSize").toReal(); }
    qreal extraSmallIconSize() const { return Appearance::token("button.sizes.extraSmall.icon").toReal(); }
    qreal smallIconSize() const { return Appearance::token("button.sizes.small.icon").toReal(); }
    qreal mediumIconSize() const { return Appearance::token("button.sizes.medium.icon").toReal(); }
    qreal largeIconSize() const { return Appearance::token("button.sizes.large.icon").toReal(); }
    qreal extraLargeIconSize() const { return Appearance::token("button.sizes.extraLarge.icon").toReal(); }
    qreal extraSmallIconSpacing() const { return Appearance::token("button.sizes.extraSmall.gap").toReal(); }
    qreal iconSpacing() const { return Appearance::token("button.sizes.small.gap").toReal(); }
    qreal mediumIconSpacing() const { return Appearance::token("button.sizes.medium.gap").toReal(); }
    qreal largeIconSpacing() const { return Appearance::token("button.sizes.large.gap").toReal(); }
    qreal extraLargeIconSpacing() const { return Appearance::token("button.sizes.extraLarge.gap").toReal(); }
    qreal shape() const { return Appearance::token("shapes.full").toReal(); }
    qreal elevatedShape() const { return Appearance::token("shapes.full").toReal(); }
    qreal filledTonalShape() const { return Appearance::token("shapes.full").toReal(); }
    qreal outlinedShape() const { return Appearance::token("shapes.full").toReal(); }
    qreal textShape() const { return Appearance::token("shapes.full").toReal(); }
    qreal squareShape() const { return Appearance::token("button.sizes.small.square").toReal(); }
    qreal extraSmallPressedShape() const { return Appearance::token("button.sizes.extraSmall.pressed").toReal(); }
    qreal pressedShape() const { return Appearance::token("button.sizes.small.pressed").toReal(); }
    qreal mediumPressedShape() const { return Appearance::token("button.sizes.medium.pressed").toReal(); }
    qreal largePressedShape() const { return Appearance::token("button.sizes.large.pressed").toReal(); }
    qreal extraLargePressedShape() const { return Appearance::token("button.sizes.extraLarge.pressed").toReal(); }
    QVariantMap contentPadding() const { return QVariantMap{{QStringLiteral("start"), Appearance::token("button.classicHorizontalPadding").toReal()}, {QStringLiteral("top"), Appearance::token("button.classicVerticalPadding").toReal()}, {QStringLiteral("end"), Appearance::token("button.classicHorizontalPadding").toReal()}, {QStringLiteral("bottom"), Appearance::token("button.classicVerticalPadding").toReal()}}; }
    QVariantMap buttonWithIconContentPadding() const { return QVariantMap{{QStringLiteral("start"), Appearance::token("button.classicWithIconStartPadding").toReal()}, {QStringLiteral("top"), Appearance::token("button.classicVerticalPadding").toReal()}, {QStringLiteral("end"), Appearance::token("button.classicHorizontalPadding").toReal()}, {QStringLiteral("bottom"), Appearance::token("button.classicVerticalPadding").toReal()}}; }
    QVariantMap textButtonContentPadding() const { return QVariantMap{{QStringLiteral("start"), Appearance::token("button.textButtonHorizontalPadding").toReal()}, {QStringLiteral("top"), Appearance::token("button.classicVerticalPadding").toReal()}, {QStringLiteral("end"), Appearance::token("button.textButtonHorizontalPadding").toReal()}, {QStringLiteral("bottom"), Appearance::token("button.classicVerticalPadding").toReal()}}; }
    QVariantMap textButtonWithIconContentPadding() const { return QVariantMap{{QStringLiteral("start"), Appearance::token("button.textButtonHorizontalPadding").toReal()}, {QStringLiteral("top"), Appearance::token("button.classicVerticalPadding").toReal()}, {QStringLiteral("end"), Appearance::token("button.textButtonWithIconEndPadding").toReal()}, {QStringLiteral("bottom"), Appearance::token("button.classicVerticalPadding").toReal()}}; }
    QVariantMap extraSmallContentPadding() const { return paddingForKey(QStringLiteral("extraSmall")); }
    QVariantMap smallContentPadding() const { return paddingForKey(QStringLiteral("small")); }
    QVariantMap mediumContentPadding() const { return paddingForKey(QStringLiteral("medium")); }
    QVariantMap largeContentPadding() const { return paddingForKey(QStringLiteral("large")); }
    QVariantMap extraLargeContentPadding() const { return paddingForKey(QStringLiteral("extraLarge")); }
    Q_INVOKABLE QString _keyForHeight(qreal height) const;
    QString shapeKey(qreal height) const;
    QVariantMap paddingForKey(const QString &key) const;
    Q_INVOKABLE QVariantMap contentPaddingFor(qreal height, bool = false, bool = false) const;
    Q_INVOKABLE qreal iconSizeFor(qreal height) const;
    Q_INVOKABLE qreal iconSpacingFor(qreal height) const;
    Q_INVOKABLE qreal outlineWidthFor(qreal height) const;
    Q_INVOKABLE QObject * textStyleFor(qreal height) const;
    Q_INVOKABLE ButtonShapes * shapes(const QVariantMap &overrides = {}) const;
    Q_INVOKABLE ButtonShapes * shapesFor(qreal height) const;
    Q_INVOKABLE ButtonShapes * squareShapesFor(qreal height) const;
    Q_INVOKABLE ButtonColors * buttonColors(const QVariantMap &overrides = {}) const;
    Q_INVOKABLE ButtonElevation * buttonElevation(const QVariantMap &overrides = {}) const;
    Q_INVOKABLE ButtonColors * elevatedButtonColors(const QVariantMap &overrides = {}) const;
    Q_INVOKABLE ButtonElevation * elevatedButtonElevation(const QVariantMap &overrides = {}) const;
    Q_INVOKABLE ButtonColors * filledTonalButtonColors(const QVariantMap &overrides = {}) const;
    Q_INVOKABLE ButtonElevation * filledTonalButtonElevation(const QVariantMap &overrides = {}) const;
    Q_INVOKABLE ButtonColors * outlinedButtonColors(const QVariantMap &overrides = {}) const;
    Q_INVOKABLE ButtonColors * textButtonColors(const QVariantMap &overrides = {}) const;
    Q_INVOKABLE QVariantMap outlinedButtonBorder(bool enabled = true, qreal height = -1) const;
};

} // namespace md3e
