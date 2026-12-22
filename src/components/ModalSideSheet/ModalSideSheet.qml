import QtQuick

SideSheetPanel {
    id: root
    property SheetState sheetState: SheetState { enabledValues: [SheetState.Hidden, SheetState.Expanded] }
    property alias scrimColor: popup.scrimColor
    readonly property alias properties: popup.properties
    _controller: sheetState
    _backEnabled: properties.shouldDismissOnBackPress
    _layer: popup.contentItem
    SheetPopup { id: popup; owner: root }
}
