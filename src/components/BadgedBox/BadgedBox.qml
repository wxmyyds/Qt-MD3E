pragma ComponentBehavior: Bound
import QtQuick

Item {
    id: root

    required property Component badge
    default property alias content: anchorHost.data

    readonly property bool _rtl: LayoutMirroring.enabled
    readonly property bool _isDot: badgeLoader.item ? (badgeLoader.item.height <= 8 && badgeLoader.item.width <= 8) : true

    implicitWidth: anchorHost.childrenRect.width
    implicitHeight: anchorHost.childrenRect.height
    LayoutMirroring.childrenInherit: true

    Item {
        id: anchorHost
        width: root.width
        height: root.height
    }

    Loader {
        id: badgeLoader
        objectName: "badgedBoxBadge"
        sourceComponent: root.badge
        readonly property real hOffset: root._isDot ? -6 : -12
        readonly property real vOffset: root._isDot ? 0 : -14
        x: root._rtl ? (-hOffset - width) : (anchorHost.width + hOffset)
        y: root._isDot ? 0 : (vOffset + height > 0 ? -height / 2 : 14 - height)
    }
}
