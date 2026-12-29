pragma ComponentBehavior: Bound
import QtQuick
import MD3E.Components as M
import MD3E.Theme
import MD3E.Icons

Item {
    width: 480
    height: 184

    component Editor: M.FlexibleBottomAppBar {
        id: bar
        width: parent.width
        property bool bold: true
        property bool italic: false
        M.IconButton {
            Accessible.name: "撤销"
            onClick: () => {}
            MaterialSymbol { text: "undo" }
        }
        M.IconButton {
            Accessible.name: "重做"
            onClick: () => {}
            MaterialSymbol { text: "redo" }
        }
        M.FilledTonalIconToggleButton {
            Accessible.name: "加粗"
            checked: bar.bold
            onCheckedChange: value => bar.bold = value
            MaterialSymbol { text: "format_bold" }
        }
        M.IconToggleButton {
            Accessible.name: "斜体"
            checked: bar.italic
            onCheckedChange: value => bar.italic = value
            MaterialSymbol { text: "format_italic" }
        }
        M.IconButton {
            Accessible.name: "更多操作"
            onClick: () => {}
            MaterialSymbol { text: "more_vert" }
        }
    }
    Column {
        x: 20
        y: 20
        width: parent.width - 40
        spacing: 16
        Editor {}
        Editor {
            containerColor: Theme.colors.primaryContainer
            horizontalArrangement: M.BottomAppBarDefaults.flexibleFixedHorizontalArrangement
        }
    }
}
