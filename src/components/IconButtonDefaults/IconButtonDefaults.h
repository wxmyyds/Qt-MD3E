#pragma once

#include "../IconButtonColors/IconButtonColors.h"
#include "../IconButtonShapes/IconButtonShapes.h"
#include "../IconToggleButtonColors/IconToggleButtonColors.h"
#include "../IconToggleButtonShapes/IconToggleButtonShapes.h"
#include "../Style/Defaults.h"

namespace md3e {

class IconButtonDefaults : public style::Defaults {
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    Q_PROPERTY(qreal extraSmallIconSize READ extraSmallIconSize NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal smallIconSize READ smallIconSize NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal mediumIconSize READ mediumIconSize NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal largeIconSize READ largeIconSize NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal extraLargeIconSize READ extraLargeIconSize NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal standardShape READ standardShape NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal filledShape READ filledShape NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal filledTonalShape READ filledTonalShape NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal outlinedShape READ outlinedShape NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal extraSmallRoundShape READ extraSmallRoundShape NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal smallRoundShape READ smallRoundShape NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal mediumRoundShape READ mediumRoundShape NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal largeRoundShape READ largeRoundShape NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal extraLargeRoundShape READ extraLargeRoundShape NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal extraSmallSquareShape READ extraSmallSquareShape NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal smallSquareShape READ smallSquareShape NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal mediumSquareShape READ mediumSquareShape NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal largeSquareShape READ largeSquareShape NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal extraLargeSquareShape READ extraLargeSquareShape NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal extraSmallPressedShape READ extraSmallPressedShape NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal smallPressedShape READ smallPressedShape NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal mediumPressedShape READ mediumPressedShape NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal largePressedShape READ largePressedShape NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal extraLargePressedShape READ extraLargePressedShape NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal extraSmallSelectedRoundShape READ extraSmallSelectedRoundShape NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal smallSelectedRoundShape READ smallSelectedRoundShape NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal mediumSelectedRoundShape READ mediumSelectedRoundShape NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal largeSelectedRoundShape READ largeSelectedRoundShape NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal extraLargeSelectedRoundShape READ extraLargeSelectedRoundShape NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal extraSmallSelectedSquareShape READ extraSmallSelectedSquareShape NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal smallSelectedSquareShape READ smallSelectedSquareShape NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal mediumSelectedSquareShape READ mediumSelectedSquareShape NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal largeSelectedSquareShape READ largeSelectedSquareShape NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal extraLargeSelectedSquareShape READ extraLargeSelectedSquareShape NOTIFY tokensChanged FINAL)

  public:
    using style::Defaults::Defaults;
    static IconButtonDefaults *instance()
    {
        static IconButtonDefaults defaults;
        return &defaults;
    }
    enum IconButtonWidthOption { Narrow, Uniform, Wide };
    Q_ENUM(IconButtonWidthOption)
    qreal extraSmallIconSize() const { return Appearance::token("iconButton.sizes.extraSmall.icon").toReal(); }
    qreal smallIconSize() const { return Appearance::token("iconButton.sizes.small.icon").toReal(); }
    qreal mediumIconSize() const { return Appearance::token("iconButton.sizes.medium.icon").toReal(); }
    qreal largeIconSize() const { return Appearance::token("iconButton.sizes.large.icon").toReal(); }
    qreal extraLargeIconSize() const { return Appearance::token("iconButton.sizes.extraLarge.icon").toReal(); }
    qreal standardShape() const { return Appearance::token("shapes.full").toReal(); }
    qreal filledShape() const { return Appearance::token("shapes.full").toReal(); }
    qreal filledTonalShape() const { return Appearance::token("shapes.full").toReal(); }
    qreal outlinedShape() const { return Appearance::token("shapes.full").toReal(); }
    qreal extraSmallRoundShape() const { return Appearance::token("shapes.full").toReal(); }
    qreal smallRoundShape() const { return Appearance::token("shapes.full").toReal(); }
    qreal mediumRoundShape() const { return Appearance::token("shapes.full").toReal(); }
    qreal largeRoundShape() const { return Appearance::token("shapes.full").toReal(); }
    qreal extraLargeRoundShape() const { return Appearance::token("shapes.full").toReal(); }
    qreal extraSmallSquareShape() const { return Appearance::token("iconButton.sizes.extraSmall.square").toReal(); }
    qreal smallSquareShape() const { return Appearance::token("iconButton.sizes.small.square").toReal(); }
    qreal mediumSquareShape() const { return Appearance::token("iconButton.sizes.medium.square").toReal(); }
    qreal largeSquareShape() const { return Appearance::token("iconButton.sizes.large.square").toReal(); }
    qreal extraLargeSquareShape() const { return Appearance::token("iconButton.sizes.extraLarge.square").toReal(); }
    qreal extraSmallPressedShape() const { return Appearance::token("iconButton.sizes.extraSmall.pressed").toReal(); }
    qreal smallPressedShape() const { return Appearance::token("iconButton.sizes.small.pressed").toReal(); }
    qreal mediumPressedShape() const { return Appearance::token("iconButton.sizes.medium.pressed").toReal(); }
    qreal largePressedShape() const { return Appearance::token("iconButton.sizes.large.pressed").toReal(); }
    qreal extraLargePressedShape() const { return Appearance::token("iconButton.sizes.extraLarge.pressed").toReal(); }
    qreal extraSmallSelectedRoundShape() const { return Appearance::token("iconButton.sizes.extraSmall.square").toReal(); }
    qreal smallSelectedRoundShape() const { return Appearance::token("iconButton.sizes.small.square").toReal(); }
    qreal mediumSelectedRoundShape() const { return Appearance::token("iconButton.sizes.medium.square").toReal(); }
    qreal largeSelectedRoundShape() const { return Appearance::token("iconButton.sizes.large.square").toReal(); }
    qreal extraLargeSelectedRoundShape() const { return Appearance::token("iconButton.sizes.extraLarge.square").toReal(); }
    qreal extraSmallSelectedSquareShape() const { return Appearance::token("shapes.full").toReal(); }
    qreal smallSelectedSquareShape() const { return Appearance::token("shapes.full").toReal(); }
    qreal mediumSelectedSquareShape() const { return Appearance::token("shapes.full").toReal(); }
    qreal largeSelectedSquareShape() const { return Appearance::token("shapes.full").toReal(); }
    qreal extraLargeSelectedSquareShape() const { return Appearance::token("shapes.full").toReal(); }
    QString sizeKey(qreal height) const;
    QSizeF containerSize(const QString &key, int option) const;
    Q_INVOKABLE QSizeF extraSmallContainerSize(int option = Uniform) const;
    Q_INVOKABLE QSizeF smallContainerSize(int option = Uniform) const;
    Q_INVOKABLE QSizeF mediumContainerSize(int option = Uniform) const;
    Q_INVOKABLE QSizeF largeContainerSize(int option = Uniform) const;
    Q_INVOKABLE QSizeF extraLargeContainerSize(int option = Uniform) const;
    Q_INVOKABLE qreal iconSizeFor(qreal height) const;
    Q_INVOKABLE qreal outlineWidthFor(qreal height) const;
    Q_INVOKABLE IconButtonShapes * shapes(const QVariantMap &overrides = {}) const;
    Q_INVOKABLE IconButtonShapes * shapesFor(qreal height, bool square = false) const;
    Q_INVOKABLE IconButtonColors * iconButtonColors(const QVariantMap &overrides = {}) const;
    Q_INVOKABLE IconButtonColors * iconButtonVibrantColors(const QVariantMap &overrides = {}) const;
    Q_INVOKABLE IconButtonColors * filledIconButtonColors(const QVariantMap &overrides = {}) const;
    Q_INVOKABLE IconButtonColors * filledTonalIconButtonColors(const QVariantMap &overrides = {}) const;
    Q_INVOKABLE IconButtonColors * outlinedIconButtonColors(const QVariantMap &overrides = {}) const;
    Q_INVOKABLE IconToggleButtonShapes * toggleableShapes(const QVariantMap &overrides = {}) const;
    Q_INVOKABLE IconToggleButtonShapes * toggleableShapesFor(qreal height, bool square = false) const;
    Q_INVOKABLE IconToggleButtonColors * iconToggleButtonColors(const QVariantMap &overrides = {}) const;
    Q_INVOKABLE IconToggleButtonColors * iconToggleButtonVibrantColors(const QVariantMap &overrides = {}) const;
    Q_INVOKABLE IconToggleButtonColors * filledIconToggleButtonColors(const QVariantMap &overrides = {}) const;
    Q_INVOKABLE IconToggleButtonColors * filledTonalIconToggleButtonColors(const QVariantMap &overrides = {}) const;
    Q_INVOKABLE IconToggleButtonColors * outlinedIconToggleButtonColors(const QVariantMap &overrides = {}) const;
    Q_INVOKABLE IconToggleButtonColors * outlinedIconToggleButtonVibrantColors(const QVariantMap &overrides = {}) const;
    Q_INVOKABLE QVariantMap outlinedIconButtonBorder(bool enabled = true, qreal height = 40) const;
    Q_INVOKABLE QVariant outlinedIconToggleButtonBorder(bool enabled = true, bool checked = false, qreal height = 40) const;
    Q_INVOKABLE QVariant outlinedIconToggleButtonVibrantBorder(bool enabled = true, bool checked = false, qreal height = 40) const;
};

} // namespace md3e
