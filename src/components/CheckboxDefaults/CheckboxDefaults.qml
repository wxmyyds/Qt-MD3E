pragma Singleton
import QtQuick

QtObject {
    readonly property real strokeWidth: 2
    readonly property Component _colorsFactory: Component { CheckboxColors {} }

    function colors(overrides = {}) {
        return _colorsFactory.createObject(null, overrides);
    }
}
