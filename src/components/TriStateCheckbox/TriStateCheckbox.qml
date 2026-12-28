import QtQuick

CheckboxBase {
    id: root
    required property int state
    required property var onClick

    _toggleState: state
    _activate: typeof onClick === "function" ? () => root.onClick() : null
}
