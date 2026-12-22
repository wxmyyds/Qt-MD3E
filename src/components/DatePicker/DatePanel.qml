import QtQuick
import MD3E.Icons
import MD3E.Theme

FocusScope {
    id: root
    objectName: "datePanel"
    required property DateModel calendar
    readonly property Item picker: calendar.picker
    readonly property QtObject metrics: Appearance.datePicker
    readonly property bool docked: picker.docked
    readonly property bool range: picker.range
    readonly property bool full: range && !inputMode
    readonly property real cell: metrics.cell
    readonly property int month: calendar.month
    readonly property int year: calendar.year(month)
    readonly property int firstYear: calendar.year(calendar.firstMonth)
    readonly property int lastYear: calendar.year(calendar.lastMonth)
    property bool inputMode: picker.variant === "input"
    property string listMode: ""
    readonly property bool years: listMode === "years"
    readonly property bool choosing: listMode !== ""
    readonly property bool showingDays: !inputMode && !choosing
    // Keep outgoing content alive for its fade, but remove it from input immediately.
    property real inputProgress: inputMode ? 1 : 0
    property real listProgress: choosing ? 1 : 0
    Behavior on inputProgress { DateMotion {} }
    Behavior on listProgress { DateMotion {} }
    readonly property real inputOpacity: Math.max(0, 2 * inputProgress - 1)
    readonly property real calendarOpacity: Math.max(0, 1 - 2 * inputProgress)
    readonly property real listOpacity: calendarOpacity * Math.max(0, 2 * listProgress - 1)
    readonly property real dayOpacity: calendarOpacity * Math.max(0, 1 - 2 * listProgress)
    readonly property bool reversed: range && startField.acceptable && endField.acceptable && startField.parsed > endField.parsed
    readonly property bool ready: inputMode ? startField.acceptable && (!range || (endField.acceptable && !reversed)) : calendar.complete
    readonly property int weeks: Math.ceil((calendar.firstDay(month) + calendar.days(month)) / 7)
    implicitHeight: docked ? metrics.dockedHeader + cell * (1 + weeks) + 60
        : inputMode ? metrics.header + metrics.fieldHeight + 104 : metrics.modalHeight
    Accessible.role: Accessible.Dialog
    Accessible.name: picker.label

    function prepare() {
        if (inputMode) { startField.finish(); if (range) endField.finish(); }
        return ready;
    }
    function switchMode(keyboard) {
        if (inputMode) {
            startField.finish(); endField.finish();
            if (startField.failed || (range && endField.failed) || reversed) return;
            if (calendar.start) calendar.cursor = calendar.start;
        }
        listMode = "";
        inputMode = !inputMode;
        Qt.callLater(focusCurrent, keyboard);
    }
    function focusCurrent(keyboard) {
        if (!visible) return;
        if (inputMode) { startField.edit(keyboard); return; }
        if (choosing) {
            choices.currentIndex = years ? year - firstYear : month % 12;
            choices.positionViewAtIndex(choices.currentIndex, GridView.Center);
            choices.forceActiveFocus(keyboard ? Qt.TabFocusReason : Qt.OtherFocusReason);
            return;
        }
        reveal(true);
        const page = pages.itemAtIndex(docked ? 0 : month - calendar.firstMonth);
        if (!page) return;
        page.focusDay(keyboard);
        if (docked || range) {
            const day = Window.window.activeFocusItem;
            if (!day || !page.activeFocus && !pages.activeFocus) return;
            const y = day.mapToItem(pages, 0, 0).y;
            if (y < 0) pages.contentY += y;
            else if (y + cell > pages.height) pages.contentY += y + cell - pages.height;
        }
    }
    function reveal(focusDay) {
        if (docked || !pages.visible || pages.moving) return;
        const i = month - calendar.firstMonth;
        if (range && pages.itemAtIndex(i) && (!focusDay || pages.activeFocus)) return;
        pages.positionViewAtIndex(i, ListView.Beginning);
    }
    function showList(mode, keyboard) {
        if (listMode !== mode) choices.yearList = mode === "years";
        listMode = listMode === mode ? "" : mode;
        Qt.callLater(focusCurrent, keyboard);
    }
    // Only explicit navigation animates; swipes have already moved the ListView.
    function turn(previous) {
        if (month === previous || !showingDays || range) return;
        slide.stop();
        pages.offset = Math.sign(month - previous) * (picker.mirrored ? -1 : 1) * metrics.monthOffset;
        slide.start();
        appear.restart();
    }
    function moveTo(m, keyboard) {
        const previous = month;
        calendar.jump(m);
        turn(previous);
        listMode = "";
        Qt.callLater(focusCurrent, keyboard);
    }
    onMonthChanged: Qt.callLater(reveal)
    Keys.onPressed: event => {
        if (inputMode) return;
        const shift = event.modifiers & Qt.ShiftModifier;
        const key = event.key;
        if (key === Qt.Key_Escape && choosing) showList(listMode, true);
        else if (shift && key === Qt.Key_Y && !range) showList("years", true);
        else if (shift && key === Qt.Key_M && docked) showList("months", true);
        else if (key === Qt.Key_PageUp || key === Qt.Key_PageDown)
            moveTo(month + (key === Qt.Key_PageUp ? -1 : 1) * (shift ? 12 : 1), true);
        else if (choosing) return;
        else if (key === Qt.Key_Enter || key === Qt.Key_Return) {
            if (!event.isAutoRepeat) {
                if (!range || !calendar.complete) calendar.choose(calendar.cursor);
                if (calendar.complete) picker.accept();
            }
        } else {
            const day = Number(calendar.cursor.slice(8));
            const right = picker.mirrored ? -1 : 1;
            let next;
            switch (key) {
            case Qt.Key_Right: next = day + right; break;
            case Qt.Key_Left: next = day - right; break;
            case Qt.Key_Up: next = day - 7; break;
            case Qt.Key_Down: next = day + 7; break;
            case Qt.Key_Home: next = 1; break;
            case Qt.Key_End: next = calendar.days(month); break;
            default: return;
            }
            const s = calendar.shift(month, next);
            const previous = month;
            if (s) calendar.cursor = calendar.clamp(s);
            turn(previous);
            Qt.callLater(focusCurrent, true);
        }
        event.accepted = true;
    }

    component HeaderText: Text {
        property QtObject style: Typography.labelLarge
        font.family: style.family; font.pixelSize: style.pixelSize; font.weight: style.weight
        color: Theme.colors.onSurfaceVariant
        textFormat: Text.PlainText; elide: Text.ElideRight
        verticalAlignment: Text.AlignVCenter
    }
    Item {
        id: header
        visible: !root.docked
        width: parent.width
        // The heading, divider and navigation share one offset. Never animate
        // into space reserved for the last week or the action buttons.
        readonly property real limit: root.metrics.modalHeight - footer.height - (root.weeks + 2) * root.cell
        property real extent: root.full ? 128 : root.inputMode ? root.metrics.header : Math.min(root.metrics.header, limit)
        Behavior on extent { enabled: root.picker.opened; DateMotion { spatial: true } }
        height: root.docked ? 0 : root.range || root.inputMode ? extent : Math.min(extent, limit)
        IconButton {
            visible: root.full
            anchors.left: parent.left; anchors.leftMargin: 8; variant: "standard"; iconName: "close"; text: root.picker.cancelText
            onClicked: root.picker.reject()
        }
        Button {
            objectName: "dateSave"
            visible: root.full; enabled: root.ready
            anchors.right: parent.right; anchors.rightMargin: 8
            variant: "text"; text: root.picker.confirmText
            onClicked: root.picker.accept()
        }
        HeaderText {
            x: 24; y: root.full ? 48 : Math.min(16, parent.height - 76); width: parent.width - 48
            text: root.picker.label
        }
        HeaderText {
            anchors.left: parent.left; anchors.leftMargin: 24; y: parent.height - 56; height: 48; width: parent.width - 92
            opacity: root.calendarOpacity + root.inputOpacity
            style: root.range ? Typography.titleLarge : Typography.headlineLarge
            color: root.picker.headlineColor
            text: root.inputMode ? (root.range ? qsTr("Enter dates") : qsTr("Enter date"))
                : root.range ? (root.calendar.format(root.calendar.start) || qsTr("Start")) + " – " + (root.calendar.format(root.calendar.end) || qsTr("End"))
                : root.calendar.start ? root.calendar.describe(root.calendar.start, "ddd, MMM d") : qsTr("Select date")
        }
        IconButton {
            objectName: "dateSwitch"
            anchors.right: parent.right; anchors.rightMargin: 12
            y: parent.height - 56; variant: "standard"
            iconName: root.inputMode ? "calendar_today" : "edit"
            text: root.inputMode ? qsTr("Show calendar") : qsTr("Enter date")
            onClicked: root.switchMode(visualFocus)
        }
        Divider { width: parent.width; anchors.bottom: parent.bottom }
    }
    Row {
        id: fields
        objectName: "dateFields"
        enabled: root.inputMode
        opacity: root.inputOpacity
        visible: enabled || opacity > 0
        x: 24; y: header.height + 16; width: parent.width - 48; spacing: 8
        DateField {
            id: startField
            objectName: "dateStart"
            width: root.range ? (fields.width - fields.spacing) / 2 : fields.width
            calendar: root.calendar; label: root.range ? qsTr("Start date") : root.picker.label
            value: calendar.start
            onFinished: result => calendar.start = result
            onSubmitted: root.range ? endField.edit(true) : root.picker.accept()
        }
        DateField {
            id: endField
            objectName: "dateEnd"
            visible: root.range; width: startField.width
            calendar: root.calendar; label: qsTr("End date"); value: calendar.end
            onFinished: result => calendar.end = result
            onSubmitted: root.picker.accept()
        }
    }
    HeaderText {
        visible: root.inputMode && root.reversed
        x: fields.x; y: fields.y + fields.height
        text: qsTr("End date must not precede start date")
        color: Theme.colors.error; style: Typography.bodySmall
    }
    component Step: IconButton {
        required property int delta
        variant: "standard"
        enabled: !root.choosing && (delta < 0 ? root.month + delta >= root.calendar.firstMonth : root.month + delta <= root.calendar.lastMonth)
        iconName: (delta < 0) !== root.picker.mirrored ? "chevron_left" : "chevron_right"
        onClicked: root.moveTo(root.month + delta, visualFocus)
    }
    Row {
        id: nav
        anchors.horizontalCenter: parent.horizontalCenter
        y: header.height + (root.docked ? 8 : 0)
        enabled: !root.range && !root.inputMode
        opacity: root.calendarOpacity
        visible: !root.range && (enabled || opacity > 0)
        Step { objectName: "datePrev"; delta: -1; text: qsTr("Previous month (Page Up)"); visible: root.docked }
        Button {
            id: monthMenu
            objectName: "dateMonthMenu"
            enabled: !root.docked || !root.years
            variant: "text"; contentColor: Theme.colors.onSurfaceVariant
            text: root.docked ? root.picker.locale.monthName(root.month % 12, Locale.ShortFormat)
                : root.calendar.describe(root.calendar.iso(root.month, 1), "MMMM yyyy")
            iconName: root.choosing && (!root.docked || !root.years) ? "arrow_drop_up" : "arrow_drop_down"
            onClicked: root.showList(root.docked ? "months" : "years", visualFocus)
        }
        Item { width: root.docked ? 0 : Math.max(0, 5 * root.cell - monthMenu.width); height: 1 }
        Step { delta: -1; text: qsTr("Previous month (Page Up)"); visible: !root.docked }
        Step { objectName: "dateNext"; delta: 1; text: qsTr("Next month (Page Down)") }
        Step { delta: -12; text: qsTr("Previous year (Shift+Page Up)"); visible: root.docked }
        Button {
            objectName: "dateYearMenu"; visible: root.docked
            enabled: !root.choosing || root.years
            variant: "text"; contentColor: Theme.colors.onSurfaceVariant
            text: String(root.year); iconName: root.years ? "arrow_drop_up" : "arrow_drop_down"
            onClicked: root.showList("years", visualFocus)
        }
        Step { delta: 12; text: qsTr("Next year (Shift+Page Down)"); visible: root.docked }
    }
    Row {
        id: week
        enabled: root.showingDays
        opacity: root.dayOpacity
        visible: enabled || opacity > 0
        anchors.horizontalCenter: parent.horizontalCenter
        y: header.height + (root.range ? 0 : root.docked ? root.metrics.dockedHeader : root.cell)
        Repeater {
            model: 7
            delegate: HeaderText {
                id: weekday
                required property int index
                readonly property int day: (root.picker.locale.firstDayOfWeek + index) % 7
                width: root.cell; height: root.cell
                style: Typography.bodyLarge; color: root.picker.contentColor
                horizontalAlignment: Text.AlignHCenter
                text: root.picker.locale.dayName(day, Locale.NarrowFormat)
                Accessible.role: Accessible.ColumnHeader
                Accessible.name: root.picker.locale.dayName(day, Locale.LongFormat)
                HoverHandler { id: hover }
                Tooltip { target: weekday; text: weekday.Accessible.name; requested: hover.hovered }
            }
        }
    }
    ListView {
        id: pages
        objectName: "datePages"
        anchors.horizontalCenter: parent.horizontalCenter
        width: root.cell * 7; y: week.y + root.cell
        height: Math.max(0, root.height - y - (root.full ? 0 : footer.height))
        enabled: root.showingDays
        visible: enabled || opacity > 0
        property real offset: 0
        property real arrival: 1
        opacity: root.dayOpacity * arrival
        DateMotion { id: slide; target: pages; property: "offset"; to: 0; spatial: true }
        DateMotion { id: appear; target: pages; property: "arrival"; from: 0; to: 1 }
        clip: true
        // The panel moves by civil days; ListView would instead move by model index.
        keyNavigationEnabled: false
        orientation: root.range || root.docked ? ListView.Vertical : ListView.Horizontal
        snapMode: orientation === ListView.Vertical ? ListView.NoSnap : ListView.SnapOneItem
        boundsBehavior: Flickable.StopAtBounds
        model: !visible ? 0 : root.docked ? 1 : root.calendar.lastMonth - root.calendar.firstMonth + 1
        delegate: DateMonth {
            required property int index
            calendar: root.calendar
            monthIndex: root.docked ? root.month : root.calendar.firstMonth + index
            width: pages.width
            transform: Translate { x: pages.offset }
        }
        onMovementStarted: if (activeFocus) {
            // FocusScope would immediately restore its focused child.
            if (root.Window.window.activeFocusItem) root.Window.window.activeFocusItem.focus = false;
        }
        onMovementEnded: {
            if (!root.range && !root.docked) {
                const i = indexAt(contentX + width / 2, 1);
                if (i >= 0) root.calendar.jump(root.calendar.firstMonth + i);
            }
        }
    }
    GridView {
        id: choices
        objectName: "dateChoices"
        enabled: root.choosing
        visible: enabled || opacity > 0
        opacity: root.listOpacity
        property bool yearList: false
        anchors.horizontalCenter: parent.horizontalCenter
        width: root.cell * 7; y: week.y
        height: Math.max(0, root.height - y - (root.docked ? 16 : footer.height))
        clip: true; cellHeight: root.cell; cellWidth: root.docked ? width : width / 3
        model: visible ? yearList ? root.lastYear - root.firstYear + 1 : 12 : 0
        boundsBehavior: Flickable.StopAtBounds
        keyNavigationWraps: false
        delegate: DateCell {
            id: option
            listItem: root.docked
            required property int index
            calendar: root.calendar
            readonly property int target: choices.yearList ? (index + root.firstYear - 1) * 12 + root.month % 12 : (root.year - 1) * 12 + index
            enabled: choices.yearList || (target >= calendar.firstMonth && target <= calendar.lastMonth)
            objectName: "dateOption-" + index
            width: choices.cellWidth; yearCell: true
            activeFocusOnTab: activeFocus || GridView.isCurrentItem
            selected: root.month === target
            today: !root.docked && choices.yearList && index + root.firstYear === calendar.year(calendar.monthOf(calendar.today))
            text: choices.yearList ? String(index + root.firstYear) : root.picker.locale.monthName(index, Locale.LongFormat)
            onClicked: root.moveTo(target, visualFocus)
            MaterialSymbol {
                visible: root.docked && option.selected
                anchors.left: parent.left; anchors.leftMargin: 12; anchors.verticalCenter: parent.verticalCenter
                text: "check"; color: root.picker.contentColor; iconSize: 24
                Accessible.ignored: true
            }
            Keys.onReturnPressed: click()
            Keys.onEnterPressed: click()
        }
    }
    Row {
        id: footer
        enabled: !root.full && !(root.docked && root.choosing)
        opacity: root.range ? root.inputOpacity : root.docked ? root.dayOpacity : 1
        visible: enabled || opacity > 0
        anchors.right: parent.right; anchors.rightMargin: root.metrics.margin
        anchors.bottom: parent.bottom
        spacing: 8; height: 60
        Button { objectName: "dateCancel"; variant: "text"; text: root.picker.cancelText; onClicked: root.picker.reject() }
        Button { objectName: "dateConfirm"; variant: "text"; text: root.picker.confirmText; enabled: root.ready; onClicked: root.picker.accept() }
    }
}
