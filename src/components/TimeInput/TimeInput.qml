pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import MD3E.Theme

FocusScope {
    id: root

    required property TimePickerState state
    property TimeInputColors colors: TimeInputDefaults.vibrantColors()
    property TimePickerShapes shapes: TimePickerDefaults.shapes()
    property Component toggle: null

    readonly property bool _is12h: state ? !state.is24hour : true
    readonly property real _boxW: 96
    readonly property real _boxH: 72

    implicitWidth: mainRow.implicitWidth
    implicitHeight: mainRow.implicitHeight + 22
    Accessible.role: Accessible.Grouping
    LayoutMirroring.childrenInherit: true

    function _twoDigits(v) { return String(v).padStart(2, "0"); }

    component DigitBox: Item {
        id: box
        required property bool isHour
        required property string caption
        readonly property bool invalid: !!root.state && !(isHour ? root.state.isHourInputValid : root.state.isMinuteInputValid)
        readonly property int currentVal: !root.state ? 0 : !isHour ? root.state.minuteInput
            : !root._is12h ? root.state.hourInput : invalid
                ? root.state.hourInput - (root.state.isPm ? 12 : 0) : ((root.state.hourInput % 12) || 12)
        property bool editing: false
        width: root._boxW
        height: root._boxH

        // Keep a single digit intact until the next keystroke or focus change.
        onCurrentValChanged: if (!editing) edit.text = root._twoDigits(currentVal)
        Component.onCompleted: edit.text = root._twoDigits(currentVal)
        function focusEditor() {
            edit.forceActiveFocus(Qt.TabFocusReason);
            edit.selectAll();
        }

        Rectangle {
            anchors.fill: parent
            radius: Math.min(height / 2, root.shapes ? root.shapes.timeFieldShape : 12)
            color: box.invalid ? Theme.colors.errorContainer : root.colors.containerColor
            border.width: box.invalid || edit.activeFocus ? 2 : 0
            border.color: box.invalid ? Theme.colors.error : Theme.colors.primary

            T.TextField {
                id: edit
                objectName: box.isHour ? "timeInputHour" : "timeInputMinute"
                anchors.fill: parent
                validator: RegularExpressionValidator { regularExpression: /[0-9]{0,2}/ }
                maximumLength: 2
                selectByMouse: true
                inputMethodHints: Qt.ImhDigitsOnly
                horizontalAlignment: TextInput.AlignHCenter
                verticalAlignment: TextInput.AlignVCenter
                font.family: Typography.displayMedium.family
                font.pixelSize: 45
                color: box.invalid ? Theme.colors.onErrorContainer
                    : (edit.activeFocus ? Theme.colors.primary : root.colors.contentColor)
                selectionColor: Theme.colors.primaryContainer
                selectedTextColor: Theme.colors.onPrimaryContainer
                Accessible.name: box.caption
                onActiveFocusChanged: {
                    if (activeFocus && root.state)
                        root.state.selection = box.isHour ? TimePickerSelectionMode.Hour : TimePickerSelectionMode.Minute;
                    else if (!activeFocus)
                        text = root._twoDigits(box.currentVal);
                }
                onTextEdited: {
                    if (!root.state) return;
                    const n = Number(text);
                    box.editing = true;
                    if (box.isHour) {
                        root.state.hourInput = root._is12h ? (n === 12 ? 0 : n) + (root.state.isPm ? 12 : 0) : n;
                    } else {
                        root.state.minuteInput = n;
                    }
                    box.editing = false;
                    if (box.isHour && !box.invalid && (text.length === 2 || (root._is12h && n >= 2 && n <= 9)))
                        minutes.focusEditor();
                }
            }
        }

        Text {
            y: parent.height + 6
            text: box.caption
            font.family: Typography.bodySmall.family
            font.pixelSize: Typography.bodySmall.pixelSize
            color: box.invalid ? Theme.colors.error : Theme.colors.onSurfaceVariant
        }
    }

    Row {
        id: mainRow
        spacing: 0

        DigitBox {
            isHour: true
            caption: qsTr("Hour")
        }

        Text {
            width: 24
            height: root._boxH
            text: ":"
            color: root.colors.contentColor
            font.family: Typography.displayMedium.family
            font.pixelSize: 45
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            Accessible.ignored: true
        }

        DigitBox {
            id: minutes
            isHour: false
            caption: qsTr("Minute")
        }

        Item {
            visible: root._is12h
            width: 12
            height: 1
        }

        TimePeriodSelector {
            visible: root._is12h
            height: root._boxH
            implicitHeightTarget: root._boxH
            state: root.state
            horizontal: false
            selectedCorner: root.shapes ? root.shapes.timeFieldShape : 12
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
            anchors.bottom: parent.bottom
            sourceComponent: root.toggle
        }
    }
}
