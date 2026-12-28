import QtQuick
import MD3E.Theme

QtObject {
    id: root
    property color containerColor: Appearance.appBar.containerColor
    property color scrolledContainerColor: Appearance.appBar.scrolledContainerColor
    property color navigationIconContentColor: Appearance.appBar.navigationIconColor
    property color titleContentColor: Appearance.appBar.titleColor
    property color actionIconContentColor: Appearance.appBar.actionIconColor
    property color subtitleContentColor: Appearance.appBar.subtitleColor

    function containerColorFor(colorTransitionFraction) {
        const t = Math.max(0, Math.min(1, colorTransitionFraction));
        return Qt.rgba(
            containerColor.r + (scrolledContainerColor.r - containerColor.r) * t,
            containerColor.g + (scrolledContainerColor.g - containerColor.g) * t,
            containerColor.b + (scrolledContainerColor.b - containerColor.b) * t,
            containerColor.a + (scrolledContainerColor.a - containerColor.a) * t
        );
    }

    function copy(overrides = {}) {
        return TopAppBarDefaults.topAppBarColors(Object.assign({
            containerColor: root.containerColor,
            scrolledContainerColor: root.scrolledContainerColor,
            navigationIconContentColor: root.navigationIconContentColor,
            titleContentColor: root.titleContentColor,
            actionIconContentColor: root.actionIconContentColor,
            subtitleContentColor: root.subtitleContentColor
        }, overrides));
    }
}
