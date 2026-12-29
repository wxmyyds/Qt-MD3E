pragma Singleton
import QtQuick

QtObject {
    readonly property Component _colorsFactory: Component { NavigationItemColors {} }
    function colors(overrides = {}) {
        return _colorsFactory.createObject(null, overrides);
    }
}
