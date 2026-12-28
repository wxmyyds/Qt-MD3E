pragma Singleton
import QtQuick
import MD3E.Theme

QtObject {
    id: root

    readonly property real topAppBarExpandedHeight: Appearance.appBar.smallHeight
    readonly property real mediumAppBarCollapsedHeight: Appearance.appBar.smallHeight
    readonly property real mediumFlexibleAppBarWithoutSubtitleExpandedHeight: Appearance.appBar.mediumHeight
    readonly property real mediumFlexibleAppBarWithSubtitleExpandedHeight: Appearance.appBar.mediumWithSubtitleHeight
    readonly property real largeAppBarCollapsedHeight: Appearance.appBar.smallHeight
    readonly property real largeFlexibleAppBarWithoutSubtitleExpandedHeight: Appearance.appBar.largeHeight
    readonly property real largeFlexibleAppBarWithSubtitleExpandedHeight: Appearance.appBar.largeWithSubtitleHeight
    readonly property rect windowInsets: Qt.rect(0, 0, 0, 0)
    readonly property rect contentPadding: Qt.rect(0, 0, 0, 0)

    readonly property Component _colorsFactory: Component { TopAppBarColors {} }

    function topAppBarColors(overrides = {}) {
        return _colorsFactory.createObject(null, overrides);
    }
    function centerAlignedTopAppBarColors(overrides = {}) {
        return _colorsFactory.createObject(null, overrides);
    }
    function mediumTopAppBarColors(overrides = {}) {
        return _colorsFactory.createObject(null, overrides);
    }
    function largeTopAppBarColors(overrides = {}) {
        return _colorsFactory.createObject(null, overrides);
    }

    component PinnedScrollBehavior: TopAppBarScrollBehavior {
        _mode: AppBarScrollBehavior.Pinned
        snapAnimationSpec: null
    }
    component EnterAlwaysScrollBehavior: TopAppBarScrollBehavior {}
    component ExitUntilCollapsedScrollBehavior: TopAppBarScrollBehavior {
        _mode: AppBarScrollBehavior.ExitUntilCollapsed
    }
}
