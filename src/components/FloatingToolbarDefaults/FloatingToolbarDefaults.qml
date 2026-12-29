pragma Singleton
import QtQuick
import MD3E.Theme

QtObject {
    readonly property real containerSize: Appearance.toolbar.containerSize
    readonly property real containerShape: Appearance.toolbar.floatingShape
    readonly property real containerExpandedElevation: Appearance.toolbar.floatingElevation
    readonly property real containerCollapsedElevation: Appearance.toolbar.floatingElevation
    readonly property real containerExpandedElevationWithFab: Appearance.toolbar.floatingWithFabElevation
    readonly property real containerCollapsedElevationWithFab: 0
    readonly property real screenOffset: Appearance.toolbar.horizontalMargin
    readonly property real scrollDistanceThreshold: Appearance.toolbar.scrollThreshold
    readonly property var contentPadding: ({start: Appearance.toolbar.floatingPadding, top: Appearance.toolbar.floatingPadding, end: Appearance.toolbar.floatingPadding, bottom: Appearance.toolbar.floatingPadding})
    readonly property Component _factory: Component { FloatingToolbarColors {} }
    function standardFloatingToolbarColors(overrides = {}) { return _factory.createObject(null, overrides); }
    function vibrantFloatingToolbarColors(overrides = {}) { return _factory.createObject(null, Object.assign({_vibrant: true}, overrides)); }
    function animationSpec() { return Appearance.animation.expressiveFastSpatial; }
    component ExitAlwaysScrollBehavior: FloatingToolbarScrollBehavior {}
    component VerticalNestedScroll: ToolbarExpansion {}
    component StandardFloatingActionButton: ToolbarFab { _vibrant: false }
    component VibrantFloatingActionButton: ToolbarFab { _vibrant: true }
}
