pragma ComponentBehavior: Bound
import QtQuick
import MD3E.Components as M
import MD3E.Icons
import MD3E.Theme

Item {
    width: 416
    height: 340
    Row {
        anchors.centerIn: parent
        spacing: 36
        Repeater {
            model: [false, true]
            delegate: M.FloatingActionButtonMenu {
                id: menu
                required property bool modelData
                anchors.bottom: parent.bottom
                expanded: modelData
                button: M.ToggleFloatingActionButton {
                    checked: menu.expanded
                    Accessible.name: checked ? "Close" : "Create"
                    onCheckedChange: value => menu.expanded = value
                    MaterialSymbol { text: menu.expanded ? "close" : "add" }
                }
                Repeater {
                    model: [["New folder", "create_new_folder"], ["Upload", "upload"], ["Scan", "document_scanner"]]
                    delegate: M.FloatingActionButtonMenuItem {
                        id: action
                        required property var modelData
                        text: Text { text: action.modelData[0] }
                        icon: MaterialSymbol { text: action.modelData[1] }
                        onClick: () => menu.expanded = false
                    }
                }
            }
        }
    }
}
