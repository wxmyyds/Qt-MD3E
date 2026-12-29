import QtQuick

SheetPanel {
    id: root
    property SheetState sheetState: SheetState {}
    property real sheetMaxWidth: _spec.maxWidth
    property bool sheetGesturesEnabled: true
    property alias scrimColor: popup.scrimColor
    property alias properties: popup.properties
    _controller: sheetState
    _maxWidth: sheetMaxWidth
    _gestures: sheetGesturesEnabled
    _backEnabled: properties ? properties.shouldDismissOnBackPress : true
    _layer: popup.contentItem
    SheetPopup { id: popup; owner: root }
}
