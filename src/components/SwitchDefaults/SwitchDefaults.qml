pragma Singleton
import QtQuick
import MD3E.Theme

QtObject {
    readonly property real iconSize: Appearance.switchControl.iconSize
    readonly property Component _factory: Component { SwitchColors {} }

    function colors(overrides = {}) {
        return _factory.createObject(null, overrides);
    }
}
