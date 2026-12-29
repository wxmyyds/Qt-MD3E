import QtQuick
import QtQuick.Layouts
import MD3E.Components as M
import MD3E.Theme

Item {
    id: root
    width: 560
    height: 270
    property int settleMs: 600

    Rectangle { anchors.fill: parent; color: Theme.colors.surface }
    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 20
        spacing: 12
        Text { text: "ListItem variants"; color: Theme.colors.onSurface; font: Typography.titleMedium }
        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 8
            ColumnLayout {
                Layout.fillWidth: true
                spacing: M.ListItemDefaults.segmentedGap
                M.ListItem {
                    Layout.fillWidth: true
                    content: Component { Text { text: "Account" } }
                    supportingContent: Component { Text { text: "Personal profile" } }
                }
                M.ListItem {
                    Layout.fillWidth: true
                    selected: true
                    onClick: () => {}
                    content: Component { Text { text: "Selected item" } }
                    leadingContent: Component { Rectangle { width: 20; height: 20; radius: 10; color: Theme.colors.primary } }
                }
            }
            ColumnLayout {
                Layout.fillWidth: true
                spacing: M.ListItemDefaults.segmentedGap
                M.SegmentedListItem {
                    Layout.fillWidth: true
                    shapes: M.ListItemDefaults.segmentedShapes(0, 2)
                    content: Component { Text { text: "First segment" } }
                }
                M.SegmentedListItem {
                    Layout.fillWidth: true
                    shapes: M.ListItemDefaults.segmentedShapes(1, 2)
                    content: Component { Text { text: "Second segment" } }
                    trailingContent: Component { Text { text: "2" } }
                }
            }
        }
    }
}
