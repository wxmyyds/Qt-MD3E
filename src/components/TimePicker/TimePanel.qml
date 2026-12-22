import QtQuick
import QtQuick.Templates as T
import MD3E.Theme

FocusScope {
    id: root
    objectName: "timePanel"
    required property Item picker
    readonly property QtObject metrics: Appearance.timePicker
    readonly property bool modal: picker.modal
    readonly property bool twelve: picker.twelve
    readonly property real verticalHeight: metrics.fieldHeight + metrics.dialSize + 4 * metrics.padding + metrics.target
    readonly property real horizontalWidth: metrics.fieldWidth * 2 + metrics.separator + metrics.horizontalGap + metrics.dialSize + 4 * metrics.padding
    readonly property real horizontalHeight: metrics.dialSize + metrics.target + 6 * metrics.padding
    readonly property bool landscape: picker.Window.width >= horizontalWidth && picker.Window.height >= horizontalHeight
        && (picker.Window.height < verticalHeight || picker.Window.width >= 840)
    readonly property bool fitsDial: landscape || (picker.Window.height >= verticalHeight && picker.Window.width >= verticalWidth)
    readonly property string alternative: picker.variant === "scroll" || (picker.variant === "input" && !modal) ? "scroll" : "dial"
    property bool input: picker.variant === "input"
    readonly property string mode: input || (alternative === "dial" && !fitsDial) ? "input" : alternative
    readonly property bool wideDial: mode === "dial" && landscape
    // Do not move the periods below the fields until they clear the action row.
    readonly property bool horizontal: wideDial && height >= horizontalHeight - 2 * metrics.padding && width >= verticalWidth
    readonly property bool dialSpace: wideDial ? width >= horizontalWidth - metrics.horizontalGap / 2 && height >= horizontalHeight - metrics.padding
        : height >= verticalHeight - metrics.padding && width >= metrics.dialSize + 2 * metrics.padding
    readonly property real padding: modal ? metrics.padding * (horizontal ? 2 : 1) : 0
    readonly property real verticalWidth: 2 * metrics.padding + metrics.separator + (twelve ? 2 * metrics.fieldWidth + metrics.gap + metrics.modalPeriod : 2 * metrics.wideFieldWidth)
    readonly property real fieldHeight: !modal || mode === "scroll" ? metrics.scrollHeight : metrics.fieldHeight
    readonly property real side: horizontal ? 0 : modal ? (twelve ? metrics.modalPeriod + metrics.gap : 0) : metrics.target + metrics.gap / 2
    readonly property real fieldWidth: horizontal ? metrics.fieldWidth : (width - 2 * padding - metrics.separator - side) / 2
    readonly property real fieldsY: horizontal ? padding + (metrics.dialSize - fieldHeight - (twelve ? 2 * metrics.gap + metrics.inlinePeriod : 0)) / 2 : padding
    readonly property bool ready: !hourField.invalid && !minuteField.invalid && !hourField.moving && !minuteField.moving
    readonly property bool error: hourField.failed || minuteField.failed
    readonly property string result: pad(hour) + ":" + pad(minute)
    property int hour: 0
    property int minute: 0
    property bool hours: true
    readonly property int displayedHour: twelve ? (hour % 12 || 12) : hour
    readonly property bool pm: hour >= 12
    implicitWidth: wideDial ? horizontalWidth : mode === "dial" ? verticalWidth : 2 * padding + 2 * metrics.fieldWidth + metrics.separator + side
    implicitHeight: (wideDial ? horizontalHeight : mode === "dial" ? verticalHeight
        : fieldHeight + 2 * padding + (modal ? metrics.gap + metrics.target : 0)) + (error ? message.implicitHeight + metrics.gap : 0)
    Accessible.role: modal ? Accessible.Dialog : Accessible.Grouping
    Accessible.name: qsTr("Time")
    function pad(n) { return String(n).padStart(2, "0"); }
    function digits(n) { return n.toLocaleString(picker.locale, 'f', 0).padStart(2, picker.locale.zeroDigit); }
    function reset() {
        if (!picker.valid) return;
        hour = Number(picker.time.slice(0, 2));
        minute = Number(picker.time.slice(3));
        hourField.reset(); minuteField.reset();
    }
    readonly property bool inlineScrollActive: !modal && mode === "scroll" && picker.enabled && picker.visible
    onInlineScrollActiveChanged: {
        if (!inlineScrollActive && (hourField.moving || minuteField.moving)) reset();
    }
    function publish() {
        if (modal || !ready || picker.time === result) return;
        picker.time = result;
        picker.accepted();
    }
    function setValue(isHour, n) {
        if (isHour) hour = twelve ? n % 12 + (pm ? 12 : 0) : n;
        else minute = n;
        publish();
    }
    function focusField(isHour) { (isHour ? hourField : minuteField).takeFocus(true); }
    function focusHour(keyboard) { hourField.takeFocus(keyboard); }
    function toggle(keyboard) {
        if (!ready) return;
        input = !input; hours = true;
        Qt.callLater(focusHour, keyboard);
    }
    onFitsDialChanged: if (picker.opened && !input && alternative === "dial") Qt.callLater(focusHour, false)
    Component.onCompleted: reset()
    Connections {
        target: root.picker
        function onTimeChanged() { if (!root.modal && root.picker.time !== root.result) root.reset(); }
        function onVariantChanged() { root.input = root.picker.variant === "input"; root.reset(); }
        function onHourCycleChanged() { root.reset(); }
        function onLocaleChanged() { root.reset(); }
    }
    function activate(isHour, keyboard) {
        hours = isHour;
        if (mode === "dial" && keyboard) dial.begin();
    }
    TimeField {
        id: hourField
        objectName: "timeHour"; panel: root; isHour: true
        anchors.left: parent.left; anchors.leftMargin: root.padding
        y: root.fieldsY; width: root.fieldWidth; height: root.fieldHeight
        onAdvance: minuteField.takeFocus(true)
    }
    Text {
        id: separator
        anchors.left: hourField.right; y: root.fieldsY
        width: root.metrics.separator; height: root.fieldHeight
        text: ":"; color: root.picker.contentColor
        horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        font: hourField.font; Accessible.ignored: true
    }
    TimeField {
        id: minuteField
        objectName: "timeMinute"; panel: root; isHour: false
        anchors.left: separator.right; y: root.fieldsY; width: root.fieldWidth; height: root.fieldHeight
        onAdvance: {
            if (root.modal) root.picker.accept();
            else if (root.mode === "input" && root.ready) minuteField.endEditing();
        }
    }
    component Period: T.AbstractButton {
        id: period
        required property bool afternoon
        readonly property bool selected: root.pm === afternoon
        readonly property real size: root.modal && !root.horizontal ? root.metrics.modalPeriod : root.metrics.inlinePeriod
        visible: root.twelve; hoverEnabled: true; focusPolicy: Qt.StrongFocus
        width: root.horizontal ? root.metrics.fieldWidth : Math.max(root.metrics.target, size)
        height: Math.max(root.metrics.target, size)
        anchors.left: root.horizontal ? (afternoon ? minuteField.left : hourField.left) : minuteField.right
        anchors.leftMargin: root.horizontal ? 0 : root.modal ? root.metrics.gap : root.metrics.gap / 2
        y: root.horizontal ? root.fieldsY + root.fieldHeight + 2 * root.metrics.gap - (height - size) / 2
            : root.padding + (afternoon ? (root.modal ? root.fieldHeight - height : (root.fieldHeight - height) / 2) : 0)
        text: afternoon ? "PM" : "AM"
        Accessible.role: Accessible.RadioButton
        Accessible.name: text; Accessible.checked: selected; Accessible.checkable: true
        function pick() {
            if (selected) return;
            root.hour = root.hour % 12 + (afternoon ? 12 : 0);
            root.publish();
        }
        onClicked: pick()
        Keys.onPressed: event => {
            if ([Qt.Key_Left, Qt.Key_Right, Qt.Key_Up, Qt.Key_Down].includes(event.key)) {
                const next = afternoon ? am : pmButton;
                next.forceActiveFocus(Qt.TabFocusReason); next.pick();
            } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) pick();
            else return;
            event.accepted = true;
        }
        background: Item {
            Rectangle {
                id: face
                anchors.centerIn: parent; width: root.horizontal ? parent.width : period.size; height: period.size
                radius: period.selected ? (root.modal && !root.horizontal ? root.metrics.fieldRadius : root.metrics.periodRadius) : height / 2
                color: period.selected ? root.picker.periodColor : root.picker.fieldColor
                Behavior on radius { TimeMotion { spatial: true } }
                Behavior on color { ColorAnimation { duration: root.metrics.duration } }
                StateLayer {
                    anchors.fill: parent; layerRadius: face.radius
                    color: period.selected ? root.picker.periodContentColor : root.picker.contentColor
                    hovered: period.hovered; focused: period.visualFocus
                    visible: !ripple.active
                }
                RippleEffect { id: ripple; anchors.fill: parent; shapeRadius: face.radius; color: root.picker.contentColor }
                Rectangle {
                    anchors.fill: parent; anchors.margins: -root.metrics.focusOffset
                    color: "transparent"; radius: face.radius + root.metrics.focusOffset
                    border.width: root.metrics.focusThickness; border.color: root.picker.focusIndicatorColor
                    visible: period.visualFocus
                }
            }
        }
        onDownChanged: down ? ripple.startAt(face.width / 2, face.height / 2) : ripple.finish()
        contentItem: Text {
            text: period.text; color: period.selected ? root.picker.periodContentColor : Theme.colors.onSurfaceVariant
            font.family: Typography.titleMedium.family; font.pixelSize: Typography.titleMedium.pixelSize
            font.weight: period.selected ? Font.Bold : Typography.titleMedium.weight
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter; Accessible.ignored: true
        }
    }
    Period { id: am; objectName: "timeAM"; afternoon: false }
    Period { id: pmButton; objectName: "timePM"; afternoon: true }
    TimeDial {
        id: dial
        objectName: "timeDial"; panel: root
        visible: root.mode === "dial" && root.dialSpace
        enabled: visible
        opacity: visible ? 1 : 0
        Behavior on opacity { enabled: dial.visible; TimeMotion {} }
        x: !root.horizontal ? (root.width - width) / 2 : root.picker.mirrored ? root.padding : root.width - root.padding - width
        y: root.horizontal ? root.padding : root.fieldsY + root.fieldHeight + root.metrics.padding
    }
    Text {
        id: message
        objectName: "timeError"; visible: root.error
        anchors.left: hourField.left; y: root.fieldsY + root.fieldHeight + root.metrics.gap / 2
        text: hourField.failed ? (root.twelve ? qsTr("Hour must be 1–12") : qsTr("Hour must be 0–23")) : qsTr("Minute must be 0–59")
        color: Theme.colors.error; font.family: Typography.bodySmall.family; font.pixelSize: Typography.bodySmall.pixelSize
    }
    IconButton {
        objectName: "timeSwitch"
        variant: "standard"; visible: root.alternative === "scroll" || root.fitsDial
        enabled: root.ready
        anchors.left: root.modal ? parent.left : minuteField.right
        anchors.leftMargin: root.modal ? root.padding : root.metrics.gap / 2
        y: root.modal ? root.height - root.padding - height : root.twelve ? root.fieldHeight - height : (root.fieldHeight - height) / 2
        iconName: !root.input ? "keyboard" : root.alternative === "scroll" ? "swipe_vertical" : "schedule"
        text: !root.input ? qsTr("Enter time") : root.alternative === "scroll" ? qsTr("Show scroll picker") : qsTr("Show clock dial")
        onClicked: root.toggle(visualFocus)
    }
    Row {
        visible: root.modal
        anchors.right: parent.right; anchors.rightMargin: root.padding; spacing: root.metrics.gap
        y: root.height - root.padding - height
        Button { objectName: "timeCancel"; variant: "text"; text: root.picker.cancelText; onClicked: root.picker.reject() }
        Button { objectName: "timeConfirm"; variant: "text"; text: root.picker.confirmText; enabled: root.ready; onClicked: root.picker.accept() }
    }
}
