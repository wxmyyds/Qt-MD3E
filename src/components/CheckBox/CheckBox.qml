import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import MD3E.Color
import MD3E.Theme

T.CheckBox {
    id: root

    property bool error: false
    property color containerColor: error ? Theme.colors.error : Theme.colors.primary
    property color markColor: error ? Theme.colors.onError : Theme.colors.onPrimary
    property color outlineColor: error ? Theme.colors.error
        : hovered || visualFocus || down ? Theme.colors.onSurface : Theme.colors.onSurfaceVariant
    property color labelColor: Theme.colors.onSurface
    property color stateLayerColor: error ? Theme.colors.error : selected ? Theme.colors.primary : Theme.colors.onSurface
    property color rippleColor: error ? Theme.colors.error : selected ? Theme.colors.onSurface : Theme.colors.primary
    property color focusIndicatorColor: Theme.colors.secondary
    readonly property bool selected: checkState !== Qt.Unchecked
    readonly property bool valid: Accessible.name.trim().length > 0
    readonly property color disabledColor: ColorScheme.applyAlpha(Theme.colors.onSurface, Appearance.checkBox.disabledOpacity)

    visible: valid
    hoverEnabled: true
    focusPolicy: Qt.StrongFocus
    implicitWidth: leftPadding + implicitContentWidth + rightPadding
    implicitHeight: Math.max(Appearance.checkBox.minimumTarget, implicitContentHeight + topPadding + bottomPadding)
    Layout.minimumWidth: Appearance.checkBox.minimumTarget
    Layout.minimumHeight: Appearance.checkBox.minimumTarget
    leftPadding: mirrored ? 0 : Appearance.checkBox.minimumTarget
    rightPadding: mirrored ? Appearance.checkBox.minimumTarget : 0
    font.family: Typography.bodyLarge.family
    font.pixelSize: Typography.bodyLarge.pixelSize
    font.weight: Typography.bodyLarge.weight
    font.letterSpacing: Typography.bodyLarge.letterSpacing
    Accessible.role: Accessible.CheckBox
    Accessible.name: text
    Accessible.checkable: true
    Accessible.checked: checked
    Accessible.checkStateMixed: checkState === Qt.PartiallyChecked

    // Partial selection describes the children; it isn't a user-selectable step.
    nextCheckState: tristate ? () => checked ? Qt.Unchecked : Qt.Checked : null
    Keys.onPressed: event => {
        if (event.key !== Qt.Key_Return && event.key !== Qt.Key_Enter)
            return;
        event.accepted = true;
        if (!event.isAutoRepeat && enabled && visible && valid)
            click();
    }
    onVisibleChanged: if (!visible && focus) focus = false
    onDownChanged: {
        if (down)
            ripple.startAt(ripple.width / 2, ripple.height / 2);
        else
            ripple.finish();
    }

    contentItem: Text {
        text: root.text
        textFormat: Text.PlainText
        font: root.font
        color: root.enabled ? root.labelColor : root.disabledColor
        LayoutMirroring.enabled: root.mirrored
        horizontalAlignment: Text.AlignLeft
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        Accessible.ignored: true
    }

    indicator: Item {
        implicitWidth: Appearance.checkBox.minimumTarget
        implicitHeight: implicitWidth
        x: root.mirrored ? root.width - width : 0
        y: (root.height - height) / 2
        Accessible.ignored: true

        StateLayer {
            id: layer
            objectName: "checkBoxState"
            anchors.centerIn: parent
            width: Appearance.checkBox.stateLayerSize
            height: width
            layerRadius: width / 2
            hovered: root.hovered
            focused: root.visualFocus
            color: root.stateLayerColor
            visible: !ripple.active
        }
        RippleEffect {
            id: ripple
            objectName: "checkBoxRipple"
            anchors.fill: layer
            shapeRadius: width / 2
            color: root.rippleColor
            enabled: root.enabled && root.visible
        }
        Rectangle {
            objectName: "checkBoxFocus"
            anchors.centerIn: parent
            width: layer.width + 2 * (Appearance.checkBox.focusOffset + border.width)
            height: width
            radius: width / 2
            color: "transparent"
            border.color: root.focusIndicatorColor
            border.width: Appearance.checkBox.focusThickness
            visible: root.enabled && root.visualFocus
        }
        Rectangle {
            objectName: "checkBoxContainer"
            anchors.centerIn: parent
            width: Appearance.checkBox.size
            height: width
            radius: Appearance.checkBox.radius
            border.width: root.selected ? 0 : Appearance.checkBox.outlineWidth
            border.color: root.enabled ? root.outlineColor : root.disabledColor
            color: !root.selected ? "transparent" : root.enabled ? root.containerColor : root.disabledColor
            Behavior on color {
                enabled: root.enabled && root.visible
                ColorAnimation {
                    duration: Appearance.checkBox.transitionDuration
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Appearance.curves.expressiveFastEffects
                }
            }
            Canvas {
                objectName: "checkBoxMark"
                anchors.fill: parent
                antialiasing: true
                opacity: root.selected ? 1 : 0
                property real tick: root.checkState === Qt.PartiallyChecked ? 0 : 1
                property color stroke: root.enabled ? root.markColor : Theme.colors.surface
                property real lineWidth: Appearance.checkBox.markWidth
                Behavior on tick { enabled: root.enabled && root.visible; TransitionMotion {} }
                Behavior on opacity { enabled: root.enabled && root.visible; TransitionMotion {} }
                onTickChanged: requestPaint()
                onStrokeChanged: requestPaint()
                onLineWidthChanged: requestPaint()
                onPaint: {
                    const ctx = getContext("2d");
                    ctx.reset();
                    ctx.clearRect(0, 0, width, height);
                    // Interpolate the three vertices in an 18-unit icon grid.
                    ctx.lineWidth = lineWidth;
                    ctx.strokeStyle = stroke;
                    ctx.beginPath();
                    ctx.moveTo(width * (4 - tick) / 18, height / 2);
                    ctx.lineTo(width * (9 - 2 * tick) / 18, height * (9 + 4 * tick) / 18);
                    ctx.lineTo(width * (14 + tick) / 18, height * (9 - 4 * tick) / 18);
                    ctx.stroke();
                }
            }
        }
    }
    component TransitionMotion: NumberAnimation {
        duration: Appearance.checkBox.transitionDuration
        easing.type: Easing.BezierSpline
        easing.bezierCurve: Appearance.curves.expressiveFastEffects
    }
}
