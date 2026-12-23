import QtQuick
import MD3E.Theme

Item {
    id: root

    property SnackbarData snackbarData: null
    property Component content: null
    property Component action: null
    property Component dismissAction: null
    property bool actionOnNewLine: false
    property real shape: SnackbarDefaults.shape
    property color containerColor: SnackbarDefaults.color
    property color contentColor: SnackbarDefaults.contentColor
    property color actionColor: SnackbarDefaults.actionColor
    property color actionContentColor: SnackbarDefaults.actionContentColor
    property color dismissActionContentColor: SnackbarDefaults.dismissActionContentColor

    readonly property QtObject _spec: Appearance.snackbar
    readonly property SnackbarVisuals _visuals: snackbarData ? snackbarData.visuals : null
    readonly property bool _rtl: LayoutMirroring.enabled
    readonly property bool _hasAction: _visuals ? _visuals.actionLabel !== null : !!action
    readonly property bool _hasClose: _visuals ? _visuals.withDismissAction : !!dismissAction
    readonly property real _end: _hasClose ? 0 : _hasAction ? _spec.actionPadding : _spec.padding
    readonly property real _buttons: actionSlot.implicitWidth + closeSlot.implicitWidth
    readonly property bool _stack: _hasAction && (actionOnNewLine
        || surface.width < _spec.padding * 2 + _buttons + _end + _spec.lineHeight)
    readonly property real _row: Math.max(actionSlot.implicitHeight, closeSlot.implicitHeight)
    readonly property real _body: Math.max(_spec.singleLineHeight,
        message.height > _spec.lineHeight ? _spec.twoLineHeight : 0,
        message.height + _spec.singleLineHeight - _spec.lineHeight)

    implicitWidth: _spec.maximumWidth
    implicitHeight: _stack ? _body + _row + _spec.actionBottom : Math.max(_body, _row)

    SearchSurface {
        id: surface
        objectName: "snackbarSurface"
        anchors.horizontalCenter: parent.horizontalCenter
        width: Math.min(root.width, root._spec.maximumWidth)
        height: root.height
        radius: root.shape
        baseColor: root.containerColor
        tonalElevation: 0
        shadowElevation: root._spec.elevation
        shadowColor: root._spec.shadowColor
        antialiasing: true

        MouseArea { anchors.fill: parent }

        AppBarLabel {
            id: message
            // Elision depends on the available height. Measure before limiting the text to two lines.
            height: root._visuals ? Math.min(implicitHeight, 2 * lineHeight) : implicitHeight
            x: root._rtl ? parent.width - root._spec.padding - width : root._spec.padding
            y: ((root._stack ? root._body : parent.height) - height) / 2
            width: Math.max(0, parent.width - root._spec.padding - (root._stack
                ? root._spec.padding : root._end + root._buttons + (root._buttons ? root._spec.actionPadding : 0)))
            style: root._spec.supportingText
            ink: root.contentColor
            lineHeight: root._spec.lineHeight
            centered: false
            multiline: true
            sourceComponent: root._visuals ? defaultMessage : root.content
        }
        Loader {
            id: actionSlot
            x: root._rtl ? root._end + closeSlot.width : parent.width - root._end - closeSlot.width - width
            y: root._stack ? root._body + (root._row - height) / 2 : (parent.height - height) / 2
            sourceComponent: root._visuals ? (root._hasAction ? defaultAction : null) : root.action
            onLoaded: if (!root._visuals && item instanceof Button)
                item.contentColor = Qt.binding(() => root.actionContentColor)
        }
        Loader {
            id: closeSlot
            x: root._rtl ? 0 : parent.width - width
            y: root._stack ? root._body + (root._row - height) / 2 : (parent.height - height) / 2
            sourceComponent: root._visuals ? (root._hasClose ? defaultClose : null) : root.dismissAction
            onLoaded: if (!root._visuals && item instanceof IconButton)
                item.contentColor = Qt.binding(() => root.dismissActionContentColor)
        }
    }

    Component {
        id: defaultMessage
        Text {
            objectName: "snackbarMessage"
            text: root._visuals ? root._visuals.message : ""
            textFormat: Text.PlainText
            maximumLineCount: 2
            elide: Text.ElideRight
        }
    }
    Component {
        id: defaultAction
        Button {
            objectName: "snackbarAction"
            variant: "text"
            text: root._visuals?.actionLabel ?? ""
            contentColor: root.actionColor
            focusIndicatorColor: root.actionColor
            contentPadding: root._spec.actionPadding
            fontSize: root._spec.actionLabel.pixelSize
            onClicked: root.snackbarData.performAction()
        }
    }
    Component {
        id: defaultClose
        IconButton {
            objectName: "snackbarDismiss"
            variant: "standard"
            text: qsTr("关闭提示")
            iconName: "close"
            iconSize: root._spec.iconSize
            contentColor: root.dismissActionContentColor
            focusIndicatorColor: root.dismissActionContentColor
            onClicked: root.snackbarData.dismiss()
        }
    }
}
