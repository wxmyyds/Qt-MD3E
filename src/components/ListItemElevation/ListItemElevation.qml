import QtQuick
import MD3E.Theme

QtObject {
    id: root
    property real elevation: 0
    property real draggedElevation: Appearance.list.draggedElevation

    function copy(overrides = {}) {
        return ListItemDefaults.elevation(Object.assign({
            elevation: root.elevation,
            draggedElevation: root.draggedElevation
        }, overrides));
    }
}
