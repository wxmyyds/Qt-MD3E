pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as T
import MD3E.Theme

Item {
    id: root

    required property bool expanded
    property var onDismissRequest: null
    property int anchorPosition: MenuAnchorPosition.Below
    property point offset: Qt.point(0, 4)
    property QtObject properties: QtObject {
        property bool dismissOnBackPress: true
        property bool dismissOnClickOutside: true
    }
    default property alias content: groupsCol.data

    readonly property bool _rtl: LayoutMirroring.enabled

    implicitWidth: 0
    implicitHeight: 0
    Accessible.ignored: true

    function _syncGroupWidths() {
        for (let i = 0; i < groupsCol.children.length; ++i) {
            const g = groupsCol.children[i];
            if (g && g instanceof Item)
                g.width = Qt.binding(() => groupsCol.width);
        }
    }

    T.Popup {
        id: popup
        objectName: "dropdownMenuExpressivePopup"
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
        readonly property real menuW: Math.min(280, Math.max(112, groupsCol.implicitWidth))
        readonly property real maxH: parent ? Math.max(96, parent.height - 96) : 400
        readonly property real menuH: Math.min(maxH, groupsCol.implicitHeight)

        width: menuW
        height: menuH
        x: {
            if (!parent) return 0;
            let raw = root._rtl
                ? (anchorPos.x + (anchorItem?.width ?? 0) - width - root.offset.x)
                : (anchorPos.x + root.offset.x);
            if (root.anchorPosition === MenuAnchorPosition.Left)
                raw = anchorPos.x - width - root.offset.x;
            else if (root.anchorPosition === MenuAnchorPosition.Right)
                raw = anchorPos.x + (anchorItem?.width ?? 0) + root.offset.x;
            return Math.max(8, Math.min(parent.width - width - 8, Math.round(raw)));
        }
        y: {
            if (!parent) return 0;
            const preferAbove = root.anchorPosition === MenuAnchorPosition.Above;
            const below = anchorPos.y + (anchorItem?.height ?? 0) + root.offset.y;
            const above = anchorPos.y - height - root.offset.y;
            const chosen = preferAbove
                ? (above >= 48 ? above : below)
                : (below + height <= parent.height - 48 ? below : above);
            return Math.max(48, Math.min(parent.height - height - 48, Math.round(chosen)));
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

        background: Item {}
        contentItem: Flickable {
            clip: interactive
            id: viewport
            contentWidth: width
            contentHeight: groupsCol.implicitHeight
            interactive: contentHeight > height
            boundsBehavior: Flickable.StopAtBounds

            Column {
                id: groupsCol
                width: popup.width
                spacing: Appearance.menu.groupSpacing
                onChildrenChanged: root._syncGroupWidths()
                Component.onCompleted: root._syncGroupWidths()
                Keys.onPressed: event => {
                    if (event.key !== Qt.Key_Up && event.key !== Qt.Key_Down) return;
                    const items = [];
                    function collect(node) {
                        if (!node || !node.visible) return;
                        if (node._isMenuItem && node.enabled) { items.push(node); return; }
                        if (node.children) for (let i = 0; i < node.children.length; ++i) collect(node.children[i]);
                    }
                    collect(groupsCol);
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
