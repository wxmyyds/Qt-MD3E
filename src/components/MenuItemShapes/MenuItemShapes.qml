import QtQuick

QtObject {
    required property var shape
    required property var selectedShape

    function copy(overrides = {}) {
        return MenuDefaults.itemShapes({
            shape: overrides.shape ?? shape,
            selectedShape: overrides.selectedShape ?? selectedShape
        });
    }
}
