pragma ComponentBehavior: Bound
import QtQuick
import MD3E.Components as M
import MD3E.Theme
import MD3E.Icons

Item {
    width: 508
    height: 424
    component Action: M.IconButton {
        id: action
        required property string symbol
        onClick: () => {}
        MaterialSymbol { text: action.symbol }
    }
    component Editor: M.HorizontalFloatingToolbar {
        id: editor
        property bool bold: true
        property bool vivid: false
        property bool withFab: false
        colors: vivid ? M.FloatingToolbarDefaults.vibrantFloatingToolbarColors()
                      : M.FloatingToolbarDefaults.standardFloatingToolbarColors()
        leadingContent: withFab ? null : undoAction
        trailingContent: withFab ? null : redoAction
        floatingActionButton: withFab ? (vivid ? vibrantFab : standardFab) : null
        floatingActionButtonPosition: vivid ? M.FloatingToolbarHorizontalFabPosition.Start
                                           : M.FloatingToolbarHorizontalFabPosition.End
        Action { Accessible.name: "斜体"; symbol: "format_italic" }
        M.FilledTonalIconToggleButton {
            Accessible.name: "加粗"
            checked: editor.bold
            onCheckedChange: value => editor.bold = value
            MaterialSymbol { text: "format_bold" }
        }
        Action { Accessible.name: "下划线"; symbol: "format_underlined" }
    }
    Component { id: undoAction; Action { Accessible.name: "撤销"; symbol: "undo" } }
    Component { id: redoAction; Action { Accessible.name: "重做"; symbol: "redo" } }
    Component {
        id: standardFab
        M.FloatingToolbarDefaults.StandardFloatingActionButton {
            Accessible.name: "保存"
            onClick: () => {}
            content: MaterialSymbol { text: "check" }
        }
    }
    Component {
        id: vibrantFab
        M.FloatingToolbarDefaults.VibrantFloatingActionButton {
            Accessible.name: "保存"
            onClick: () => {}
            content: MaterialSymbol { text: "check" }
        }
    }
    component Pair: Row {
        id: pair
        property bool vivid: false
        property bool withFab: false
        height: 80
        spacing: 28
        Item {
            width: 272
            height: 80
            Editor {
                anchors.centerIn: parent
                expanded: true
                vivid: pair.vivid
                withFab: pair.withFab
            }
        }
        Item {
            width: 168
            height: 80
            Item {
                anchors.centerIn: parent
                width: pair.withFab ? 80 : 168
                height: 80
                Editor {
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: pair.vivid ? parent.left : undefined
                    anchors.right: pair.vivid ? undefined : parent.right
                    expanded: false
                    vivid: pair.vivid
                    withFab: pair.withFab
                }
            }
        }
    }
    Column {
        x: 22
        y: 22
        spacing: 20
        Pair {}
        Pair { vivid: true }
        Pair { withFab: true }
        Pair { withFab: true; vivid: true }
    }
}
