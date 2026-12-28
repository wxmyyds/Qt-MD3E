import QtQuick

SideSheetPanel {
    id: root
    property SheetState sheetState: SheetState { enabledValues: [SheetValue.Hidden, SheetValue.Expanded] }
    property alias scrimColor: popup.scrimColor
    property alias properties: popup.properties
    _controller: sheetState
    _backEnabled: properties ? properties.shouldDismissOnBackPress : true
    _layer: popup.contentItem
    SheetPopup { id: popup; owner: root }
}
