import QtQuick
import MD3E.Components as M
import MD3E.Icons

Item {
    width: 460
    height: 520
    property int settleMs: 700

    M.DropdownMenuPopup {
        id: popup
        expanded: true
        anchorPosition: M.MenuAnchorPosition.Below
        offset: Qt.point(120, 80)

        M.DropdownMenuGroup {
            shapes: M.MenuDefaults.groupShape(0, 2)
            M.MenuDefaults.DropdownMenuGroupLabel {
                Text { text: qsTr("File") }
            }
            M.DropdownMenuItem {
                onClick: () => popup.expanded = false
                shape: M.MenuDefaults.itemShape(0, 2).shape
                text: Component { Text { text: qsTr("New document") } }
                leadingIcon: Component { MaterialSymbol { text: "add" } }
            }
            M.CheckableDropdownMenuItem {
                checked: true
                onCheckedChange: value => checked = value
                text: Component { Text { text: qsTr("Keep local copy") } }
                leadingIcon: Component { MaterialSymbol { text: "cloud" } }
            }
        }

        M.DropdownMenuGroup {
            shapes: M.MenuDefaults.groupShape(1, 2)
            M.SelectableDropdownMenuItem {
                selected: true
                onClick: () => {}
                text: Component { Text { text: qsTr("Compact layout") } }
                selectedLeadingIcon: Component { MaterialSymbol { text: "check" } }
            }
            M.SelectableDropdownMenuItem {
                selected: false
                onClick: () => {}
                text: Component { Text { text: qsTr("Comfortable layout") } }
            }
        }
    }
}
