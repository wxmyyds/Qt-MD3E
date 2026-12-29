import QtQuick
import QtQuick.Layouts
import MD3E.Components as M
import MD3E.Theme
import MD3E.Icons

Item {
    id: root
    width: 404
    height: 112
    property int settleMs: 600
    property bool selected: true

    Rectangle { anchors.fill: parent; color: Theme.colors.surface }
    Row {
        anchors.centerIn: parent
        spacing: 12
        M.FilterChip {
            selected: root.selected
            onClick: () => root.selected = !root.selected
            label: Component { Text { text: "Filter" } }
            leadingIcon: Component { MaterialSymbol { text: "filter_list" } }
        }
        M.ElevatedFilterChip {
            selected: false
            onClick: () => {}
            label: Component { Text { text: "Elevated" } }
            leadingIcon: Component { MaterialSymbol { text: "star" } }
        }
        M.InputChip {
            selected: false
            onClick: () => {}
            label: Component { Text { text: "Alex" } }
            avatar: Component { Rectangle { width: 24; height: 24; radius: 12; color: Theme.colors.primary; Text { anchors.centerIn: parent; text: "A"; color: Theme.colors.onPrimary } } }
            trailingIcon: Component { MaterialSymbol { text: "close" } }
        }
    }
}
