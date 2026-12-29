pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import MD3E.Theme

Item {
    id: root

    required property bool expanded
    required property var onDismissRequest
    property var properties: MenuDefaults.defaultMenuProperties
    default property alias content: column.data

    property DropdownMenuPopupPositionProvider _provider
    property Component _surface
    property QtObject _scrollState
    readonly property real _range: Math.max(0, viewport.contentHeight - viewport.height)
    readonly property bool _moving: viewport.moving
    readonly property bool _rtl: LayoutMirroring.enabled
    readonly property real _padding: _surface ? Appearance.menu.verticalPadding : 0
    readonly property Item _parentMenu: {
        for (let item = parent; item; item = item.parent) {
            if (item._menuOwner) return item._menuOwner;
        }
        return null;
    }
    Accessible.ignored: true

    function _items() {
        const items = [];
        function visit(node) {
            if (!node.visible || !node.enabled) return;
            if (node._isMenuItem) {
                items.push(node);
                return;
            }
            for (const child of node.children) visit(child);
        }
        visit(column);
        return items;
    }

    function _fullyVisible(item) {
        const y = item.mapToItem(viewport.contentItem, 0, 0).y - viewport.contentY;
        return item.height > 0 && y >= 0 && y + item.height <= viewport.height;
    }

    function _focusVisibleItem() {
        const first = _items().find(item => _fullyVisible(item));
        // A FocusScope can restore its previous child. Focus the viewport itself
        // when no action fits, so Enter cannot invoke a clipped or disabled row.
        (first ?? viewport).forceActiveFocus(Qt.PopupFocusReason);
    }

    function _syncScrollFocus() {
        if (!expanded || !popup.focus || !panel.activeFocus) return;
        // Keep an existing visible focus. While flicking, release a clipped row
        // immediately but wait for the view to settle before picking another.
        for (let item = root.Window.window?.activeFocusItem; item && item !== viewport; item = item.parent) {
            if (!item._isMenuItem) continue;
            if (_fullyVisible(item)) return;
            viewport.forceActiveFocus(Qt.PopupFocusReason);
            break;
        }
        if (viewport.activeFocus && !viewport.moving) _focusVisibleItem();
    }

    function _focus(item, reason) {
        item.forceActiveFocus(reason);
        const y = item.mapToItem(viewport.contentItem, 0, 0).y;
        const value = Math.min(y, Math.max(viewport.contentY, y + item.height - viewport.height));
        viewport.contentY = Math.max(0, Math.min(_range, value));
    }

    function _navigate(event) {
        if (event.key === Qt.Key_Escape || event.key === Qt.Key_Back) {
            if (properties?.dismissOnBackPress ?? true) onDismissRequest();
            event.accepted = true;
            return;
        }
        const forward = event.key === Qt.Key_Down || event.key === Qt.Key_Tab;
        const back = event.key === Qt.Key_Up || event.key === Qt.Key_Backtab;
        const initial = event.text.toLocaleLowerCase();
        if (!forward && !back && event.key !== Qt.Key_Home && event.key !== Qt.Key_End
            && (!initial.trim() || event.modifiers & (Qt.ControlModifier | Qt.AltModifier | Qt.MetaModifier))) return;
        const items = _items();
        if (!items.length) return;
        const current = items.findIndex(item => item.activeFocus);
        let next;
        if (forward) next = (current + 1) % items.length;
        else if (back) next = (current <= 0 ? items.length : current) - 1;
        else if (event.key === Qt.Key_Home) next = 0;
        else if (event.key === Qt.Key_End) next = items.length - 1;
        else {
            for (let step = 1; step <= items.length; ++step) {
                const candidate = (current + step) % items.length;
                const label = items[candidate]._input.Accessible.name;
                if (label.toLocaleLowerCase().startsWith(initial)) {
                    next = candidate;
                    break;
                }
            }
            if (next === undefined) return;
        }
        _focus(items[next], back ? Qt.BacktabFocusReason : Qt.TabFocusReason);
        event.accepted = true;
    }

    function _restoreScroll() {
        if (popup.visible && !viewport.moving)
            viewport.contentY = Math.max(0, Math.min(_range, _scrollState?.value ?? 0));
    }

    Connections {
        target: root._scrollState
        function onValueChanged() { root._restoreScroll(); }
    }

    // Observe rather than auto-close: only the host may change expanded. Keep the
    // handler on this item until the popup actually has a window overlay.
    PointHandler {
        parent: popup.visible ? popup.parent : root
        target: null
        acceptedButtons: Qt.AllButtons
        enabled: popup.visible && root.expanded && (root.properties?.dismissOnClickOutside ?? true)
        onActiveChanged: {
            if (!active) return;
            const hit = parent.childAt(point.position.x, point.position.y);
            for (let menu = hit?.contentItem?._menuOwner; menu; menu = menu._parentMenu) {
                if (menu === root) return;
            }
            root.onDismissRequest();
        }
    }

    T.Popup {
        id: popup
        objectName: root._surface ? "dropdownMenuPopup" : "dropdownMenuExpressivePopup"
        parent: root.T.Overlay.overlay
        visible: root.expanded && !!root.Window.window
        modal: !root._parentMenu && (root.properties?.focusable ?? true)
        dim: false
        focus: root.properties?.focusable ?? true
        padding: 0
        margins: 0
        closePolicy: T.Popup.NoAutoClose

        // Intrinsic measurement travels upwards; the layout assigns the final width downwards.
        width: Math.min(Math.max(0, (parent?.width ?? 0) - 2 * root._provider._horizontalMargin), Math.ceil(column.implicitWidth))
        height: Math.min(viewport.contentHeight, Math.max(0, (parent?.height ?? 0) - 2 * Appearance.menu.verticalMargin))
        readonly property point location: {
            const anchor = root.parent;
            if (!anchor || !parent || !visible || !root._provider) return Qt.point(0, 0);
            // mapToItem alone does not subscribe to geometry changes in the anchor chain.
            for (let item = anchor; item; item = item.parent) {
                void item.x; void item.y; void item.scale; void item.rotation;
            }
            const bounds = anchor.mapToItem(parent, 0, 0, anchor.width, anchor.height);
            return root._provider.calculatePosition(bounds, Qt.size(parent.width, parent.height),
                root._rtl ? Qt.RightToLeft : Qt.LeftToRight, Qt.size(width, height));
        }
        x: location.x
        y: location.y

        property real zoom: Appearance.menu.closedScale
        enter: Transition {
            MenuScale { to: 1 }
            MenuOpacity { to: 1 }
        }
        exit: Transition {
            MenuScale { to: Appearance.menu.closedScale }
            MenuOpacity { to: 0 }
        }
        opacity: 0
        onAboutToHide: viewport.cancelFlick()
        onVisibleChanged: {
            if (!visible) return;
            root._restoreScroll();
            if (focus) root._focusVisibleItem();
        }

        contentItem: FocusScope {
            id: panel
            readonly property Item _menuOwner: root
            readonly property Flickable _menuViewport: viewport
            objectName: "menuPanel"
            Accessible.role: Accessible.PopupMenu
            LayoutMirroring.enabled: root._rtl
            LayoutMirroring.childrenInherit: true
            Keys.onPressed: event => root._navigate(event)
            transform: Scale {
                origin.x: panel.width * root._provider.transformOrigin.x
                origin.y: panel.height * root._provider.transformOrigin.y
                xScale: popup.zoom
                yScale: popup.zoom
            }
            Loader {
                anchors.fill: parent
                sourceComponent: root._surface
            }
            Flickable {
                id: viewport
                objectName: "menuViewport"
                anchors.fill: parent
                clip: interactive
                contentWidth: width
                contentHeight: column.implicitHeight + 2 * root._padding
                interactive: contentHeight > height
                boundsBehavior: Flickable.StopAtBounds
                onHeightChanged: root._syncScrollFocus()
                // A keyboard jump can end a wheel gesture before contentY has
                // reached its new value. Only resume focus parked on the viewport.
                onMovementEnded: if (activeFocus) root._syncScrollFocus()
                onContentYChanged: {
                    if (root._scrollState && popup.visible && root._scrollState.value !== contentY)
                        root._scrollState.value = contentY;
                    root._syncScrollFocus();
                }
                T.ScrollBar.vertical: T.ScrollBar {
                    objectName: "menuScrollBar"
                    policy: T.ScrollBar.AlwaysOn
                    visible: viewport.interactive
                    implicitWidth: Appearance.menu.scrollWidth
                    topPadding: Appearance.menu.verticalPadding
                    bottomPadding: topPadding
                    minimumSize: Math.min(1, Appearance.menu.iconSize / Math.max(1, availableHeight))
                    contentItem: Rectangle {
                        radius: width / 2
                        color: Appearance.menu.scrollColor
                    }
                }
                ColumnLayout {
                    id: column
                    y: root._padding
                    width: viewport.width
                    spacing: 0
                }
            }
        }
    }

    component MenuScale: NumberAnimation {
        target: popup
        property: "zoom"
        duration: Appearance.menu.motion.duration
        easing.type: Easing.BezierSpline
        easing.bezierCurve: Appearance.menu.motion.curve
    }
    component MenuOpacity: NumberAnimation {
        target: popup
        property: "opacity"
        duration: Appearance.menu.effectsMotion.duration
        easing.type: Easing.BezierSpline
        easing.bezierCurve: Appearance.menu.effectsMotion.curve
    }
}
