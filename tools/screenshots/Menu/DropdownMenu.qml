import QtQuick
import MD3E.Components as M
import MD3E.Icons

Item {
    width: 420
    height: 440
    property int settleMs: 700

    Item { id: anchor; x: 126; y: 140 }
    M.DropdownMenu {
        id: menu
        parent: anchor
        expanded: true
        onDismissRequest: () => menu.expanded = false

        M.DropdownMenuItem {
            onClick: () => menu.expanded = false
            text: Component { Text { text: qsTr("Open") } }
            leadingIcon: Component { MaterialSymbol { text: "folder_open" } }
            trailingIcon: M.MenuDefaults.DropdownMenuItemTrailingLabel { Text { text: "Ctrl+O" } }
        }
        M.DropdownMenuItem {
            onClick: () => menu.expanded = false
            text: Component { Text { text: qsTr("Save") } }
            leadingIcon: Component { MaterialSymbol { text: "save" } }
        }
        M.DropdownMenuItem {
            enabled: false
            onClick: () => {}
            text: Component { Text { text: qsTr("Print") } }
            leadingIcon: Component { MaterialSymbol { text: "print" } }
        }
    }
}
