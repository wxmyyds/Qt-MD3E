import QtQuick
import QtQuick.Templates as T
import MD3E.Color

SheetPanel {
    id: root
    property SheetState sheetState: SheetState {}
    property real sheetMaxWidth: _spec.maxWidth
    property bool sheetGesturesEnabled: true
    property color scrimColor: ColorScheme.applyAlpha(_spec.scrimColor, _spec.scrimOpacity)
    readonly property QtObject properties: QtObject {
        property bool shouldDismissOnBackPress: true
        property bool shouldDismissOnClickOutside: true
    }
    _controller: sheetState
    _maxWidth: sheetMaxWidth
    _gestures: sheetGesturesEnabled
    _backEnabled: properties.shouldDismissOnBackPress
    _layer: popup.contentItem
    property bool _ready: false
    readonly property bool _available: _ready && sheetState._ready && visible && enabled && !!Window.window
    Component.onCompleted: _ready = true
    on_AvailableChanged: if (_available && !sheetState._present) sheetState.show()
    readonly property bool _show: _available && sheetState._present
    on_ShowChanged: {
        if (_show) popup.present();
        else popup.dismiss();
    }
    T.Popup {
        id: popup
        objectName: "sheetPopup"
        parent: root.T.Overlay.overlay
        width: parent ? parent.width : 0
        height: parent ? parent.height : 0
        padding: 0; margins: 0
        modal: true; dim: false; focus: true
        closePolicy: T.Popup.NoAutoClose
        property Item opener
        property bool keyboard: false
        function present() {
            opener = root.Window.window.activeFocusItem;
            keyboard = opener instanceof T.Control && opener.visualFocus;
            open();
        }
        function activate() {
            if (!opened || !activeFocus || !root._available || root.sheetState.targetValue === SheetState.Hidden) return;
            root._focusFirst(keyboard ? Qt.TabFocusReason : Qt.OtherFocusReason);
        }
        onOpened: Qt.callLater(activate)
        function dismiss() {
            // A newer modal may already own focus when a lower sheet closes.
            const restore = activeFocus && opener && opener.visible && opener.enabled && opener.Window.window === root.Window.window;
            close();
            if (restore && opener) {
                const reason = keyboard ? Qt.TabFocusReason : Qt.OtherFocusReason;
                // Popup may already have restored this control with OtherFocusReason.
                if (!opener.activeFocus) opener.forceActiveFocus(reason);
                else if (opener instanceof T.Control) opener.focusReason = reason;
            }
            opener = null;
        }
        contentItem: Item {
            Rectangle {
                objectName: "sheetScrim"
                anchors.fill: parent
                color: root.scrimColor
                opacity: root.sheetState.targetValue !== SheetState.Hidden ? 1 : 0
                Behavior on opacity {
                    NumberAnimation {
                        duration: root._spec.scrimMotion.duration
                        easing.type: root._spec.scrimMotion.type
                        easing.bezierCurve: root._spec.scrimMotion.bezierCurve
                    }
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: if (root.properties.shouldDismissOnClickOutside) root.sheetState._request(SheetState.Hidden, true)
                }
            }
        }
    }
}
