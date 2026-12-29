import QtQuick

QtObject {
    required property var shape
    required property var inactiveShape

    function copy(overrides = {}) {
        return MenuDefaults.groupShapes({
            shape: overrides.shape ?? shape,
            inactiveShape: overrides.inactiveShape ?? inactiveShape
        });
    }
}
