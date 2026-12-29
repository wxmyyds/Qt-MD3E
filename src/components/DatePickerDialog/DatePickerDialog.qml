pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import MD3E.Color
import MD3E.Theme

Item {
    id: root

    property bool visibleInOverlay: false
    property alias opened: popup.opened
    property var onDismissRequest: null
    required property Component confirmButton
    property Component dismissButton: null
    property real shape: DatePickerDefaults.shape
    property real tonalElevation: DatePickerDefaults.tonalElevation
    property DatePickerColors colors: DatePickerDefaults.colors()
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
        objectName: "datePickerDialogPopup"
        parent: root.T.Overlay.overlay
        anchors.centerIn: parent
        modal: true
        dim: true
        focus: true
        padding: 0
        margins: 0
        readonly property Item bodyChild: bodyHost.children.length > 0 ? bodyHost.children[0] : null
        width: Math.min(parent ? parent.width - 32 : 360, Math.max(360, bodyChild ? bodyChild.implicitWidth : 360))
        height: Math.min(parent ? parent.height - 32 : Appearance.datePicker.modalHeight,
                         (bodyChild ? bodyChild.implicitHeight : 400) + actionsRow.height + 16)
        closePolicy: {
            let p = T.Popup.NoAutoClose;
            if (root.properties?.dismissOnBackPress ?? true) p |= T.Popup.CloseOnEscape;
            if (root.properties?.dismissOnClickOutside ?? true) p |= T.Popup.CloseOnPressOutside;
            return p;
        }
        onClosed: {
            const dismissedByPopup = root.visibleInOverlay;
            if (root.visibleInOverlay) root.visibleInOverlay = false;
            if (dismissedByPopup && typeof root.onDismissRequest === "function") root.onDismissRequest();
        }
        T.Overlay.modal: Rectangle {
            objectName: "datePickerDialogScrim"
            color: ColorScheme.applyAlpha(Theme.colors.scrim, Appearance.datePicker.scrimOpacity)
        }
        background: SearchSurface {
            radius: root.shape
            baseColor: root.colors.containerColor
            tonalElevation: root.tonalElevation
            shadowElevation: Appearance.elevation.level3
        }
        contentItem: Item {
            clip: true

            Item {
                id: bodyHost
                readonly property Item _datePickerDialog: root
                width: parent.width
                height: Math.max(0, parent.height - actionsRow.height - 16)
                clip: true
                function _sync() {
                    for (let i = 0; i < children.length; ++i) {
                        const ch = children[i];
                        if (ch) {
                            ch.width = Qt.binding(() => bodyHost.width);
                            ch.height = Qt.binding(() => bodyHost.height);
                        }
                    }
                }
                onChildrenChanged: _sync()
                Component.onCompleted: _sync()
            }

            Row {
                id: actionsRow
                objectName: "datePickerDialogActions"
                anchors.right: parent.right
                anchors.rightMargin: 12
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 8
                spacing: 8

                Loader {
                    active: root.dismissButton !== null
                    visible: active
                    sourceComponent: root.dismissButton
                }
                Loader {
                    sourceComponent: root.confirmButton
                }
            }
        }
    }
}
