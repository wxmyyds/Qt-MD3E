import QtQuick
import QtQuick.Layouts
import MD3E.Components as M
import MD3E.Icons

Item {
    width: 460
    height: 520
    property int settleMs: 700

    Item { id: anchor; x: 115; y: 124 }
    M.DropdownMenuPopup {
        id: popup
        parent: anchor
        expanded: true
        onDismissRequest: () => popup.expanded = false

        M.DropdownMenuGroup {
            shapes: M.MenuDefaults.groupShape(0, 2)
            M.MenuDefaults.DropdownMenuGroupLabel {
                Text { text: qsTr("File") }
            }
            M.HorizontalDivider {
                Layout.leftMargin: M.MenuDefaults.horizontalDividerPadding.start
                Layout.rightMargin: M.MenuDefaults.horizontalDividerPadding.end
                Layout.topMargin: M.MenuDefaults.horizontalDividerPadding.top
                Layout.bottomMargin: M.MenuDefaults.horizontalDividerPadding.bottom
            }
            M.DropdownMenuItem {
                onClick: () => popup.expanded = false
                shape: M.MenuDefaults.itemShape(0, 2).shape
                text: Component { Text { text: qsTr("New document") } }
                leadingIcon: MaterialSymbol { text: "add" }
                trailingContent: M.MenuDefaults.DropdownMenuItemTrailingLabel { Text { text: "Ctrl+N" } }
            }
            M.CheckableDropdownMenuItem {
                id: keepLocal
                checked: true
                shapes: M.MenuDefaults.itemShape(1, 2)
                onCheckedChange: value => keepLocal.checked = value
                checkedLeadingIcon: MaterialSymbol { text: "check" }
                text: Component { Text { text: qsTr("Keep local copy") } }
                leadingIcon: MaterialSymbol { text: "cloud" }
                supportingText: Text { text: qsTr("Available offline") }
            }
        }
        Item { implicitHeight: M.MenuDefaults.groupSpacing }
        M.DropdownMenuGroup {
            shapes: M.MenuDefaults.groupShape(1, 2)
            M.SelectableDropdownMenuItem {
                shapes: M.MenuDefaults.itemShape(0, 2)
                selected: true
                onClick: () => {}
                text: Component { Text { text: qsTr("Compact layout") } }
                selectedLeadingIcon: Component { MaterialSymbol { text: "check" } }
            }
            M.SelectableDropdownMenuItem {
                shapes: M.MenuDefaults.itemShape(1, 2)
                selected: false
                onClick: () => {}
                text: Component { Text { text: qsTr("Comfortable layout") } }
                selectedLeadingIcon: MaterialSymbol { text: "check" }
            }
        }
    }
}
