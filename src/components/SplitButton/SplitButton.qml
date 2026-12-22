import QtQuick
import QtQuick.Layouts
import MD3E.Theme

Item {
    id: root

    required property string text
    required property string menuText
    required property var items
    property string iconName: ""
    property bool iconOnly: false
    property string variant: "filled"
    property string size: "small"
    property real spacing: Appearance.splitButton.spacing
    property string menuVariant: "standard"
    property string selectionMode: "action"
    property alias containerColor: leading.containerColor
    property alias contentColor: leading.contentColor
    property alias outlineColor: leading.outlineColor
    property alias stateLayerColor: leading.stateLayerColor
    property alias rippleColor: leading.rippleColor
    property alias focusIndicatorColor: leading.focusIndicatorColor
    property alias shadowColor: leading.shadowColor
    readonly property bool expanded: menu.visible
    readonly property var selectedPaths: menu.selectedPaths
    readonly property bool rtl: LayoutMirroring.enabled || Qt.application.layoutDirection === Qt.RightToLeft
    readonly property var sizeToken: Object.prototype.hasOwnProperty.call(Appearance.splitButton.sizes, size)
        ? Appearance.splitButton.sizes[size] : null
    readonly property bool valid: Number.isFinite(spacing) && spacing >= 0 && !!sizeToken && leading.valid && !leading.isText && trailing.valid
        && (!iconOnly || leading.showIcon) && menu.valid
    signal clicked()
    signal triggered(var path)

    function open() { if (valid && enabled && visible) menu.open(); }
    function close() { menu.close(); }

    visible: valid
    implicitWidth: valid ? Math.ceil(leading.implicitWidth) + root.spacing + trailing.width : 0
    implicitHeight: valid ? Math.max(leading.implicitHeight, trailing.implicitHeight) : 0
    Layout.minimumWidth: implicitWidth
    Layout.minimumHeight: implicitHeight

    component Segment: Button {
        _minimumWidth: Appearance.button.minimumTarget
        id: segment
        required property bool primary
        readonly property bool openSegment: !primary && root.expanded
        readonly property real outer: background.height / 2
        readonly property real inner: openSegment ? outer : !root.sizeToken ? 0
            : enabled && (hovered || visualFocus || down) ? root.sizeToken.active : root.sizeToken.inner
        size: root.size
        variant: root.variant
        enabled: root.valid
        LayoutMirroring.enabled: root.rtl
        LayoutMirroring.childrenInherit: true
        anchors.verticalCenter: parent.verticalCenter
        z: visualFocus ? 1 : 0
        _surface.leftCorner: primary !== root.rtl ? outer : inner
        _surface.rightCorner: primary !== root.rtl ? inner : outer
        _surface.active: openSegment

        Tooltip {
            objectName: "splitTooltip"
            target: segment._iconOnly && !root.expanded ? segment : null
            text: segment.text
            gap: Appearance.tooltip.gap + segment._surface.focusOutset - segment.topInset
        }
    }

    Segment {
        id: leading
        objectName: "splitLeading"
        primary: true
        text: root.text
        iconName: root.iconName
        _iconOnly: root.iconOnly
        readonly property real endPadding: root.sizeToken ? root.sizeToken.endPadding : 0
        leftPadding: root.rtl ? endPadding : contentPadding
        rightPadding: root.rtl ? contentPadding : endPadding
        width: Math.max(implicitWidth, root.width - trailing.width - root.spacing)
        x: root.rtl ? trailing.width + root.spacing : 0
        onClicked: root.clicked()
    }

    Segment {
        id: trailing
        objectName: "splitTrailing"
        primary: false
        text: root.menuText
        iconName: "expand_more"
        _iconOnly: true
        iconSize: root.sizeToken ? root.sizeToken.arrow : -1
        width: Math.max(Appearance.button.minimumTarget, root.sizeToken ? root.sizeToken.width : 0)
        x: root.rtl ? 0 : leading.width + root.spacing
        readonly property real shift: root.sizeToken ? (root.rtl ? 1 : -1) * root.sizeToken.shift * (1 - progress) : 0
        leftPadding: Math.max(0, 2 * shift)
        rightPadding: Math.max(0, -2 * shift)
        property real progress: openSegment ? 1 : 0
        _iconRotation: (root.rtl ? -180 : 180) * progress
        Behavior on progress {
            NumberAnimation {
                duration: Appearance.splitButton.rotationDuration
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Appearance.splitButton.rotationCurve
            }
        }
        containerColor: root.containerColor
        contentColor: root.contentColor
        outlineColor: root.outlineColor
        stateLayerColor: root.stateLayerColor
        rippleColor: root.rippleColor
        focusIndicatorColor: root.focusIndicatorColor
        shadowColor: root.shadowColor
        Accessible.description: root.expanded ? qsTr("Expanded") : qsTr("Collapsed")
        onClicked: root.expanded ? root.close() : root.open()
        Keys.onDownPressed: root.open()
        Keys.onUpPressed: root.open()
    }

    Menu {
        id: menu
        objectName: "splitMenu"
        target: trailing
        Accessible.name: root.menuText
        _anchor: trailing.background
        focusIndicatorColor: root.focusIndicatorColor
        variant: root.menuVariant
        selectionMode: root.selectionMode
        items: root.items
        onTriggered: path => root.triggered(path)
    }
}
