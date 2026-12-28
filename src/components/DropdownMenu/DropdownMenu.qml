pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as T
import MD3E.Theme

Item {
    id: root

    required property bool expanded
    property var onDismissRequest: null
    property point offset: Qt.point(0, 0)
    property real shape: MenuDefaults.shape
    property color containerColor: MenuDefaults.containerColor
    property real tonalElevation: MenuDefaults.tonalElevation
    property real shadowElevation: MenuDefaults.shadowElevation
    property QtObject properties: QtObject {
        property bool dismissOnBackPress: true
        property bool dismissOnClickOutside: true
    }
    default property alias content: col.data

    readonly property bool _rtl: LayoutMirroring.enabled

    implicitWidth: 0
    implicitHeight: 0
    Accessible.ignored: true

    function _syncChildrenWidth() {
        for (let i = 0; i < col.children.length; ++i) {
            const ch = col.children[i];
            if (ch && ch instanceof Item)
                ch.width = Qt.binding(() => col.width);
        }
    }

    T.Popup {
        id: popup
        objectName: "dropdownMenuPopup"
        parent: root.T.Overlay.overlay
        visible: root.expanded && !!root.Window.window
        modal: true
        dim: false
        focus: true
        padding: 0
        margins: 8

        readonly property Item anchorItem: root.parent instanceof Item ? root.parent : root
        readonly property point anchorPos: anchorItem && parent && visible
            ? anchorItem.mapToItem(parent, 0, 0) : Qt.point(0, 0)
        readonly property real menuW: Math.min(280, Math.max(112, col.implicitWidth))
        readonly property real maxH: parent ? Math.max(96, parent.height - 96) : 400
        readonly property real menuH: Math.min(maxH, col.implicitHeight + 16)

        width: menuW
        height: menuH
        x: {
            if (!parent) return 0;
            const raw = root._rtl
                ? (anchorPos.x + (anchorItem?.width ?? 0) - width - root.offset.x)
                : (anchorPos.x + root.offset.x);
            return Math.max(8, Math.min(parent.width - width - 8, Math.round(raw)));
        }
        y: {
            if (!parent) return 0;
            const below = anchorPos.y + (anchorItem?.height ?? 0) + root.offset.y;
            if (below + height <= parent.height - 48) return Math.max(48, Math.round(below));
            const above = anchorPos.y - height - root.offset.y;
            return Math.max(48, Math.min(parent.height - height - 48, Math.round(above)));
        }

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
                property: "scale"; from: 0.8; to: 1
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
            if (root.expanded && typeof root.onDismissRequest === "function")
                root.onDismissRequest();
        }

        background: SearchSurface {
            objectName: "dropdownMenuSurface"
            radius: root.shape
            baseColor: root.containerColor
            tonalElevation: root.tonalElevation
            shadowElevation: root.shadowElevation
        }

        contentItem: Flickable {
            id: viewport
            clip: true
            contentWidth: width
            contentHeight: col.implicitHeight + 16
            interactive: contentHeight > height
            boundsBehavior: Flickable.StopAtBounds

            Column {
                id: col
                y: 8
                width: popup.width
                spacing: 0
                onChildrenChanged: root._syncChildrenWidth()
                Component.onCompleted: root._syncChildrenWidth()
                Keys.onPressed: event => {
                    if (event.key !== Qt.Key_Up && event.key !== Qt.Key_Down) return;
                    const items = Array.from(col.children).filter(c => c && c._isMenuItem && c.visible && c.enabled);
                    if (items.length < 2) return;
                    const cur = items.findIndex(it => it.activeFocus);
                    const fwd = event.key === Qt.Key_Down;
                    const next = cur < 0 ? items[fwd ? 0 : items.length - 1]
                        : items[(cur + (fwd ? 1 : -1) + items.length) % items.length];
                    next.forceActiveFocus(fwd ? Qt.TabFocusReason : Qt.BacktabFocusReason);
                    const y = next.mapToItem(viewport.contentItem, 0, 0).y;
                    viewport.contentY = Math.min(y, Math.max(viewport.contentY, y + next.height - viewport.height));
                    event.accepted = true;
                }
            }
        }
    }
}
