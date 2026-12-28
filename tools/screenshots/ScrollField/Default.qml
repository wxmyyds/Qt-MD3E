import QtQuick
import QtQuick.Layouts
import MD3E.Components as M
import MD3E.Theme

Item {
    id: root
    width: 360
    height: 220
    property int settleMs: 600

    Rectangle { anchors.fill: parent; color: Theme.colors.surface }
    RowLayout {
        anchors.centerIn: parent
        spacing: 16
        Text { text: "Seconds"; color: Theme.colors.onSurface; font: Typography.titleMedium }
        M.ScrollFieldState { id: seconds; itemCount: 60; index: 7 }
        M.ScrollField {
            state: seconds
            contentDescription: "Seconds, 0 to 59"
            Accessible.name: "Seconds"
        }
    }
}
