import QtQuick
import QtQuick.Layouts
import MD3E.Components as M
import MD3E.Theme

Item {
    id: root
    width: 420
    height: 180
    property int settleMs: 600

    Rectangle { anchors.fill: parent; color: Theme.colors.surface }
    RowLayout {
        anchors.fill: parent
        anchors.margins: 24
        spacing: 24
        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 12
            Text { text: "Horizontal"; color: Theme.colors.onSurface; font: Typography.titleMedium }
            Text { text: "Group one"; color: Theme.colors.onSurfaceVariant }
            M.HorizontalDivider { Layout.fillWidth: true }
            Text { text: "Group two"; color: Theme.colors.onSurfaceVariant }
            M.HorizontalDivider { Layout.fillWidth: true; thickness: 2; color: Theme.colors.primary }
        }
        M.VerticalDivider { Layout.fillHeight: true; thickness: 1 }
    }
}
