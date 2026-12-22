import QtQuick
import MD3E.Theme

Item {
    id: root
    property Component headline
    property Component navigationIcon
    property Component content
    property Component actions
    property real sheetWidth: _spec.width
    property bool detached: false
    property bool showDivider: true
    property real shape: detached || _modal ? _spec.corner : 0
    property color containerColor: _modal ? _spec.modalColor : _spec.standardColor
    property color contentColor: _spec.contentColor
    property color headlineColor: _spec.headlineColor
    property color iconColor: _spec.iconColor
    property color dividerColor: _spec.dividerColor
    property real tonalElevation: 0
    signal dismissRequest()

    readonly property QtObject _spec: Appearance.sideSheet
    property SheetState _controller
    property bool _backEnabled
    property Item _layer: root
    readonly property Item _panel: panel
    readonly property bool _modal: _layer !== root
    readonly property bool _rtl: LayoutMirroring.enabled
    Binding { target: root._controller; property: "_host"; value: viewport }
    Connections {
        target: root._controller
        function on_Dismissed() { root.dismissRequest(); }
    }
    Item {
        id: viewport
        parent: root._layer
        anchors.fill: parent
        clip: true
        LayoutMirroring.enabled: root._rtl
        LayoutMirroring.childrenInherit: true
        readonly property bool horizontal: true
        // Measure against the host, not the standard sheet's animated layout width.
        readonly property real room: root._modal ? width : root.parent ? root.parent.width : 0
        readonly property real margin: root.detached ? Math.min(root._spec.margin, room / 2, height / 2) : 0
        readonly property real surfaceWidth: Math.max(0, Math.min(root.sheetWidth, root._spec.maxWidth, room - 2 * margin))
        readonly property real maximum: surfaceWidth + 2 * margin
        readonly property real span: maximum
        SheetSurface {
            id: panel
            objectName: "sideSheetPanel"
            owner: root
            bodyScroll: scroll
            width: viewport.surfaceWidth
            height: Math.max(0, viewport.height - 2 * viewport.margin)
            y: viewport.margin
            readonly property real inset: viewport.maximum > 0 ? viewport.margin * extent / viewport.maximum : 0
            x: root._rtl ? extent - width - inset : viewport.width - extent + inset
            readonly property real corner: Math.max(0, Math.min(root.shape, width / 2, height / 2))
            topLeftRadius: root.detached || !root._rtl ? corner : 0
            topRightRadius: root.detached || root._rtl ? corner : 0
            bottomLeftRadius: topLeftRadius
            bottomRightRadius: topRightRadius
            Accessible.role: Accessible.Dialog
            Accessible.name: root.Accessible.name || (title.item instanceof Text ? title.item.text : qsTr("侧边面板"))
            readonly property real pad: root._spec.padding
            readonly property real header: Math.min(height, Math.max(root._spec.headerHeight, nav.height, closeButton.height))
            readonly property real footer: !root.actions ? 0 : Math.min(Math.max(0, height - header),
                Math.max(root._spec.actionsHeight, buttons.height + root._spec.actionsBottom - root._spec.actionsTop))
            function startX(offset, itemWidth) { return root._rtl ? width - offset - itemWidth : offset; }
            Loader {
                id: nav
                objectName: "sideSheetNavigation"
                readonly property real edge: root._spec.navigationPadding - (width - root._spec.iconSize) / 2
                x: panel.startX(edge, width)
                y: (panel.header - height) / 2
                active: !!root.navigationIcon && panel.width >= Appearance.iconButton.minimumTarget + closeButton.width + 2 * root._spec.navigationPadding
                sourceComponent: root.navigationIcon
                onLoaded: if (item instanceof IconButton) item.contentColor = Qt.binding(() => root.iconColor)
            }
            AppBarLabel {
                id: title
                objectName: "sideSheetHeadline"
                sourceComponent: root.headline
                readonly property real leading: nav.item ? root._spec.navigationPadding + root._spec.iconSize + root._spec.gap : panel.pad
                readonly property real trailing: panel.pad + root._spec.iconSize + root._spec.gap
                width: Math.max(0, panel.width - leading - trailing)
                x: panel.startX(leading, width)
                y: (panel.header - height) / 2
                style: root._spec.headline
                lineHeight: root._spec.headlineLineHeight
                ink: root.headlineColor
                centered: false
                multiline: false
                headline: true
            }
            IconButton {
                id: closeButton
                objectName: "sideSheetClose"
                readonly property real edge: Math.max(0, Math.min(panel.pad - (width - root._spec.iconSize) / 2, panel.width - width))
                x: root._rtl ? edge : panel.width - width - edge
                y: (panel.header - height) / 2
                variant: "standard"
                iconName: "close"
                text: qsTr("关闭")
                contentColor: root.iconColor
                onClicked: panel.controller._request(SheetState.Hidden, true)
            }
            SheetScroll {
                id: scroll
                objectName: "sideSheetScroll"
                owner: root
                panel: root._panel
                visible: height > 0
                horizontalPadding: panel.pad
                y: panel.header
                width: parent.width
                height: Math.max(0, panel.height - y - panel.footer)
            }
            Divider {
                objectName: "sideSheetActionDivider"
                visible: root.showDivider && panel.footer > 0
                width: parent.width
                y: panel.height - panel.footer
                color: root.dividerColor
            }
            Loader {
                id: buttons
                objectName: "sideSheetActions"
                sourceComponent: root.actions
                visible: panel.footer >= height
                x: panel.startX(panel.pad, width)
                y: panel.height - (panel.footer + height + root._spec.actionsBottom - root._spec.actionsTop) / 2
            }
            Divider {
                objectName: "sideSheetEdge"
                visible: root.showDivider && !root._modal && !root.detached
                orientation: Qt.Vertical
                x: root._rtl ? panel.width - width : 0
                height: parent.height
                color: root.dividerColor
            }
        }
    }
}
