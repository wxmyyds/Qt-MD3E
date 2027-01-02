import QtQuick
import MD3E.Components as M

// The inspector owns selection. Clicking a row requests a settings change;
// the selected appearance always follows the value in the panel model.
M.TextButton {
    id: option
    property string text
    property bool checked: false
    colors: checked ? M.ButtonDefaults.filledTonalButtonColors() : M.ButtonDefaults.textButtonColors()
    minContainerHeight: M.ButtonDefaults.extraSmallContainerHeight
    shapes: M.ButtonDefaults.shapesFor(minContainerHeight)
    Accessible.checkable: true
    Accessible.checked: checked
    Text { text: option.text }
}
