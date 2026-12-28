import QtQuick
import QtQuick.Layouts
import MD3E.Components as M
import MD3E.Theme

Item {
    id: root
    width: 640
    height: 420
    property int settleMs: 1000

    Rectangle { anchors.fill: parent; color: Theme.colors.surface }
    Text { x: 32; y: 32; text: "Search results"; color: Theme.colors.onSurfaceVariant; font: Typography.titleLarge }
    M.ModalSideSheet {
        id: sheet
        sheetState: M.SheetState { id: sheetState }
        headline: Component { Text { text: "Filters" } }
        content: Component { Text { text: "Modal side sheet"; color: Theme.colors.onSurface; wrapMode: Text.Wrap } }
        actions: M.TextButton { onClick: () => sheetState.hide(); Text { text: "Apply" } }
    }
    function prepare() { sheetState.show(); }
}
