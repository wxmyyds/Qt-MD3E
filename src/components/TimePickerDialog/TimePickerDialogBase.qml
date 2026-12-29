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
    required property Component confirmButton
    property Component dismissButton: null
    property Component title: null
    property Component modeToggleButton: null
    property real shape: TimePickerDialogDefaults.shape
    property color containerColor: TimePickerDialogDefaults.containerColor
    property alias properties: popup.properties
    default property alias content: bodyHost.data

    property bool _vibrant: false

    function open() { popup.open(); }
    function close() { popup.close(); }

    implicitWidth: 0
    implicitHeight: 0
    Accessible.ignored: true

    DialogPopup {
        id: popup
        objectName: "timePickerDialogPopup"
        parent: root.T.Overlay.overlay
        implicitWidth: contentItem.implicitWidth + leftPadding + rightPadding
        implicitHeight: contentItem.implicitHeight + topPadding + bottomPadding
        padding: 24
        margins: 0
        T.Overlay.modal: Rectangle {
            color: ColorScheme.applyAlpha(Theme.colors.scrim, Appearance.timePicker.scrimOpacity)
        }
        background: SearchSurface {
            radius: root.shape
            baseColor: root.containerColor
            tonalElevation: 0
            shadowElevation: Appearance.elevation.level3
        }
        contentItem: Column {
            spacing: 20

            Loader {
                id: titleLoader
                active: !root._vibrant && root.title !== null
                visible: active
                sourceComponent: root.title
            }

            Column { id: bodyHost }

            Item {
                width: Math.max(bodyHost.implicitWidth, (toggleLoader.width + 16 + btnsRow.width))
                height: Math.max(toggleLoader.height, btnsRow.height, 40)

                Loader {
                    id: toggleLoader
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    active: root.modeToggleButton !== null
                    visible: active
                    sourceComponent: root.modeToggleButton
                }

                Row {
                    id: btnsRow
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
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
}
