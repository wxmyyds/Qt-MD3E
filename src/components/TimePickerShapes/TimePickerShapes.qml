import QtQuick
import MD3E.Theme

QtObject {
    id: root
    property real timeFieldShape: Appearance.shapes.large
    property real periodSelectorShape: Appearance.shapes.full

    function copy(overrides = {}) {
        return TimePickerDefaults.shapes(Object.assign({
            timeFieldShape: root.timeFieldShape,
            periodSelectorShape: root.periodSelectorShape
        }, overrides));
    }
}
