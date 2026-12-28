import QtQuick
import QtQuick.Layouts
import MD3E.Components as M
import MD3E.Theme

Item {
    id: root
    width: 440
    height: 560
    property int settleMs: 900

    Rectangle { anchors.fill: parent; color: Theme.colors.surface }
    Column {
        anchors.fill: parent
        anchors.margins: 24
        spacing: 12
        Text { text: "Page content"; color: Theme.colors.onSurface; font: Typography.headlineSmall }
        Text { text: "The standard sheet shares the host surface."; color: Theme.colors.onSurfaceVariant; wrapMode: Text.Wrap; width: parent.width }
    }
    M.BottomSheet {
        id: sheet
        anchors.fill: parent
        sheetState: M.SheetState { id: sheetState }
        content: Component {
            Column {
                width: sheet.width
                spacing: 8
                padding: 24
                Text { text: "Choose a destination"; color: Theme.colors.onSurface; font: Typography.titleLarge }
                Text { text: "Standard bottom sheet"; color: Theme.colors.onSurfaceVariant }
            }
        }
    }
    function prepare() { sheetState.show(); }
}
