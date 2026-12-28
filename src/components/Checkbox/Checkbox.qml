import QtQuick

CheckboxBase {
    id: root
    required property bool checked
    required property var onCheckedChange

    _toggleState: checked ? ToggleableState.On : ToggleableState.Off
    _activate: typeof onCheckedChange === "function" ? () => root.onCheckedChange(!root.checked) : null
}
