import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import MD3E.Color
import MD3E.Theme

NavigationGroup {
    id: root
    default property alias destinations: declaredHost.data
    _style: Appearance.navigationRail
    property bool expanded: false
    property bool modal: false
    property bool hideOnCollapse: false
    property bool narrow: false
    property bool centered: false
    property bool showMenu: true
    property bool dividerVisible: false
    property bool fullWidthIndicator: false
    property real expandedWidth: spec.expandedWidth
    property string fabIconName: ""
    property string fabText: ""
    property color modalColor: spec.modalColor
    property color scrimColor: spec.scrimColor
    signal fabClicked()

    declaredItems: Array.from(declaredHost.children).filter(it => it instanceof NavigationRailItem)
    generatedItems: collect(generator)
    readonly property int primaryCount: navItems.filter(it => !it.expandedOnly).length
    readonly property bool hasFab: fabIconName.trim().length > 0 && fabText.trim().length > 0
    _configurationValid: validSource && primaryCount >= spec.minimumItems && primaryCount <= spec.maximumItems
        && Number.isFinite(textScale) && textScale > 0 && Number.isFinite(expandedWidth)
        && (!hasModelItems || items.every(it => (it.expandedOnly === undefined || typeof it.expandedOnly === "boolean")
            && (it.section === undefined || typeof it.section === "string")))
        && navItems.every(it => it.valid)

    readonly property real collapsedWidth: narrow ? spec.narrowWidth : spec.collapsedWidth
    readonly property real openWidth: Math.max(spec.minimumWidth, Math.min(spec.maximumWidth, expandedWidth))
    readonly property real closedWidth: hideOnCollapse ? 0 : collapsedWidth
    readonly property real progress: Math.max(0, Math.min(1, motion.position))
    readonly property real panelWidth: closedWidth + (openWidth - closedWidth) * progress
    implicitWidth: valid ? (modal ? closedWidth : panelWidth) : 0
    implicitHeight: valid ? viewport.contentHeight : 0
    Layout.fillHeight: true
    readonly property QtObject motion: QtObject {
        property real position: root.expanded ? 1 : 0
        Behavior on position {
            enabled: root._ready && root.visible
            NumberAnimation {
                duration: root.spec.expansionMotion.duration
                easing.type: root.spec.expansionMotion.type
                easing.bezierCurve: root.spec.expansionMotion.bezierCurve
            }
        }
    }

    function open() { if (valid && enabled) expanded = true; }
    function close() { expanded = false; }
    onActivated: if (modal) close()
    onReselected: if (modal) close()
    onExpandedChanged: {
        if (!expanded && !modal && showMenu && navItems.some(it => it.expandedOnly && it.activeFocus))
            menu.forceActiveFocus(Qt.TabFocusReason);
    }
    readonly property bool needsOverlay: _ready && visible && valid && enabled && modal && !!Window.window
        && (expanded || progress > 0)
    onNeedsOverlayChanged: {
        if (needsOverlay) {
            overlay.opener = Window.window.activeFocusItem;
            overlay.keyboard = overlay.opener instanceof T.Control && overlay.opener.visualFocus;
            overlay.open();
        } else if (overlay.visible) overlay.close();
    }
    readonly property T.Popup overlay: T.Popup {
        id: popup
        objectName: "navigationRailPopup"
        property Item opener
        property bool keyboard: false
        parent: root.T.Overlay.overlay
        width: parent ? parent.width : 0
        height: parent ? parent.height : 0
        padding: 0
        margins: 0
        modal: true
        focus: true
        dim: false
        closePolicy: T.Popup.NoAutoClose
        onOpened: {
            const first = root.focusTargets[0];
            (first || contentItem).forceActiveFocus(keyboard ? Qt.TabFocusReason : Qt.OtherFocusReason);
        }
        onClosed: {
            if (opener && opener.visible && opener.enabled && opener.Window.window === root.Window.window)
                opener.forceActiveFocus(keyboard ? Qt.TabFocusReason : Qt.OtherFocusReason);
            opener = null;
        }
        contentItem: Item {
            Keys.onPressed: event => {
                if (event.key === Qt.Key_Escape || event.key === Qt.Key_Back) {
                    event.accepted = true;
                    root.close();
                }
            }
            Rectangle {
                objectName: "navigationRailScrim"
                anchors.fill: parent
                color: ColorScheme.applyAlpha(root.scrimColor, root.spec.scrimOpacity * root.progress)
                MouseArea {
                    anchors.fill: parent
                    onClicked: mouse => {
                        if (!panel.contains(mapToItem(panel, mouse.x, mouse.y))) root.close();
                    }
                }
            }
        }
    }

    _leadingControls: [menu, fab]
    readonly property real spacing: spec.itemSpacing * (1 - progress)
    readonly property var offsets: {
        let y = 0;
        const positions = [];
        for (const item of navItems) {
            if (item.available) y += item.sectionHeight;
            positions.push(y);
            if (item.available) y += item.height + spacing;
        }
        positions.push(Math.max(0, y - spacing));
        return positions;
    }
    function reveal(item) {
        if (!viewport.interactive) return;
        const pos = item.mapToItem(viewport.contentItem, 0, 0).y;
        viewport.contentY = Math.max(0, Math.min(pos, Math.max(viewport.contentY, pos + item.height - viewport.height)));
    }

    readonly property Rectangle surface: Rectangle {
        id: panel
        objectName: "navigationRailSurface"
        parent: popup.visible ? popup.contentItem : root
        width: popup.visible ? Math.min(popup.width, root.panelWidth) : root.width
        height: parent.height
        x: root.mirrored ? parent.width - width : 0
        visible: root.valid && root.visible && (width > 0 || root.expanded)
        enabled: root.enabled
        clip: true
        color: popup.visible ? root.modalColor : root.containerColor
        readonly property real corner: popup.visible ? root.spec.modalRadius : 0
        topLeftRadius: root.mirrored ? corner : 0
        bottomLeftRadius: topLeftRadius
        topRightRadius: root.mirrored ? 0 : corner
        bottomRightRadius: topRightRadius
        LayoutMirroring.enabled: false
        LayoutMirroring.childrenInherit: true
        Keys.onPressed: event => {
            const targets = root.focusTargets;
            if (!targets.length) return;
            const i = targets.findIndex(it => it.activeFocus);
            const tab = event.key === Qt.Key_Tab || event.key === Qt.Key_Backtab;
            if ((tab && popup.visible) || event.key === Qt.Key_Up || event.key === Qt.Key_Down) {
                event.accepted = true;
                const forward = event.key === Qt.Key_Down || (event.key === Qt.Key_Tab && !(event.modifiers & Qt.ShiftModifier));
                root.navigateFrom(targets[i], forward ? Qt.Key_Down : Qt.Key_Up);
            }
        }
        Flickable {
            id: viewport
            objectName: "navigationRailViewport"
            anchors.fill: parent
            contentWidth: Math.max(root.collapsedWidth, width)
            contentHeight: group.y + group.height + root.spec.verticalVerticalPadding
            boundsBehavior: Flickable.StopAtBounds
            flickableDirection: Flickable.VerticalFlick
            interactive: contentHeight > height
            readonly property real leading: (root.collapsedWidth - root.spec.verticalIndicatorWidth) / 2
                + (root.spec.edgeInset - (root.collapsedWidth - root.spec.verticalIndicatorWidth) / 2) * root.progress
            IconButton {
                id: menu
                objectName: "navigationRailMenu"
                visible: root.showMenu
                text: root.expanded ? qsTr("Collapse navigation rail") : qsTr("Expand navigation rail")
                iconName: root.expanded ? "menu_open" : "menu"
                iconRotation: root.mirrored ? 180 : 0
                variant: "standard"
                readonly property real start: viewport.leading + (root.spec.verticalIndicatorWidth - width) / 2
                x: root.mirrored ? viewport.contentWidth - start - width : start
                y: root.spec.topSpace
                onClicked: root.expanded ? root.close() : root.open()
                onActiveFocusChanged: if (activeFocus) root.reveal(menu)
            }
            ExtendedFloatingActionButton {
                id: fab
                objectName: "navigationRailFab"
                visible: root.hasFab
                embedded: true
                size: "small"
                iconName: root.fabIconName
                text: root.fabText
                expanded: root.expanded
                LayoutMirroring.enabled: root.mirrored
                x: root.mirrored ? viewport.contentWidth - viewport.leading - width : viewport.leading
                y: menu.visible ? menu.y + menu.height + root.spec.headerGap : root.spec.topSpace
                onClicked: root.fabClicked()
                onActiveFocusChanged: if (activeFocus) root.reveal(fab)
            }
            Item {
                id: group
                width: viewport.contentWidth
                height: root.offsets[root.offsets.length - 1]
                readonly property real minimumY: fab.visible ? fab.y + fab.height + root.spec.headerSpace
                    : menu.visible ? menu.y + menu.height + root.spec.headerSpace : root.spec.topSpace
                y: root.centered ? Math.max(minimumY, (viewport.height - height) / 2) : minimumY
                Item {
                    id: declaredHost
                    readonly property Item rail: root
                    anchors.fill: parent
                }
                Item {
                    readonly property Item rail: root
                    anchors.fill: parent
                    Repeater {
                        id: generator
                        model: root.hasModelItems && Array.isArray(root.items) ? root.items : 0
                        delegate: NavigationRailItem {
                            required property int index
                            required property var modelData
                            objectName: "navigationRailItem-" + index
                            text: typeof modelData?.text === "string" ? modelData.text : ""
                            iconName: typeof modelData?.iconName === "string" ? modelData.iconName : ""
                            badge: modelData?.badge
                            enabled: modelData?.enabled !== false
                            accessibleText: modelData?.accessibleText ?? ""
                            expandedOnly: modelData?.expandedOnly === true
                            section: modelData?.section ?? ""
                        }
                    }
                }
            }
        }
        Divider {
            objectName: "navigationRailDivider"
            visible: root.dividerVisible
            orientation: Qt.Vertical
            height: parent.height
            x: root.mirrored ? 0 : parent.width - width
        }
    }
}
