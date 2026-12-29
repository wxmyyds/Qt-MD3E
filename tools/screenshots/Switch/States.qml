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
    ColumnLayout {
        anchors.centerIn: parent
        spacing: 12
        RowLayout {
            spacing: 16
            Text { text: "Notifications"; color: Theme.colors.onSurface; font: Typography.bodyLarge; Layout.preferredWidth: 150 }
            M.Switch { checked: root.checked; onCheckedChange: value => root.checked = value; Accessible.name: "通知" }
        }
        RowLayout {
            spacing: 16
            Text { text: "Disabled"; color: Theme.colors.onSurfaceVariant; font: Typography.bodyLarge; Layout.preferredWidth: 150 }
            M.Switch { checked: false; enabled: false; onCheckedChange: () => {}; Accessible.name: "禁用开关" }
        }
    }
}
