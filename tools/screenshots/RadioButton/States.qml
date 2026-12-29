import QtQuick
import QtQuick.Layouts
import MD3E.Components as M
import MD3E.Theme

Item {
    id: root
    width: 420
    height: 180
    property int settleMs: 600
    property int selected: 1

    Rectangle { anchors.fill: parent; color: Theme.colors.surface }
    ColumnLayout {
        anchors.centerIn: parent
        spacing: 4
        Repeater {
            model: ["All items", "Favorites", "Recently opened"]
            delegate: RowLayout {
                required property int index
                required property string modelData
                spacing: 8
                M.RadioButton {
                    selected: root.selected === index
                    onClick: () => root.selected = index
                    Accessible.name: modelData
                }
                Text { text: modelData; color: Theme.colors.onSurface; font: Typography.bodyLarge }
            }
        }
    }
}
