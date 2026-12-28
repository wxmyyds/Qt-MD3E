pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import MD3E.Theme

FocusScope {
    id: root

    required property TimePickerState state
    property TimePickerShapes shapes: TimePickerDefaults.shapes()
    property TimePickerColors colors: TimePickerDefaults.vibrantColors()
    property Component toggle: null

    readonly property bool _is12h: state ? !state.is24hour : true
    readonly property bool _uncontained: toggle !== null
    readonly property real _wheelH: _uncontained ? 136 : 120
    readonly property real _wheelW: 100

    implicitWidth: row.implicitWidth
    implicitHeight: Math.max(_wheelH, row.implicitHeight)
    Accessible.role: Accessible.Grouping
    LayoutMirroring.childrenInherit: true

    ScrollFieldState {
        id: hourWheelState
        itemCount: root._is12h ? 12 : 24
        index: !root.state ? 0 : (root._is12h ? ((root.state.hour % 12 + 11) % 12) : root.state.hour)
        onSelectedOptionChanged: {
            if (!root.state) return;
            const nextH = root._is12h
                ? (((selectedOption + 1) % 12) + (root.state.isPm ? 12 : 0))
                : selectedOption;
            if (root.state.hour !== nextH) root.state.hour = nextH;
        }
    }

    ScrollFieldState {
        id: minuteWheelState
        itemCount: 60
        index: root.state ? root.state.minute : 0
        onSelectedOptionChanged: {
            if (root.state && root.state.minute !== selectedOption)
                root.state.minute = selectedOption;
        }
    }

    Connections {
        target: root.state
        function onHourChanged() {
            if (hourWheelState.isScrollInProgress) return;
            const targetOpt = root._is12h ? ((root.state.hour % 12 + 11) % 12) : root.state.hour;
            if (hourWheelState.selectedOption !== targetOpt)
                hourWheelState.scrollToOption(targetOpt);
        }
        function onMinuteChanged() {
            if (minuteWheelState.isScrollInProgress) return;
            if (minuteWheelState.selectedOption !== root.state.minute)
                minuteWheelState.scrollToOption(root.state.minute);
        }
    }

    ScrollFieldColors {
        id: wheelColors
        containerColor: root.colors.timeSelectorUnselectedContainerColor
        selectedContentColor: Theme.colors.onSurface
        contentColor: Theme.colors.outline
    }

    Row {
        id: row
        spacing: 0

        ScrollField {
            id: hourWheel
            objectName: "timeScrollHour"
            width: root._wheelW
            height: root._wheelH
            state: hourWheelState
            shape: root.shapes ? root.shapes.timeFieldShape : 16
            colors: wheelColors
            contentDescription: qsTr("Hour")
            fieldAccessibilityDescription: idx => String(root._is12h ? (idx + 1) : idx)
            field: ScrollFieldDefaults.Item {
                colors: wheelColors
                text: formatDigits(root._is12h ? (index + 1) : index, 2)
            }
        }

        Text {
            width: 16
            height: root._wheelH
            text: ":"
            color: Theme.colors.onSurface
            font.family: Typography.displayLarge.family
            font.pixelSize: 45
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            Accessible.ignored: true
        }

        ScrollField {
            id: minuteWheel
            objectName: "timeScrollMinute"
            width: root._wheelW
            height: root._wheelH
            state: minuteWheelState
            shape: root.shapes ? root.shapes.timeFieldShape : 16
            colors: wheelColors
            contentDescription: qsTr("Minute")
        }

        Item {
            visible: root._is12h || root._uncontained
            width: 12
            height: 1
        }

        Column {
            spacing: 4
            anchors.verticalCenter: parent.verticalCenter

            TimePeriodSelector {
                visible: root._is12h
                height: root._uncontained ? 92 : root._wheelH
                implicitHeightTarget: root._uncontained ? 92 : root._wheelH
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

            Loader {
                active: root.toggle !== null
                visible: active
                anchors.horizontalCenter: parent.horizontalCenter
                sourceComponent: root.toggle
            }
        }
    }
}
