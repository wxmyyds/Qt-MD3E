import QtQuick
import QtQuick.Layouts
import MD3E.Components as M
import MD3E.Theme

Item {
    id: root
    width: 640
    height: 420
    property int settleMs: 900

    Rectangle { anchors.fill: parent; color: Theme.colors.surface }
    Column {
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: sheet.left
        anchors.margins: 24
        spacing: 12
        Text { text: "Document details"; color: Theme.colors.onSurface; font: Typography.headlineSmall }
        Text { text: "The standard side sheet reserves horizontal space while open."; color: Theme.colors.onSurfaceVariant; width: parent.width; wrapMode: Text.Wrap }
    }
    M.SideSheet {
        id: sheet
        anchors.right: parent.right
        height: parent.height
        sheetState: M.SheetState { id: sheetState }
        headline: Component { Text { text: "Details" } }
        content: Component { Text { text: "Standard side sheet"; color: Theme.colors.onSurface; wrapMode: Text.Wrap } }
        actions: M.TextButton { onClick: () => sheetState.hide(); Text { text: "Done" } }
    }
    function prepare() { sheetState.show(); }
}
