import QtQuick
import QtQuick.Layouts

SideSheetPanel {
    property SheetState sheetState: SheetState { enabledValues: [SheetValue.Hidden, SheetValue.Expanded] }
    property bool backHandlerEnabled: true
    _controller: sheetState
    _backEnabled: backHandlerEnabled
    implicitWidth: _controller ? _controller._extent : 0
    Layout.fillHeight: true
}
