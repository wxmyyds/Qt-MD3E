import QtQuick
import QtQuick.Layouts
import MD3E.Components as M
import MD3E.Theme

Item {
    id: root
    width: 420
    height: 180
    property int settleMs: 600
    property bool checked: true

    Rectangle { anchors.fill: parent; color: Theme.colors.surface }
    RowLayout {
        anchors.centerIn: parent
        spacing: 20
        ColumnLayout {
            spacing: 4
            M.Checkbox {
                checked: root.checked
                onCheckedChange: value => root.checked = value
                Accessible.name: "选中"
            }
            Text { text: "On"; color: Theme.colors.onSurfaceVariant; Layout.alignment: Qt.AlignHCenter }
        }
        ColumnLayout {
            spacing: 4
            M.Checkbox {
                checked: false
                onCheckedChange: () => {}
                Accessible.name: "未选"
            }
            Text { text: "Off"; color: Theme.colors.onSurfaceVariant; Layout.alignment: Qt.AlignHCenter }
        }
        ColumnLayout {
            spacing: 4
            M.TriStateCheckbox {
                state: M.ToggleableState.Indeterminate
                onClick: () => {}
                Accessible.name: "部分选中"
            }
            Text { text: "Mixed"; color: Theme.colors.onSurfaceVariant; Layout.alignment: Qt.AlignHCenter }
        }
    }
}
