pragma Singleton
import QtQuick
import MD3E.Theme

QtObject {
    id: root

    readonly property real shape: Appearance.fab.sizes.fab.radius
    readonly property real smallShape: Appearance.fab.sizes.small.radius
    readonly property real mediumShape: Appearance.fab.sizes.medium.radius
    readonly property real largeShape: Appearance.fab.sizes.large.radius
    readonly property real extendedFabShape: Appearance.fab.extendedSizes.baseline.radius
    readonly property real smallExtendedFabShape: Appearance.fab.extendedSizes.small.radius
    readonly property real mediumExtendedFabShape: Appearance.fab.extendedSizes.medium.radius
    readonly property real largeExtendedFabShape: Appearance.fab.extendedSizes.large.radius

    readonly property real mediumIconSize: Appearance.fab.sizes.medium.icon
    readonly property real largeIconSize: Appearance.fab.sizes.large.icon

    readonly property color containerColor: Theme.colors.primaryContainer

    readonly property Component _elevationFactory: Component { FloatingActionButtonElevation {} }

    function contentColorFor(background) {
        return Appearance.toolbar.contentColorFor(background);
    }

    function elevation(overrides = {}) {
        return _elevationFactory.createObject(null, Object.assign({
            defaultElevation: Appearance.fab.restingElevation,
            pressedElevation: Appearance.fab.pressedElevation,
            focusedElevation: Appearance.fab.focusedElevation,
            hoveredElevation: Appearance.fab.hoveredElevation
        }, overrides));
    }

    function loweredElevation(overrides = {}) {
        return _elevationFactory.createObject(null, Object.assign({
            defaultElevation: Appearance.fab.loweredElevation,
            pressedElevation: Appearance.fab.loweredElevation,
            focusedElevation: Appearance.fab.loweredElevation,
            hoveredElevation: Appearance.fab.loweredHoveredElevation
        }, overrides));
    }

    function bottomAppBarFabElevation(overrides = {}) {
        return _elevationFactory.createObject(null, Object.assign({
            defaultElevation: 0,
            pressedElevation: 0,
            focusedElevation: 0,
            hoveredElevation: 0
        }, overrides));
    }
}
