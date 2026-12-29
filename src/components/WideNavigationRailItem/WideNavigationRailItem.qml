import QtQuick

NavigationItemBase {
    id: root
    required property bool railExpanded
    readonly property bool _isWideRailItem: true

    _isWideRail: true
    _railExpanded: railExpanded
    iconPosition: WideNavigationRailItemDefaults.iconPositionFor(railExpanded)
    colors: WideNavigationRailItemDefaults.colors()
    property var indicatorPadding: WideNavigationRailItemDefaults.indicatorPadding(railExpanded)
    _indicatorPadding: indicatorPadding
}
