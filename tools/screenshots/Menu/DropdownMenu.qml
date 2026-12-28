import QtQuick
import MD3E.Components as M
import MD3E.Icons

Item {
    width: 420
    height: 440
    property int settleMs: 700

    M.DropdownMenu {
        id: menu
        expanded: true
        offset: Qt.point(120, 80)

        M.DropdownMenuItem {
            onClick: () => menu.expanded = false
            text: Component { Text { text: qsTr("Open") } }
            leadingIcon: Component { MaterialSymbol { text: "folder_open" } }
            trailingContent: Component { M.MenuDefaults.DropdownMenuItemTrailingLabel { text: "Ctrl+O" } }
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
