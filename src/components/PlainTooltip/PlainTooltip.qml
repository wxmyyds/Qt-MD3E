pragma ComponentBehavior: Bound
import QtQuick
import MD3E.Theme

Item {
    id: root

    property bool caretEnabled: false
    property size caretSize: TooltipDefaults.caretSize
    property real maxWidth: TooltipDefaults.plainTooltipMaxWidth
    property real shape: TooltipDefaults.plainTooltipContainerShape
    property color contentColor: TooltipDefaults.plainTooltipContentColor
    property color containerColor: TooltipDefaults.plainTooltipContainerColor
    property real tonalElevation: 0
    property real shadowElevation: 0
    property Component content: null
    default property alias contentData: textHost.data

    property bool _caretAtTop: false
    readonly property real _caretH: caretEnabled ? caretSize.height : 0
    readonly property real _padH: Appearance.tooltip.horizontalPadding
    readonly property real _padV: Appearance.tooltip.verticalPadding
    readonly property real _innerW: content !== null ? slotLoader.implicitWidth : textHost.implicitWidth
    readonly property real _innerH: content !== null ? slotLoader.implicitHeight : textHost.implicitHeight

    implicitWidth: Math.min(maxWidth, Math.max(Appearance.tooltip.minimumWidth, Math.ceil(_innerW) + 2 * _padH))
    implicitHeight: Math.max(Appearance.tooltip.minimumHeight, Math.ceil(_innerH) + 2 * _padV) + _caretH
    Accessible.role: Accessible.ToolTip

    function _styleText(item) {
        if (!(item instanceof Text)) return;
        if (Qt.colorEqual(item.color, "#000000"))
            item.color = Qt.binding(() => root.contentColor);
        item.font.family = Qt.binding(() => Appearance.tooltip.typography.family);
        item.font.pixelSize = Qt.binding(() => Appearance.tooltip.typography.pixelSize);
        item.font.weight = Qt.binding(() => Appearance.tooltip.typography.weight);
        item.font.letterSpacing = Qt.binding(() => Appearance.tooltip.typography.letterSpacing);
        item.wrapMode = Text.Wrap;
        if (item.parent === textHost)
            item.width = Qt.binding(() => Math.max(0, Math.min(item.implicitWidth, root.maxWidth - 2 * root._padH)));
    }

    SearchSurface {
        id: bubble
        objectName: "plainTooltipSurface"
        x: 0
        y: root._caretAtTop ? root._caretH : 0
        width: root.width
        height: root.height - root._caretH
        radius: root.shape
        baseColor: root.containerColor
        tonalElevation: root.tonalElevation
        shadowElevation: root.shadowElevation

        Loader {
            id: slotLoader
            anchors.centerIn: parent
            active: root.content !== null
            visible: active
            sourceComponent: root.content
            width: Math.min(implicitWidth, Math.max(0, root.maxWidth - 2 * root._padH))
            readonly property color contentColor: root.contentColor
            onLoaded: root._styleText(item)
        }

        Item {
            id: textHost
            anchors.centerIn: parent
            implicitWidth: childrenRect.width
            implicitHeight: childrenRect.height
            onChildrenChanged: {
                for (let i = 0; i < children.length; ++i)
                    root._styleText(children[i]);
            }
            Component.onCompleted: {
                for (let i = 0; i < children.length; ++i)
                    root._styleText(children[i]);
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
