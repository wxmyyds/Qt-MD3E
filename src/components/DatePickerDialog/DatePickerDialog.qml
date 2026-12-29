pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import MD3E.Color
import MD3E.Theme

Item {
    id: root

    property alias visibleInOverlay: popup.visible
    readonly property alias opened: popup.opened
    property alias onDismissRequest: popup.dismissRequest
    required property Component confirmButton
    property Component dismissButton: null
    property real shape: DatePickerDefaults.shape
    property real tonalElevation: DatePickerDefaults.tonalElevation
    property DatePickerColors colors: DatePickerDefaults.colors()
    property alias properties: popup.properties
    default property alias content: bodyHost.data

    function open() { popup.open(); }
    function close() { popup.close(); }

    implicitWidth: 0
    implicitHeight: 0
    Accessible.ignored: true

    DialogPopup {
        id: popup
        objectName: "datePickerDialogPopup"
        parent: root.T.Overlay.overlay
        padding: 0
        margins: 0
        readonly property Item bodyChild: {
            const child = bodyHost.children[0];
            return child instanceof Loader ? child.item : child ?? null;
        }
        width: Math.min(parent ? parent.width - 32 : 360, Math.max(360, bodyChild ? bodyChild.implicitWidth : 360))
        height: Math.min(parent ? parent.height - 32 : Appearance.datePicker.modalHeight,
                         (bodyChild ? bodyChild.implicitHeight : 400) + actionsRow.height + 16)
        onAboutToShow: viewport.contentY = 0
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

            Flickable {
                id: viewport
                objectName: "dateDialogViewport"
                width: parent.width
                height: Math.max(0, parent.height - actionsRow.height - 16)
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                contentWidth: width
                contentHeight: Math.max(height, popup.bodyChild?.Layout.minimumHeight || popup.bodyChild?.implicitHeight || 0)
                interactive: contentHeight > height
                onContentHeightChanged: contentY = 0

                Item {
                    id: bodyHost
                    readonly property Item _datePickerDialog: root
                    width: viewport.width
                    height: viewport.contentHeight
                    function _sync() {
                        for (const child of children) {
                            child.width = Qt.binding(() => bodyHost.width);
                            child.height = Qt.binding(() => bodyHost.height);
                        }
                    }
                    onChildrenChanged: _sync()
                    Component.onCompleted: _sync()
                }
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
