pragma ComponentBehavior: Bound
import QtQuick
import MD3E.Theme

Item {
    id: root

    property Component title: null
    property Component action: null
    property bool caretEnabled: false
    property size caretSize: TooltipDefaults.caretSize
    property real maxWidth: TooltipDefaults.richTooltipMaxWidth
    property real shape: TooltipDefaults.richTooltipContainerShape
    property RichTooltipColors colors: TooltipDefaults.richTooltipColors()
    property real tonalElevation: 0
    property real shadowElevation: Appearance.tooltip.richElevation
    property Component text: null
    default property alias contentData: textHost.data

    readonly property bool _hasAction: action !== null
    property bool _caretAtTop: false
    readonly property real _caretH: caretEnabled ? caretSize.height : 0
    readonly property real _padH: Appearance.tooltip.richHorizontalPadding
    readonly property real _padTop: Appearance.tooltip.richTopPadding
    readonly property real _padBot: action !== null ? Appearance.tooltip.richBottomPadding : Appearance.tooltip.richNoActionBottomPadding

    implicitWidth: Math.min(maxWidth, Math.max(Appearance.tooltip.richMinimumWidth, col.implicitWidth + 2 * _padH))
    implicitHeight: Math.max(Appearance.tooltip.richMinimumHeight, col.implicitHeight + _padTop + _padBot) + _caretH
    Accessible.role: Accessible.ToolTip

    function _styleSlot(item, colorFn, styleObj) {
        if (!item) return;
        if (item instanceof Text) {
            if (Qt.colorEqual(item.color, "#000000"))
                item.color = Qt.binding(colorFn);
            item.font.family = Qt.binding(() => styleObj.family);
            item.font.pixelSize = Qt.binding(() => styleObj.pixelSize);
            item.font.weight = Qt.binding(() => styleObj.weight);
            item.font.letterSpacing = Qt.binding(() => styleObj.letterSpacing);
            item.wrapMode = Text.Wrap;
            if (item.parent === textHost)
                item.width = Qt.binding(() => Math.max(0, Math.min(item.implicitWidth, root.maxWidth - 2 * root._padH)));
        } else if (item instanceof TextButton && item.colors) {
            item.colors = Qt.binding(() => ButtonDefaults.textButtonColors({ contentColor: root.colors.actionContentColor }));
        }
    }

    SearchSurface {
        id: bubble
        objectName: "richTooltipSurface"
        x: 0
        y: root._caretAtTop ? root._caretH : 0
        width: root.width
        height: root.height - root._caretH
        radius: root.shape
        baseColor: root.colors.containerColor
        tonalElevation: root.tonalElevation
        shadowElevation: root.shadowElevation

        Column {
            id: col
            x: root._padH
            y: root._padTop
            spacing: 4

            Loader {
                id: titleSlot
                objectName: "richTooltipTitle"
                active: root.title !== null
                visible: active
                sourceComponent: root.title
                width: Math.min(implicitWidth, Math.max(0, root.maxWidth - 2 * root._padH))
                readonly property color contentColor: root.colors.titleContentColor
                onLoaded: root._styleSlot(item, () => root.colors.titleContentColor, Appearance.tooltip.titleTypography)
            }

            Loader {
                id: textSlot
                objectName: "richTooltipText"
                active: root.text !== null
                visible: active
                sourceComponent: root.text
                width: Math.min(implicitWidth, Math.max(0, root.maxWidth - 2 * root._padH))
                readonly property color contentColor: root.colors.contentColor
                onLoaded: root._styleSlot(item, () => root.colors.contentColor, Appearance.tooltip.supportingTypography)
            }

            Item {
                id: textHost
                visible: root.text === null && children.length > 0
                implicitWidth: childrenRect.width
                implicitHeight: childrenRect.height
                onChildrenChanged: {
                    for (let i = 0; i < children.length; ++i)
                        root._styleSlot(children[i], () => root.colors.contentColor, Appearance.tooltip.supportingTypography);
                }
                Component.onCompleted: {
                    for (let i = 0; i < children.length; ++i)
                        root._styleSlot(children[i], () => root.colors.contentColor, Appearance.tooltip.supportingTypography);
                }
            }

            Item {
                visible: root._hasAction
                width: 1
                height: 4
            }

            Loader {
                id: actionSlot
                objectName: "richTooltipAction"
                active: root._hasAction
                visible: active
                sourceComponent: root.action
                readonly property color contentColor: root.colors.actionContentColor
                onLoaded: root._styleSlot(item, () => root.colors.actionContentColor, Typography.labelLarge)
            }
        }
    }

    Canvas {
        visible: root.caretEnabled
        width: root.caretSize.width
        height: root.caretSize.height
        x: (root.width - width) / 2
        y: root._caretAtTop ? 0 : bubble.height
        Connections {
            target: root
            function on_CaretAtTopChanged() { caret.requestPaint(); }
        }
        Connections {
            target: bubble
            function onColorChanged() { caret.requestPaint(); }
        }
        id: caret
        onPaint: {
            const ctx = getContext("2d");
            ctx.reset();
            ctx.clearRect(0, 0, width, height);
            ctx.fillStyle = bubble.color;
            ctx.beginPath();
            if (root._caretAtTop) {
                ctx.moveTo(0, height);
                ctx.lineTo(width / 2, 0);
                ctx.lineTo(width, height);
            } else {
                ctx.moveTo(0, 0);
                ctx.lineTo(width / 2, height);
                ctx.lineTo(width, 0);
            }
            ctx.closePath();
            ctx.fill();
        }
    }
}
