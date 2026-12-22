import QtQuick

SheetPanel {
    property SheetState state: SheetState {}
    property real maxWidth: _spec.maxWidth
    property bool gesturesEnabled: true
    property bool backHandlerEnabled: true
    property real shadowElevation: 0
    tonalElevation: _spec.tonalElevation
    _controller: state
    _maxWidth: maxWidth
    _gestures: gesturesEnabled
    _backEnabled: backHandlerEnabled
    _shadow: shadowElevation
}
