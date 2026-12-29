pragma ComponentBehavior: Bound
import QtQuick
import MD3E.Components as M
import MD3E.Icons
import MD3E.Theme

Item {
    width: 340
    height: 240
    Column {
        anchors.centerIn: parent
        spacing: 20
        Row {
            spacing: 24
            M.IconButton {
                onClick: () => {}
                Accessible.name: "Edit"
                MaterialSymbol { text: "edit" }
            }
            M.FilledIconButton {
                onClick: () => {}
                Accessible.name: "Edit"
                MaterialSymbol { text: "edit" }
            }
            M.FilledTonalIconButton {
                onClick: () => {}
                Accessible.name: "Edit"
                MaterialSymbol { text: "edit" }
            }
            M.OutlinedIconButton {
                onClick: () => {}
                Accessible.name: "Edit"
                MaterialSymbol { text: "edit" }
            }
        }
        Repeater {
            model: [false, true]
            delegate: Row {
                id: group
                required property bool modelData
                spacing: 24
                M.IconToggleButton {
                    checked: group.modelData
                    onCheckedChange: value => checked = value
                    shapes: M.IconButtonDefaults.toggleableShapes()
                    Accessible.name: "Favorite"
                    MaterialSymbol { text: "favorite"; fill: group.modelData ? 1 : 0 }
                }
                M.FilledIconToggleButton {
                    checked: group.modelData
                    onCheckedChange: value => checked = value
                    shapes: M.IconButtonDefaults.toggleableShapes()
                    Accessible.name: "Favorite"
                    MaterialSymbol { text: "favorite"; fill: group.modelData ? 1 : 0 }
                }
                M.FilledTonalIconToggleButton {
                    checked: group.modelData
                    onCheckedChange: value => checked = value
                    shapes: M.IconButtonDefaults.toggleableShapes()
                    Accessible.name: "Favorite"
                    MaterialSymbol { text: "favorite"; fill: group.modelData ? 1 : 0 }
                }
                M.OutlinedIconToggleButton {
                    checked: group.modelData
                    onCheckedChange: value => checked = value
                    shapes: M.IconButtonDefaults.toggleableShapes()
                    Accessible.name: "Favorite"
                    MaterialSymbol { text: "favorite"; fill: group.modelData ? 1 : 0 }
                }
            }
        }
    }
}
