#pragma once

#include "../Style/Defaults.h"
#include "../MenuGroupShapes/MenuGroupShapes.h"
#include "../MenuItemShapes/MenuItemShapes.h"
#include "../MenuItemColors/MenuItemColors.h"
#include "../SelectableMenuItemColors/SelectableMenuItemColors.h"
#include "../DropdownMenuPopupPositionProvider/DropdownMenuPopupPositionProvider.h"

namespace md3e {

class MenuProperties : public QObject {
    Q_OBJECT
    QML_ANONYMOUS
    Q_PROPERTY(bool focusable READ enabled CONSTANT FINAL)
    Q_PROPERTY(bool dismissOnBackPress READ enabled CONSTANT FINAL)
    Q_PROPERTY(bool dismissOnClickOutside READ enabled CONSTANT FINAL)
  public:
    using QObject::QObject;
    bool enabled() const { return true; }
};

class MenuDefaults : public style::Defaults {
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    Q_PROPERTY(QObject *defaultMenuProperties READ defaultMenuProperties CONSTANT FINAL)
    Q_PROPERTY(qreal tonalElevation READ tonalElevation NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal shadowElevation READ shadowElevation NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal leadingIconSize READ leadingIconSize NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal trailingIconSize READ trailingIconSize NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal shape READ shape NOTIFY tokensChanged FINAL)
    Q_PROPERTY(QColor containerColor READ containerColor NOTIFY tokensChanged FINAL)
    Q_PROPERTY(QColor groupStandardContainerColor READ groupStandardContainerColor NOTIFY tokensChanged FINAL)
    Q_PROPERTY(QColor groupVibrantContainerColor READ groupVibrantContainerColor NOTIFY tokensChanged FINAL)
    Q_PROPERTY(QVariantMap leadingGroupShape READ leadingGroupShape NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal middleGroupShape READ middleGroupShape NOTIFY tokensChanged FINAL)
    Q_PROPERTY(QVariantMap trailingGroupShape READ trailingGroupShape NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal standaloneGroupShape READ standaloneGroupShape NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal inactiveGroupShape READ inactiveGroupShape NOTIFY tokensChanged FINAL)
    Q_PROPERTY(QVariantMap leadingItemShape READ leadingItemShape NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal middleItemShape READ middleItemShape NOTIFY tokensChanged FINAL)
    Q_PROPERTY(QVariantMap trailingItemShape READ trailingItemShape NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal standaloneItemShape READ standaloneItemShape NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal selectedItemShape READ selectedItemShape NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal groupSpacing READ groupSpacing NOTIFY tokensChanged FINAL)
    Q_PROPERTY(QVariantMap horizontalDividerPadding READ horizontalDividerPadding NOTIFY tokensChanged FINAL)
    Q_PROPERTY(QVariantMap dropdownMenuGroupLabelHorizontalPadding READ dropdownMenuGroupLabelHorizontalPadding NOTIFY tokensChanged FINAL)
    Q_PROPERTY(QVariantMap dropdownMenuItemTrailingLabelHorizontalPadding READ dropdownMenuItemTrailingLabelHorizontalPadding NOTIFY tokensChanged FINAL)
    Q_PROPERTY(QVariantMap dropdownMenuItemHorizontalArrangement READ dropdownMenuItemHorizontalArrangement NOTIFY tokensChanged FINAL)
    Q_PROPERTY(QVariantMap dropdownMenuItemContentPadding READ dropdownMenuItemContentPadding NOTIFY tokensChanged FINAL)
    Q_PROPERTY(QVariantMap dropdownMenuSelectableItemContentPadding READ dropdownMenuSelectableItemContentPadding NOTIFY tokensChanged FINAL)
    Q_PROPERTY(QVariantMap dropdownMenuGroupContentPadding READ dropdownMenuGroupContentPadding NOTIFY tokensChanged FINAL)

  public:
    using style::Defaults::Defaults;
    static MenuDefaults *instance()
    {
        static MenuDefaults defaults;
        return &defaults;
    }
    QObject *defaultMenuProperties() { return &m_properties; }
    qreal tonalElevation() const { return Appearance::token("elevation.level0").toReal(); }
    qreal shadowElevation() const { return Appearance::token("elevation.level2").toReal(); }
    qreal leadingIconSize() const { return Appearance::token("menu.iconSize").toReal(); }
    qreal trailingIconSize() const { return Appearance::token("menu.iconSize").toReal(); }
    qreal shape() const { return Appearance::token("shapes.extraSmall").toReal(); }
    QColor containerColor() const { return ThemeController::instance()->colors()->surfaceContainer(); }
    QColor groupStandardContainerColor() const { return ThemeController::instance()->colors()->surfaceContainerLow(); }
    QColor groupVibrantContainerColor() const { return ThemeController::instance()->colors()->tertiaryContainer(); }
    QVariantMap leadingGroupShape() const { return corners(standaloneGroupShape(), middleGroupShape()); }
    qreal middleGroupShape() const { return Appearance::token("menu.inactiveRadius").toReal(); }
    QVariantMap trailingGroupShape() const { return corners(middleGroupShape(), standaloneGroupShape()); }
    qreal standaloneGroupShape() const { return Appearance::token("menu.groupRadius").toReal(); }
    qreal inactiveGroupShape() const { return Appearance::token("menu.inactiveRadius").toReal(); }
    QVariantMap leadingItemShape() const { return corners(Appearance::token("menu.itemRadius").toReal(), middleItemShape()); }
    qreal middleItemShape() const { return Appearance::token("menu.innerRadius").toReal(); }
    QVariantMap trailingItemShape() const { return corners(middleItemShape(), Appearance::token("menu.itemRadius").toReal()); }
    qreal standaloneItemShape() const { return middleItemShape(); }
    qreal selectedItemShape() const { return Appearance::token("menu.selectedRadius").toReal(); }
    qreal groupSpacing() const { return Appearance::token("menu.groupSpacing").toReal(); }
    QVariantMap horizontalDividerPadding() const { return insets(Appearance::token("menu.horizontalPadding").toReal(), Appearance::token("menu.groupPadding").toReal()); }
    QVariantMap dropdownMenuGroupLabelHorizontalPadding() const { return padding(Appearance::token("menu.horizontalPadding").toReal(), 0, Appearance::token("menu.groupLabelEndPadding").toReal(), 0); }
    QVariantMap dropdownMenuItemTrailingLabelHorizontalPadding() const { return insets(0, 0); }
    QVariantMap dropdownMenuItemHorizontalArrangement() const { return arrangement(); }
    QVariantMap dropdownMenuItemContentPadding() const { return insets(Appearance::token("menu.horizontalPadding").toReal(), 0); }
    QVariantMap dropdownMenuSelectableItemContentPadding() const { return insets(Appearance::token("menu.horizontalPadding").toReal(), Appearance::token("menu.itemVerticalPadding").toReal()); }
    QVariantMap dropdownMenuGroupContentPadding() const { return insets(0, Appearance::token("menu.groupPadding").toReal()); }

    Q_INVOKABLE DropdownMenuPopupPositionProvider *rememberDropdownMenuPopupPositionProvider(
        const QVariant &position, QPointF offset = {}) const;
    Q_INVOKABLE MenuGroupShapes *groupShapes(const QVariantMap &overrides = {}) const;
    Q_INVOKABLE MenuGroupShapes *groupShape(int index, int count) const;
    Q_INVOKABLE MenuItemShapes *itemShapes(const QVariantMap &overrides = {}) const;
    Q_INVOKABLE MenuItemShapes *itemShape(int index, int count) const;
    Q_INVOKABLE MenuItemColors *itemColors(const QVariantMap &overrides = {}) const;
    Q_INVOKABLE MenuItemColors *itemVibrantColors(const QVariantMap &overrides = {}) const;
    Q_INVOKABLE SelectableMenuItemColors *selectableItemColors(const QVariantMap &overrides = {}) const;
    Q_INVOKABLE SelectableMenuItemColors *selectableItemVibrantColors(const QVariantMap &overrides = {}) const;

  private:
    static QVariantMap corners(qreal top, qreal bottom);
    static QVariantMap insets(qreal x, qreal y) { return padding(x, y, x, y); }
    static QVariantMap arrangement();
    MenuProperties m_properties{this};
};

} // namespace md3e
