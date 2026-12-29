pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts

Item {
    id: root

    required property Component leadingButton
    required property Component trailingButton
    property real spacing: SplitButtonDefaults.spacing

    readonly property bool _rtl: LayoutMirroring.enabled
    readonly property real _leadW: leadSlot.item ? Math.ceil(leadSlot.item.implicitWidth) : 0
    readonly property real _trailW: trailSlot.item ? Math.ceil(trailSlot.item.implicitWidth) : 0
    readonly property real _leadH: leadSlot.item ? leadSlot.item.implicitHeight : 0
    readonly property real _trailH: trailSlot.item ? trailSlot.item.implicitHeight : 0

    implicitWidth: _leadW + (leadSlot.item && trailSlot.item ? spacing : 0) + _trailW
    implicitHeight: Math.max(_leadH, _trailH)
    Layout.minimumWidth: implicitWidth
    Layout.minimumHeight: implicitHeight
    LayoutMirroring.childrenInherit: true

    Loader {
        id: leadSlot
        objectName: "splitLeadingSlot"
        sourceComponent: root.leadingButton
        readonly property real allocatedWidth: Math.max(root._leadW, root.width - root._trailW - root.spacing)
        x: root._rtl ? root.width - width : 0
        width: allocatedWidth
        anchors.verticalCenter: parent.verticalCenter
        z: item && item.visualFocus ? 1 : 0
        onLoaded: {
            if (item) item.width = Qt.binding(() => leadSlot.allocatedWidth);
        }
    }

    Loader {
        id: trailSlot
        objectName: "splitTrailingSlot"
        sourceComponent: root.trailingButton
        x: root._rtl ? 0 : leadSlot.width + root.spacing
        width: root._trailW
        anchors.verticalCenter: parent.verticalCenter
        z: item && item.visualFocus ? 1 : 0
    }
}
