pragma ComponentBehavior: Bound
import QtQuick
import MD3E.Components as M
import MD3E.Theme
import MD3E.Icons

Item {
    width: 424
    height: 508
    component Action: M.IconButton {
        id: action
        required property string symbol
        onClick: () => {}
        MaterialSymbol { text: action.symbol }
    }
    component Editor: M.VerticalFloatingToolbar {
        id: editor
        property bool bold: true
        property bool vivid: false
        property bool withFab: false
        colors: vivid ? M.FloatingToolbarDefaults.vibrantFloatingToolbarColors()
                      : M.FloatingToolbarDefaults.standardFloatingToolbarColors()
        leadingContent: withFab ? null : undoAction
        trailingContent: withFab ? null : redoAction
        floatingActionButton: withFab ? (vivid ? vibrantFab : standardFab) : null
        floatingActionButtonPosition: vivid ? M.FloatingToolbarVerticalFabPosition.Top
                                           : M.FloatingToolbarVerticalFabPosition.Bottom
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
    component Pair: Column {
        id: pair
        property bool vivid: false
        property bool withFab: false
        width: 80
        spacing: 28
        Item {
            height: 272
            width: 80
            Editor {
                anchors.centerIn: parent
                expanded: true
                vivid: pair.vivid
                withFab: pair.withFab
            }
        }
        Item {
            height: 168
            width: 80
            Item {
                anchors.centerIn: parent
                height: pair.withFab ? 80 : 168
                width: 80
                Editor {
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.top: pair.vivid ? parent.top : undefined
                    anchors.bottom: pair.vivid ? undefined : parent.bottom
                    expanded: false
                    vivid: pair.vivid
                    withFab: pair.withFab
                }
            }
        }
    }
    Row {
        x: 22
        y: 22
        spacing: 20
        Pair {}
        Pair { vivid: true }
        Pair { withFab: true }
        Pair { withFab: true; vivid: true }
    }
}
