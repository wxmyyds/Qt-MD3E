pragma ComponentBehavior: Bound
import QtQuick
import MD3E.Theme

Item {
    id: root

    property color containerColor: BadgeDefaults.containerColor
    property color contentColor: Appearance.contentColorFor(containerColor)
    property Component content: null
    default property alias contentData: innerHost.data

    readonly property bool _hasSlot: content !== null || innerHost.children.length > 0
    readonly property real _contentW: content !== null ? slotLoader.implicitWidth : innerHost.childrenRect.width

    implicitHeight: _hasSlot ? Appearance.badge.height : Appearance.badge.dotSize
    implicitWidth: _hasSlot
        ? Math.max(Appearance.badge.height, Math.ceil(_contentW) + 2 * Appearance.badge.horizontalPadding)
        : Appearance.badge.dotSize
    Accessible.ignored: true

    function _styleBadgeText(item) {
        if (!(item instanceof Text)) return;
        if (Qt.colorEqual(item.color, "#000000"))
            item.color = Qt.binding(() => root.contentColor);
        item.font.family = Qt.binding(() => Appearance.badge.typography.family);
        item.font.pixelSize = Qt.binding(() => Appearance.badge.typography.pixelSize);
        item.font.weight = Qt.binding(() => Appearance.badge.typography.weight);
        item.font.letterSpacing = Qt.binding(() => Appearance.badge.typography.letterSpacing);
        item.horizontalAlignment = Text.AlignHCenter;
        item.verticalAlignment = Text.AlignVCenter;
        item.Accessible.ignored = true;
    }

    Rectangle {
        objectName: "badgeSurface"
        anchors.fill: parent
        radius: height / 2
        color: root.containerColor
        antialiasing: true

        Loader {
            id: slotLoader
            anchors.centerIn: parent
            active: root.content !== null
            visible: active
            sourceComponent: root.content
            readonly property color contentColor: root.contentColor
            onLoaded: root._styleBadgeText(item)
        }

        Item {
            id: innerHost
            anchors.centerIn: parent
            implicitWidth: childrenRect.width
            implicitHeight: childrenRect.height
            onChildrenChanged: {
                for (let i = 0; i < children.length; ++i)
                    root._styleBadgeText(children[i]);
            }
        }
    }
}
