import QtQuick
import QtQuick.Layouts

SideSheetPanel {
    property SheetState state: SheetState { enabledValues: [SheetState.Hidden, SheetState.Expanded] }
    property bool backHandlerEnabled: true
    _controller: state
    _backEnabled: backHandlerEnabled
    implicitWidth: _controller ? _controller._extent : 0
    Layout.fillHeight: true
}
