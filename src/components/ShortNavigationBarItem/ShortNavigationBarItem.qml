import QtQuick

NavigationItemBase {
    readonly property bool _isShortNavItem: true
    iconPosition: NavigationItemIconPosition.Top
    colors: ShortNavigationBarItemDefaults.colors()
}
