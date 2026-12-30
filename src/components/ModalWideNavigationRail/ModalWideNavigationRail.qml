pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import MD3E.Theme

Item {
    id: root

    property WideNavigationRailState state: WideNavigationRailState {}
    property bool hideOnCollapse: false
    property var collapsedShape: WideNavigationRailDefaults.containerShape
    property var expandedShape: WideNavigationRailDefaults.modalContainerShape
    property WideNavigationRailColors colors: WideNavigationRailDefaults.colors()
    property Component header: null
    property real expandedHeaderTopPadding: 0
    property rect windowInsets: WideNavigationRailDefaults.windowInsets
    property int arrangement: WideNavigationRailDefaults.arrangement
    property ModalWideNavigationRailProperties expandedProperties: ModalWideNavigationRailProperties {}
    property var contentPadding: WideNavigationRailDefaults.contentPadding
    default property list<QtObject> childrenData

    readonly property bool _rtl: LayoutMirroring.enabled
    readonly property bool _modalOpen: state && (state.targetValue === WideNavigationRailValue.Expanded
        || state.currentValue === WideNavigationRailValue.Expanded || state.isAnimating)

    implicitWidth: hideOnCollapse ? 0 : 96
    implicitHeight: inlineRail.implicitHeight
    Layout.fillHeight: true
    Layout.preferredWidth: implicitWidth

    WideNavigationRailPanel {
        id: inlineRail
        objectName: "modalWideRailInline"
        visible: !root.hideOnCollapse
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        width: 96
        railState: WideNavigationRailState { initialValue: WideNavigationRailValue.Collapsed }
        shape: root.collapsedShape
        colors: root.colors
        header: !modalPopup.visible ? root.header : null
        windowInsets: root.windowInsets
        arrangement: root.arrangement
        contentPadding: root.contentPadding
    }

    T.Popup {
        id: modalPopup
        objectName: "modalWideRailPopup"
        parent: root.T.Overlay.overlay
        visible: root._modalOpen
        modal: true
        dim: true
        focus: true
        padding: 0
        margins: 0
        x: root._rtl && parent ? parent.width - width : 0
        y: 0
        width: modalRail.implicitWidth
        height: parent ? parent.height : root.height
        closePolicy: {
            let p = T.Popup.NoAutoClose;
            if (root.expandedProperties?.shouldDismissOnBackPress ?? true) p |= T.Popup.CloseOnEscape;
            if (root.expandedProperties?.shouldDismissOnClickOutside ?? true) p |= T.Popup.CloseOnPressOutside;
            return p;
        }
        property Item opener
        property int openerReason: Qt.OtherFocusReason
        onAboutToShow: {
            opener = root.Window.window.activeFocusItem;
            openerReason = opener instanceof T.Control ? opener.focusReason : Qt.OtherFocusReason;
        }
        onVisibleChanged: Qt.callLater(root._reparentItems)
        onClosed: {
            const item = opener;
            opener = null;
            if (root.state && root.state.targetValue === WideNavigationRailValue.Expanded)
                root.state.collapse();

            // Qt 6.8 restores local focus but not the enclosing focus scopes.
            // Never take focus back from a new owner (e.g. another popup).
            const win = root.Window.window;
            if (!win || !item || !item.visible || !item.enabled || item.Window.window !== win) return;
            if (win.activeFocusItem === win.contentItem)
                item.forceActiveFocus(openerReason);
            if (item.activeFocus && item instanceof T.Control)
                item.focusReason = openerReason;
        }
        T.Overlay.modal: Rectangle {
            objectName: "modalWideRailScrim"
            color: root.colors.modalScrimColor
            opacity: root.state ? root.state._progress : 0
        }
        background: Item {}
        contentItem: WideNavigationRailPanel {
            id: modalRail
            objectName: "modalWideRailSheet"
            _isModalSurface: true
            _headerTopExtra: root.expandedHeaderTopPadding
            railState: root.state
            shape: root.expandedShape
            colors: root.colors
            header: root.header
            windowInsets: root.windowInsets
            arrangement: root.arrangement
            contentPadding: root.contentPadding
        }
    }

    onChildrenDataChanged: Qt.callLater(_reparentItems)
    Component.onCompleted: Qt.callLater(_reparentItems)

    function _reparentItems() {
        const destHost = (modalPopup.visible ? modalRail : inlineRail)._itemsHost;
        if (!destHost) return;
        for (let i = 0; i < childrenData.length; ++i) {
            const obj = childrenData[i];
            if (obj instanceof Item)
                obj.parent = destHost;
        }
    }
}
