pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import MD3E.Color
import MD3E.Icons
import MD3E.Theme

Item {
    id: root

    property bool visibleInOverlay: false
    property alias opened: popup.opened
    property var onDismissRequest: null
    required property Component confirmButton
    property Component dismissButton: null
    property Component icon: null
    property Component title: null
    property Component text: null
    property real shape: AlertDialogDefaults.shape
    property color containerColor: AlertDialogDefaults.containerColor
    property color iconContentColor: AlertDialogDefaults.iconContentColor
    property color titleContentColor: AlertDialogDefaults.titleContentColor
    property color textContentColor: AlertDialogDefaults.textContentColor
    property real tonalElevation: AlertDialogDefaults.tonalElevation
    property QtObject properties: QtObject {
        property bool dismissOnBackPress: true
        property bool dismissOnClickOutside: true
    }

    function open() { visibleInOverlay = true; }
    function close() { visibleInOverlay = false; }

    implicitWidth: 0
    implicitHeight: 0
    Accessible.ignored: true

    onVisibleInOverlayChanged: {
        if (visibleInOverlay && !popup.visible) popup.open();
        else if (!visibleInOverlay && popup.visible) popup.close();
    }
    onEnabledChanged: if (!enabled) close()

    function _styleSlot(item, colorFn, styleObj, centerAlign) {
        if (!item) return;
        if (item instanceof MaterialSymbol) {
            if (Qt.colorEqual(item.color, "#000000"))
                item.color = Qt.binding(colorFn);
            if (item.iconSize === 22)
                item.iconSize = AlertDialogDefaults.iconSize;
        } else if (item instanceof Text) {
            if (Qt.colorEqual(item.color, "#000000"))
                item.color = Qt.binding(colorFn);
            if (styleObj && item.font.family !== Fonts.ui) {
                item.font.family = Qt.binding(() => styleObj.family);
                item.font.pixelSize = Qt.binding(() => styleObj.pixelSize);
                item.font.weight = Qt.binding(() => styleObj.weight);
                item.font.letterSpacing = Qt.binding(() => styleObj.letterSpacing);
            }
            item.wrapMode = Text.Wrap;
            item.horizontalAlignment = Qt.binding(() => (typeof centerAlign === "function" ? centerAlign() : centerAlign) ? Text.AlignHCenter : Text.AlignLeft);
            item.width = Qt.binding(() => bodyCol.width);
        }
    }

    T.Popup {
        id: popup
        objectName: "alertDialogPopup"
        parent: root.T.Overlay.overlay
        anchors.centerIn: parent
        modal: true
        dim: true
        focus: true
        padding: 24
        margins: 24
        implicitHeight: bodyCol.implicitHeight + topPadding + bottomPadding
        readonly property real maxAllowedW: Math.min(560, parent ? Math.max(280, parent.width - 48) : 560)
        width: Math.min(maxAllowedW, Math.max(280, Appearance.dialog.preferredWidth))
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
            objectName: "alertDialogScrim"
            color: ColorScheme.applyAlpha(Theme.colors.scrim, Appearance.dialog.scrimOpacity)
        }
        background: SearchSurface {
            objectName: "alertDialogSurface"
            radius: root.shape
            baseColor: root.containerColor
            tonalElevation: root.tonalElevation
            shadowElevation: Appearance.elevation.level3
        }
        contentItem: Column {
            id: bodyCol
            width: popup.availableWidth
            spacing: 16
            Accessible.role: Accessible.Dialog
            Accessible.name: titleSlot.item instanceof Text ? titleSlot.item.text : ""

            Loader {
                id: iconSlot
                objectName: "alertDialogIcon"
                active: root.icon !== null
                visible: active
                anchors.horizontalCenter: parent.horizontalCenter
                sourceComponent: root.icon
                readonly property color contentColor: root.iconContentColor
                onLoaded: root._styleSlot(item, () => root.iconContentColor, null, false)
            }

            Loader {
                id: titleSlot
                objectName: "alertDialogTitle"
                active: root.title !== null
                visible: active
                width: parent.width
                sourceComponent: root.title
                readonly property color contentColor: root.titleContentColor
                onLoaded: root._styleSlot(item, () => root.titleContentColor, Typography.headlineSmall, () => root.icon !== null)
            }

            Loader {
                id: textSlot
                objectName: "alertDialogText"
                active: root.text !== null
                visible: active
                width: parent.width
                sourceComponent: root.text
                readonly property color contentColor: root.textContentColor
                onLoaded: root._styleSlot(item, () => root.textContentColor, Typography.bodyMedium, false)
            }

            Item {
                width: parent.width
                height: actionsFlow.implicitHeight
                readonly property bool stacked: (dismissLoader.implicitWidth + confirmLoader.implicitWidth + 8) > width

                Flow {
                    id: actionsFlow
                    objectName: "alertDialogActions"
                    x: root.LayoutMirroring.enabled ? 0 : parent.width - width
                    layoutDirection: root.LayoutMirroring.enabled ? Qt.LeftToRight : Qt.RightToLeft
                    width: Math.min(parent.width, dismissLoader.implicitWidth + confirmLoader.implicitWidth + 8)
                    spacing: 8

                    Loader {
                        id: confirmLoader
                        objectName: "alertDialogConfirm"
                        sourceComponent: root.confirmButton
                    }

                    Loader {
                        id: dismissLoader
                        objectName: "alertDialogDismiss"
                        active: root.dismissButton !== null
                        visible: active
                        sourceComponent: root.dismissButton
                    }
                }
            }
        }
    }
}
