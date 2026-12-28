import QtQuick
import QtQuick.Layouts
import MD3E.Components as M
import MD3E.Theme

Item {
    id: root
    width: 560
    height: 220
    property int settleMs: 600

    Rectangle { anchors.fill: parent; color: Theme.colors.surface }
    RowLayout {
        anchors.fill: parent
        anchors.margins: 20
        spacing: 16

        M.Card {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Item {
                Layout.fillWidth: true
                Layout.fillHeight: true
                implicitWidth: 150
                implicitHeight: 120
                Column {
                    anchors.fill: parent
                    anchors.margins: 16
                    spacing: 8
                    Text { text: "Filled card"; color: Theme.colors.onSurface; font: Typography.titleMedium }
                    Text { text: "A quiet surface for related content."; color: Theme.colors.onSurfaceVariant; wrapMode: Text.Wrap; width: parent.width }
                }
            }
        }
        M.ElevatedCard {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Item {
                Layout.fillWidth: true
                Layout.fillHeight: true
                implicitWidth: 150
                implicitHeight: 120
                Column {
                    anchors.fill: parent
                    anchors.margins: 16
                    spacing: 8
                    Text { text: "Elevated"; color: Theme.colors.onSurface; font: Typography.titleMedium }
                    Text { text: "Level 1 resting elevation."; color: Theme.colors.onSurfaceVariant; wrapMode: Text.Wrap; width: parent.width }
                }
            }
        }
        M.OutlinedCard {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Item {
                Layout.fillWidth: true
                Layout.fillHeight: true
                implicitWidth: 150
                implicitHeight: 120
                Column {
                    anchors.fill: parent
                    anchors.margins: 16
                    spacing: 8
                    Text { text: "Outlined"; color: Theme.colors.onSurface; font: Typography.titleMedium }
                    Text { text: "A one-pixel outline separates the group."; color: Theme.colors.onSurfaceVariant; wrapMode: Text.Wrap; width: parent.width }
                }
            }
        }
    }
}
