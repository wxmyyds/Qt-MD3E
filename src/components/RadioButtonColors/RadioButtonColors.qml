import QtQuick
import MD3E.Color
import MD3E.Theme

QtObject {
    id: root
    readonly property color _disabled: ColorScheme.applyAlpha(Appearance.radioButton.disabledColor, Appearance.radioButton.disabledOpacity)

    property color selectedColor: Appearance.radioButton.selectedColor
    property color unselectedColor: Appearance.radioButton.unselectedColor
    property color disabledSelectedColor: _disabled
    property color disabledUnselectedColor: _disabled

    function copy(overrides = {}) {
        return RadioButtonDefaults.colors(Object.assign({
            selectedColor: root.selectedColor,
            unselectedColor: root.unselectedColor,
            disabledSelectedColor: root.disabledSelectedColor,
            disabledUnselectedColor: root.disabledUnselectedColor
        }, overrides));
    }
}
