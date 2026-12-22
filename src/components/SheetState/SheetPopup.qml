import QtQuick
import QtQuick.Templates as T
import MD3E.Color

T.Popup {
    id: popup
    required property Item owner
    property color scrimColor: ColorScheme.applyAlpha(owner._spec.scrimColor, owner._spec.scrimOpacity)
    readonly property QtObject properties: QtObject {
        property bool shouldDismissOnBackPress: true
        property bool shouldDismissOnClickOutside: true
    }
    property bool ready: false
    readonly property bool available: ready && !!owner.sheetState && owner.sheetState._ready && owner.visible && owner.enabled && !!owner.Window.window
    Component.onCompleted: ready = true
    onAvailableChanged: {
        if (available && owner.sheetState.targetValue === SheetState.Hidden && !owner.sheetState._present)
            owner.sheetState.show();
    }
    readonly property bool showing: available && owner.sheetState._present
    onShowingChanged: {
        if (showing) present();
        else dismiss();
    }
    objectName: "sheetPopup"
    parent: owner.T.Overlay.overlay
    width: parent ? parent.width : 0
    height: parent ? parent.height : 0
    padding: 0; margins: 0
    modal: true; dim: false; focus: true
    closePolicy: T.Popup.NoAutoClose
    property Item opener
    property bool keyboard: false
    function present() {
        opener = owner.Window.window.activeFocusItem;
        keyboard = opener instanceof T.Control && opener.visualFocus;
        open();
    }
    function activate() {
        if (!opened || !activeFocus || !available || owner.sheetState.targetValue === SheetState.Hidden) return;
        owner._panel._focusFirst(keyboard ? Qt.TabFocusReason : Qt.OtherFocusReason);
    }
    onOpened: Qt.callLater(activate)
    function dismiss() {
        // A newer modal may already own focus when a lower sheet closes.
        const restore = activeFocus && opener && opener.visible && opener.enabled && opener.Window.window === owner.Window.window;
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
            color: popup.scrimColor
            opacity: !!owner.sheetState && owner.sheetState.targetValue !== SheetState.Hidden ? 1 : 0
            Behavior on opacity {
                NumberAnimation {
                    duration: owner._spec.scrimMotion.duration
                    easing.type: owner._spec.scrimMotion.type
                    easing.bezierCurve: owner._spec.scrimMotion.bezierCurve
                }
            }
            MouseArea {
                anchors.fill: parent
                onClicked: if (popup.properties.shouldDismissOnClickOutside) owner.sheetState._request(SheetState.Hidden, true)
            }
        }
    }
}
