pragma Singleton
import QtQuick

QtObject {
    readonly property Component _colorsFactory: Component { RadioButtonColors {} }
    function colors(overrides = {}) {
        return _colorsFactory.createObject(null, overrides);
    }
}
