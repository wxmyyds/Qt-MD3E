pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import MD3E.Theme

FocusScope {
    id: root

    required property TimePickerState state
    property TimePickerColors colors: TimePickerDefaults.vibrantColors()
    property int layoutType: TimePickerDefaults.layoutType()
    property TimePickerShapes shapes: TimePickerDefaults.shapes()

    readonly property bool _horizontal: layoutType === TimePickerLayoutType.Horizontal
    readonly property bool _is12h: state ? !state.is24hour : true
    readonly property real _boxW: (! _horizontal && !_is12h) ? 114 : 96
    readonly property real _boxH: 80

    implicitWidth: _horizontal
        ? (selectorBlock.width + 24 + dial.implicitWidth)
        : Math.max(selectorBlock.width, dial.implicitWidth)
    implicitHeight: _horizontal
        ? Math.max(selectorBlock.height, dial.implicitHeight)
        : (selectorBlock.height + 24 + dial.implicitHeight)
    Accessible.role: Accessible.Grouping
    LayoutMirroring.childrenInherit: true

    function _twoDigits(v) { return String(v).padStart(2, "0"); }

    component SelectorBox: T.AbstractButton {
        id: box
        required property int mode
        required property int displayVal
        readonly property bool selected: root.state ? root.state.selection === mode : false
        width: root._boxW
        height: root._boxH
        hoverEnabled: true
        focusPolicy: Qt.StrongFocus
        text: root._twoDigits(displayVal)
        Accessible.role: Accessible.RadioButton
        Accessible.checkable: true
        Accessible.checked: selected
        Accessible.name: mode === TimePickerSelectionMode.Hour ? qsTr("Hour") : qsTr("Minute")
        HoverHandler { enabled: box.enabled; cursorShape: Qt.PointingHandCursor }
        onClicked: if (root.state) root.state.selection = mode
        onPressed: boxRipple.startAt(width / 2, height / 2)
        onReleased: boxRipple.finish()
        onCanceled: boxRipple.clear()

        background: Rectangle {
            radius: Math.min(height / 2, root.shapes ? root.shapes.timeFieldShape : 16)
            color: box.selected ? root.colors.timeSelectorSelectedContainerColor : root.colors.timeSelectorUnselectedContainerColor
            border.width: box.selected && Qt.colorEqual(root.colors.timeSelectorSelectedContainerColor, root.colors.timeSelectorUnselectedContainerColor) ? 2 : 0
            border.color: root.colors.selectorColor

            StateLayer {
                anchors.fill: parent
                layerRadius: parent.radius
                hovered: box.hovered
                focused: box.visualFocus
                color: box.selected ? root.colors.timeSelectorSelectedContentColor : root.colors.timeSelectorUnselectedContentColor
            }
            RippleEffect {
                id: boxRipple
                anchors.fill: parent
                shapeRadius: parent.radius
                color: box.selected ? root.colors.timeSelectorSelectedContentColor : root.colors.timeSelectorUnselectedContentColor
            }
        }
        contentItem: Text {
            text: box.text
            color: box.selected ? root.colors.timeSelectorSelectedContentColor : root.colors.timeSelectorUnselectedContentColor
            font.family: Typography.displayLarge.family
            font.pixelSize: 45
            font.weight: Font.Medium
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            Accessible.ignored: true
        }
    }

    Item {
        id: selectorBlock
        width: fieldsRow.width
        height: root._horizontal && root._is12h ? (fieldsRow.height + 12 + horizPeriod.height) : fieldsRow.height
        x: root._horizontal ? 0 : (root.width - width) / 2
        y: root._horizontal ? (root.height - height) / 2 : 0

        Row {
            id: fieldsRow
            spacing: 0

            SelectorBox {
                objectName: "timePickerHourBox"
                mode: TimePickerSelectionMode.Hour
                displayVal: !root.state ? 0 : (root.state.is24hour ? root.state.hour : ((root.state.hour % 12) || 12))
            }

            Text {
                width: 24
                height: root._boxH
                text: ":"
                color: Theme.colors.onSurface
                font.family: Typography.displayLarge.family
                font.pixelSize: 45
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                Accessible.ignored: true
            }

            SelectorBox {
                objectName: "timePickerMinuteBox"
                mode: TimePickerSelectionMode.Minute
                displayVal: root.state ? root.state.minute : 0
            }

            Item {
                visible: !root._horizontal && root._is12h
                width: 12
                height: 1
            }

            TimePeriodSelector {
                visible: !root._horizontal && root._is12h
                height: root._boxH
                implicitHeightTarget: root._boxH
                state: root.state
                horizontal: false
                selectedCorner: root.shapes ? root.shapes.timeFieldShape : 16
                unselectedCorner: root.shapes ? root.shapes.periodSelectorShape : 9999
                borderColor: root.colors.periodSelectorBorderColor
                selectedContainerColor: root.colors.periodSelectorSelectedContainerColor
                unselectedContainerColor: root.colors.periodSelectorUnselectedContainerColor
                selectedContentColor: root.colors.periodSelectorSelectedContentColor
                unselectedContentColor: root.colors.periodSelectorUnselectedContentColor
            }
        }

        TimePeriodSelector {
            id: horizPeriod
            visible: root._horizontal && root._is12h
            y: fieldsRow.height + 12
            width: fieldsRow.width
            state: root.state
            horizontal: true
            selectedCorner: root.shapes ? root.shapes.timeFieldShape : 16
            unselectedCorner: root.shapes ? root.shapes.periodSelectorShape : 9999
            borderColor: root.colors.periodSelectorBorderColor
            selectedContainerColor: root.colors.periodSelectorSelectedContainerColor
            unselectedContainerColor: root.colors.periodSelectorUnselectedContainerColor
            selectedContentColor: root.colors.periodSelectorSelectedContentColor
            unselectedContentColor: root.colors.periodSelectorUnselectedContentColor
        }
    }

    TimeClockDial {
        id: dial
        objectName: "timePickerDial"
        state: root.state
        colors: root.colors
        x: root._horizontal ? (selectorBlock.width + 24) : (root.width - width) / 2
        y: root._horizontal ? (root.height - height) / 2 : (selectorBlock.height + 24)
    }
}
