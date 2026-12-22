import QtQuick
import MD3E.Theme

AppBarFrame {
    id: bar
    required property SearchBarState state
    required property Component inputField
    property real shape: Appearance.search.barHeight / 2
    property real tonalElevation: 0
    property real shadowElevation: 0
    property rect contentPadding
    readonly property QtObject colors: QtObject {
        readonly property SearchBarDefaults.Colors searchBarColors: SearchBarDefaults.Colors {
            containerColor: bar._spec.searchContainerColor
        }
        property color scrolledSearchBarContainerColor: bar._spec.scrolledSearchContainerColor
        property color appBarContainerColor: bar._spec.containerColor
        property color scrolledAppBarContainerColor: bar._spec.scrolledContainerColor
        property color appBarNavigationIconColor: bar._spec.navigationIconColor
        property color appBarActionIconColor: bar._spec.actionIconColor
    }
    _fullHeight: _spec.smallHeight
    _padding: contentPadding
    _background: _scrolled ? colors.scrolledAppBarContainerColor : colors.appBarContainerColor
    _navigationColor: colors.appBarNavigationIconColor
    _actionColor: colors.appBarActionIconColor
    readonly property bool _transparent: colors.appBarContainerColor.a === 0
    _tonalElevation: _transparent ? 0 : tonalElevation
    _shadowElevation: _transparent ? 0 : shadowElevation
    _middle: Item {
        readonly property real available: Math.max(0, width - 2 * bar._spec.searchGap)
        SearchBar {
            objectName: "appBarSearch"
            anchors.centerIn: parent
            width: Math.min(parent.available, Appearance.search.maxWidth,
                Math.max(bar._spec.searchBreakpoint, parent.available * bar._spec.searchWidthFraction))
            state: bar.state
            inputField: bar.inputField
            shape: bar.shape
            colors.containerColor: bar._scrolled ? bar.colors.scrolledSearchBarContainerColor : bar.colors.searchBarColors.containerColor
            tonalElevation: bar._transparent ? bar.tonalElevation : 0
            shadowElevation: bar._transparent ? bar.shadowElevation : 0
        }
    }
}
