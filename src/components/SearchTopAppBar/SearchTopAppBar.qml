import QtQuick
import QtQuick.Layouts
import MD3E.Theme

AppBarFrame {
    id: bar
    required property SearchBarState state
    required property Component inputField
    property int searchBarHorizontalAlignment: Qt.AlignHCenter
    property var searchBarWidth: SearchBarWidth.Bounded
    property real shape: SearchBarDefaults.inputFieldShape
    property real tonalElevation: 0
    property real shadowElevation: 0
    property rect contentPadding: TopAppBarDefaults.contentPadding
    property SearchTopAppBarColors colors: SearchBarDefaults.searchTopAppBarColors()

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
        readonly property real targetW: {
            if (bar.searchBarWidth === SearchBarWidth.Bounded)
                return Math.min(available, Appearance.search.maxWidth);
            return Math.min(available, Math.round(bar.searchBarWidth.maxWidth),
                Math.max(bar._spec.searchBreakpoint, Math.round(available * bar._spec.searchWidthFraction)));
        }
        SearchBar {
            objectName: "appBarSearch"
            anchors.verticalCenter: parent.verticalCenter
            width: parent.targetW
            Layout.maximumWidth: bar.searchBarWidth === SearchBarWidth.Bounded
                ? Appearance.search.maxWidth : bar.searchBarWidth.maxWidth
            x: {
                const alignment = bar.searchBarHorizontalAlignment;
                if (alignment === Qt.AlignHCenter) return (parent.width - width) / 2;
                const start = (alignment === Qt.AlignLeft) !== bar._rtl;
                return start ? bar._spec.searchGap : parent.width - width - bar._spec.searchGap;
            }
            state: bar.state
            inputField: bar.inputField
            shape: bar.shape
            colors: SearchBarDefaults.colors({
                containerColor: bar._scrolled
                    ? bar.colors.scrolledSearchBarContainerColor
                    : bar.colors.searchBarColors.containerColor
            })
            tonalElevation: bar._transparent ? bar.tonalElevation : 0
            shadowElevation: bar._transparent ? bar.shadowElevation : 0
        }
    }
}
