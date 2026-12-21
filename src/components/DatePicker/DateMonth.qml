import QtQuick
import MD3E.Theme

Item {
    id: root
    required property DateModel calendar
    required property int monthIndex
    readonly property Item picker: calendar.picker
    readonly property int first: calendar.firstDay(monthIndex)
    readonly property int count: calendar.days(monthIndex)
    readonly property int rows: Math.ceil((first + count) / 7)
    readonly property real cell: Appearance.datePicker.cell
    readonly property real heading: picker.range ? cell : 0
    implicitHeight: heading + rows * cell
    Accessible.role: Accessible.Table
    Accessible.name: caption.text
    function focusDay(keyboard) {
        const day = dates.itemAt(first + Number(calendar.cursor.slice(8)) - 1);
        if (!day) return;
        const reason = keyboard ? Qt.TabFocusReason : Qt.OtherFocusReason;
        if (day.control.activeFocus) day.control.focusReason = reason;
        else day.control.forceActiveFocus(reason);
    }
    Text {
        id: caption
        visible: root.picker.range
        height: root.heading; width: root.width
        verticalAlignment: Text.AlignVCenter
        font.family: Typography.titleSmall.family; font.pixelSize: Typography.titleSmall.pixelSize
        font.weight: Typography.titleSmall.weight; color: Theme.colors.onSurfaceVariant
        text: root.calendar.describe(root.calendar.iso(root.monthIndex, 1), "MMMM yyyy")
    }
    Grid {
        y: root.heading; columns: 7
        Repeater {
            id: dates
            model: root.rows * 7
            delegate: Item {
                id: slot
                property alias control: button
                required property int index
                readonly property int day: index + 1 - root.first
                readonly property bool inside: day > 0 && day <= root.count
                readonly property string iso: root.calendar.shift(root.monthIndex, day)
                readonly property bool between: inside && root.calendar.end !== "" && iso >= root.calendar.start && iso <= root.calendar.end
                width: root.cell; height: root.cell
                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    objectName: "dateRangeBand"
                    opacity: slot.between && root.calendar.start !== root.calendar.end ? 1 : 0
                    visible: opacity > 0
                    Behavior on opacity { enabled: root.picker.opened; DateMotion {} }
                    height: Appearance.datePicker.indicator
                    width: button.selected ? slot.width / 2 : slot.width
                    x: button.selected && ((slot.iso === root.calendar.start) !== root.picker.mirrored) ? slot.width / 2 : 0
                    color: root.picker.rangeColor
                }
                DateCell {
                    id: button
                    objectName: slot.inside ? "day-" + slot.iso : ""
                    calendar: root.calendar
                    visible: slot.inside || (root.picker.docked && !!slot.iso)
                    enabled: slot.inside && calendar.allowed(slot.iso)
                    activeFocusOnTab: activeFocus || (enabled && calendar.cursor === slot.iso)
                    text: String(Number(slot.iso.slice(8)))
                    today: slot.inside && calendar.today === slot.iso
                    selected: slot.inside && (calendar.start === slot.iso || calendar.end === slot.iso)
                    inRange: slot.between
                    Accessible.name: calendar.describe(slot.iso, Locale.LongFormat)
                    Accessible.description: today ? qsTr("Today") : inRange ? qsTr("In selected range") : ""
                    onClicked: calendar.choose(slot.iso)
                }
            }
        }
    }
}
