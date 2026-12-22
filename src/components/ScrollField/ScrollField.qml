import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import MD3E.Color
import MD3E.Theme

T.Control {
    id: root
    required property ScrollFieldState state
    required property var contentDescription
    property var fieldAccessibilityDescription: index => _digits(index, 1)
    property QtObject interactionSource: null
    property Component field: defaultField
    readonly property QtObject _spec: Appearance.scrollField
    component FieldColors: QtObject {
        property color containerColor: Appearance.scrollField.containerColor
        property color contentColor: Appearance.scrollField.contentColor
        property color selectedContentColor: Appearance.scrollField.selectedContentColor
        property color disabledContainerColor: ColorScheme.applyAlpha(Appearance.scrollField.containerColor,
            Appearance.scrollField.disabledOpacity)
        property color disabledContentColor: ColorScheme.applyAlpha(Appearance.scrollField.disabledColor,
            Appearance.scrollField.disabledOpacity)
        property color disabledSelectedContentColor: ColorScheme.applyAlpha(Appearance.scrollField.disabledColor,
            Appearance.scrollField.disabledOpacity)
    }
    readonly property FieldColors colors: FieldColors {}
    readonly property int _size: state.itemCount <= 100 ? 0 : state.itemCount <= 1000 ? 1 : 2
    function _digits(index, minimum) {
        const local = Qt.locale(locale.name);
        local.numberOptions = Locale.OmitGroupSeparator;
        return index.toLocaleString(local, 'f', 0).padStart(minimum, local.zeroDigit);
    }
    TextMetrics {
        id: measure
        font.family: root._spec.selectedStyle.family
        font.pixelSize: root._spec.selectedStyle.pixelSize
        font.weight: root._spec.selectedWeight
        text: root._digits(Math.max(0, root.state.itemCount - 1), 2)
    }
    implicitWidth: Math.max(_spec.minWidths[_size], Math.ceil(measure.advanceWidth) + 2 * _spec.horizontalPadding[_size])
    implicitHeight: _spec.containerHeight
    Layout.minimumWidth: _spec.minWidths[_size]
    Layout.minimumHeight: _spec.minimumHeight
    visible: state.itemCount > 0
    focusPolicy: Qt.StrongFocus
    hoverEnabled: true
    Accessible.role: Accessible.SpinBox
    Accessible.name: contentDescription ?? ""
    Accessible.description: state.targetOption >= 0 ? fieldAccessibilityDescription(state.targetOption) : ""
    Accessible.onIncreaseAction: if (enabled) state._step(1)
    Accessible.onDecreaseAction: if (enabled) state._step(-1)
    Accessible.onPressAction: if (enabled) forceActiveFocus(Qt.TabFocusReason)
    Keys.onPressed: event => {
        const key = event.key;
        if (key === Qt.Key_Up || key === Qt.Key_Down) state._step(key === Qt.Key_Down ? 1 : -1);
        else if (![Qt.Key_Space, Qt.Key_Enter, Qt.Key_Return].includes(key)) return;
        focusReason = Qt.TabFocusReason;
        event.accepted = true;
    }
    Binding {
        target: root.interactionSource; when: root.interactionSource !== null
        property: "hovered"; value: root.enabled && root.hovered
    }
    Binding {
        target: root.interactionSource; when: root.interactionSource !== null
        property: "focused"; value: root.enabled && root.visualFocus
    }
    Binding {
        target: root.interactionSource; when: root.interactionSource !== null
        property: "pressed"; value: root.enabled && wheel.pressed
    }
    background: Rectangle {
        radius: root._spec.radius
        color: root.enabled ? root.colors.containerColor : root.colors.disabledContainerColor
        StateLayer {
            anchors.fill: parent
            layerRadius: parent.radius
            color: root._spec.interactionColor
            hovered: root.hovered
            focused: root.visualFocus
            visible: !pressRipple.active
        }
        RippleEffect {
            id: pressRipple
            anchors.fill: parent
            shapeRadius: parent.radius
            color: root._spec.interactionColor
        }
        Rectangle {
            objectName: "scrollFocus"
            anchors.fill: parent
            anchors.margins: -root._spec.focusOffset - border.width
            radius: parent.radius - anchors.margins
            color: "transparent"
            border.color: root._spec.focusIndicatorColor
            border.width: root._spec.focusThickness
            visible: root.enabled && root.visualFocus
        }
    }
    contentItem: ScrollWheel {
        id: wheel
        host: root
        model: root.state
        field: root.field
        ripple: pressRipple
    }
    Component {
        id: defaultField
        Text {
            id: label
            required property int index
            required property bool selected
            objectName: "scrollValue-" + index
            text: root._digits(index, 2)
            readonly property QtObject spec: root._spec
            property real emphasis: selected ? 1 : 0
            readonly property real fraction: Math.min(1, Math.max(0, emphasis))
            font.family: spec.selectedStyle.family
            font.pixelSize: Math.round(spec.unselectedStyle.pixelSize + fraction * (spec.selectedStyle.pixelSize - spec.unselectedStyle.pixelSize))
            font.weight: Math.round(spec.unselectedStyle.weight + fraction * (spec.selectedWeight - spec.unselectedStyle.weight))
            property color activeColor: selected ? root.colors.selectedContentColor : root.colors.contentColor
            color: enabled ? activeColor
                : selected ? root.colors.disabledSelectedContentColor : root.colors.disabledContentColor
            Behavior on emphasis {
                enabled: label.visible && label.enabled
                NumberAnimation {
                    duration: label.spec.selectionMotion.duration
                    easing.type: label.spec.selectionMotion.type
                    easing.bezierCurve: label.spec.selectionMotion.bezierCurve
                }
            }
            Behavior on activeColor {
                enabled: label.visible && label.enabled
                ColorAnimation {
                    duration: label.spec.selectionMotion.duration
                    easing.type: label.spec.selectionMotion.type
                    easing.bezierCurve: label.spec.selectionMotion.bezierCurve
                }
            }
        }
    }
}
