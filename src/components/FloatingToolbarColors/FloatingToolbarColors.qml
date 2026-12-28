import QtQuick
import MD3E.Theme

QtObject {
    property bool _vibrant: false
    property color toolbarContainerColor: _vibrant ? Appearance.toolbar.vibrantContainerColor : Appearance.toolbar.standardContainerColor
    property color toolbarContentColor: _vibrant ? Appearance.toolbar.vibrantContentColor : Appearance.toolbar.standardContentColor
    property color fabContainerColor: _vibrant ? Appearance.toolbar.vibrantFabContainerColor : Appearance.toolbar.standardFabContainerColor
    property color fabContentColor: _vibrant ? Appearance.toolbar.vibrantFabContentColor : Appearance.toolbar.standardFabContentColor
    function copy(overrides = {}) {
        return FloatingToolbarDefaults.standardFloatingToolbarColors(Object.assign({
            toolbarContainerColor, toolbarContentColor, fabContainerColor, fabContentColor, _vibrant
        }, overrides));
    }
}
