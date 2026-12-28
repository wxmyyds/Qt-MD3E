pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as T
import MD3E.Color
import MD3E.Theme

Item {
    id: root

    property bool visibleInOverlay: false
    property alias opened: popup.opened
    property var onDismissRequest: null
    property QtObject properties: QtObject {
        property bool dismissOnBackPress: true
        property bool dismissOnClickOutside: true
    }
    default property alias content: bodyHost.data

    function open() { visibleInOverlay = true; }
    function close() { visibleInOverlay = false; }

    implicitWidth: 0
    implicitHeight: 0
    Accessible.ignored: true

    onVisibleInOverlayChanged: {
        if (visibleInOverlay && !popup.visible) popup.open();
        else if (!visibleInOverlay && popup.visible) popup.close();
    }

    T.Popup {
        id: popup
        objectName: "basicAlertDialogPopup"
        parent: root.T.Overlay.overlay
        anchors.centerIn: parent
        modal: true
        dim: true
        focus: true
        padding: 0
        margins: 24
        implicitWidth: Math.min(560, Math.max(280, bodyHost.childrenRect.width))
        implicitHeight: bodyHost.childrenRect.height
        closePolicy: {
            let p = T.Popup.NoAutoClose;
            if (root.properties?.dismissOnBackPress ?? true) p |= T.Popup.CloseOnEscape;
            if (root.properties?.dismissOnClickOutside ?? true) p |= T.Popup.CloseOnPressOutside;
            return p;
        }
        enter: Transition {
            NumberAnimation {
                property: "opacity"; from: 0; to: 1
                duration: Appearance.animation.expressiveFastEffects.duration
                easing.type: Appearance.animation.expressiveFastEffects.type
                easing.bezierCurve: Appearance.animation.expressiveFastEffects.bezierCurve
            }
            NumberAnimation {
                property: "scale"; from: Appearance.dialog.enterScale; to: 1
                duration: Appearance.fastSpatial.duration
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Appearance.fastSpatial.curve
            }
        }
        exit: Transition {
            NumberAnimation {
                property: "opacity"; to: 0
                duration: Appearance.animation.expressiveFastEffects.duration
                easing.type: Appearance.animation.expressiveFastEffects.type
                easing.bezierCurve: Appearance.animation.expressiveFastEffects.bezierCurve
            }
        }
        onClosed: {
            const dismissedByPopup = root.visibleInOverlay;
            if (root.visibleInOverlay) root.visibleInOverlay = false;
            if (dismissedByPopup && typeof root.onDismissRequest === "function") root.onDismissRequest();
        }
        T.Overlay.modal: Rectangle {
            objectName: "dialogScrim"
            color: ColorScheme.applyAlpha(Theme.colors.scrim, Appearance.dialog.scrimOpacity)
        }
        background: Item {}
        contentItem: Item {
            id: bodyHost
        }
    }
}
