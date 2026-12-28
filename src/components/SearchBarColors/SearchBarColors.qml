import QtQuick
import MD3E.Theme

QtObject {
    id: root
    property color containerColor: Appearance.search.containerColor
    property color dividerColor: Appearance.dividerColor
    property TextFieldColors inputFieldColors: SearchBarDefaults.inputFieldColors()

    function copy(overrides = {}) {
        return SearchBarDefaults.colors(Object.assign({
            containerColor: root.containerColor,
            dividerColor: root.dividerColor,
            inputFieldColors: root.inputFieldColors
        }, overrides));
    }
}
