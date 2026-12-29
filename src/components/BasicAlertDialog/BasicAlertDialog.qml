pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as T
import MD3E.Color
import MD3E.Theme

Item {
    id: root

    property alias visibleInOverlay: popup.visible
    readonly property alias opened: popup.opened
    property alias onDismissRequest: popup.dismissRequest
    property alias properties: popup.properties
    default property alias content: bodyHost.data

    function open() { popup.open(); }
    function close() { popup.close(); }

    implicitWidth: 0
    implicitHeight: 0
    Accessible.ignored: true

    DialogPopup {
        id: popup
        objectName: "basicAlertDialogPopup"
        parent: root.T.Overlay.overlay
        padding: 0
        margins: 24
        implicitWidth: Math.min(560, Math.max(280, bodyHost.childrenRect.width))
        implicitHeight: bodyHost.childrenRect.height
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
