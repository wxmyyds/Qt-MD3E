pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import MD3E.Icons
import MD3E.Theme

FocusScope {
    id: root

    property bool _isRange: false
    property DateStateBase _stateObj: null
    property DatePickerFormatter dateFormatter: DatePickerDefaults.dateFormatter()
    property DatePickerColors colors: DatePickerDefaults.colors()
    property Component title: null
    property Component headline: null
    property bool showModeToggle: true

    readonly property QtObject _spec: Appearance.datePicker
    readonly property var _locale: _stateObj?.locale ?? Qt.locale()
    readonly property int _firstYear: _stateObj?.yearRange?.first ?? 1900
    readonly property int _lastYear: _stateObj?.yearRange?.last ?? 2100
    readonly property int _firstMonth: (_firstYear - 1) * 12
    readonly property int _lastMonth: (_lastYear - 1) * 12 + 11
    readonly property bool _inputMode: (_stateObj?.displayMode ?? DisplayMode.Picker) === DisplayMode.Input
    property bool _yearMode: false

    readonly property real _todayUtc: {
        const now = new Date();
        return Date.UTC(now.getFullYear(), now.getMonth(), now.getDate());
    }
    readonly property int _todayYear: new Date(_todayUtc).getUTCFullYear()

    readonly property int _displayedMonthIdx: {
        const ms = _stateObj?.displayedMonthMillis ?? _todayUtc;
        const d = new Date(ms);
        const idx = (d.getUTCFullYear() - 1) * 12 + d.getUTCMonth();
        return Math.max(_firstMonth, Math.min(_lastMonth, idx));
    }
    readonly property int _displayedYear: Math.floor(_displayedMonthIdx / 12) + 1
    readonly property int _displayedMonth0: _displayedMonthIdx % 12

    readonly property var _startMs: _stateObj?._selectionStart ?? null
    readonly property var _endMs: _isRange ? (_stateObj?.selectedEndDateMillis ?? null) : null

    function _daysInMonth(monthIdx) {
        const y = Math.floor(monthIdx / 12) + 1;
        const m = monthIdx % 12;
        const leap = y % 4 === 0 && (y % 100 !== 0 || y % 400 === 0);
        return [31, leap ? 29 : 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31][m];
    }

    function _firstDayOffset(monthIdx) {
        const dow = new Date(_utcFor(monthIdx, 1)).getUTCDay();
        const firstDow = _locale.firstDayOfWeek % 7;
        return (dow - firstDow + 7) % 7;
    }

    function _utcFor(monthIdx, day1) {
        const date = new Date(0);
        return date.setUTCFullYear(Math.floor(monthIdx / 12) + 1, monthIdx % 12, day1);
    }

    function _isAllowed(utcMs) {
        if (utcMs === null || utcMs === undefined) return false;
        const d = new Date(utcMs);
        const y = d.getUTCFullYear();
        if (y < _firstYear || y > _lastYear) return false;
        const sel = _stateObj?.selectableDates;
        if (sel) {
            if (!sel.isSelectableYear(y)) return false;
            if (!sel.isSelectableDate(utcMs)) return false;
        }
        return true;
    }

    function _isYearAllowed(y) {
        if (y < _firstYear || y > _lastYear) return false;
        const sel = _stateObj?.selectableDates;
        return sel ? sel.isSelectableYear(y) : true;
    }

    function _setDisplayedMonth(monthIdx) {
        if (!_stateObj) return;
        const clamped = Math.max(_firstMonth, Math.min(_lastMonth, monthIdx));
        _stateObj.displayedMonthMillis = _utcFor(clamped, 1);
    }

    function _pickDay(utcMs) {
        if (!_stateObj || !_isAllowed(utcMs)) return;
        if (!_isRange) {
            _stateObj.selectedDateMillis = utcMs;
        } else {
            const s = _stateObj.selectedStartDateMillis;
            const e = _stateObj.selectedEndDateMillis;
            if (s !== null && s !== undefined && (e === null || e === undefined) && utcMs >= s) {
                _stateObj.setSelection(s, utcMs);
            } else {
                _stateObj.setSelection(utcMs, null);
            }
        }
    }

    function _navigateDay(event, utcMs) {
        if (event.modifiers & (Qt.ControlModifier | Qt.AltModifier | Qt.MetaModifier)) return;
        const date = new Date(utcMs);
        const month = (date.getUTCFullYear() - 1) * 12 + date.getUTCMonth();
        const day = date.getUTCDate();
        const right = LayoutMirroring.enabled ? -1 : 1;
        let step = 0;
        let target = month;
        let number = day;
        switch (event.key) {
        case Qt.Key_Left: step = -right; break;
        case Qt.Key_Right: step = right; break;
        case Qt.Key_Up: step = -7; break;
        case Qt.Key_Down: step = 7; break;
        case Qt.Key_Home: number = 1; break;
        case Qt.Key_End: number = _daysInMonth(month); break;
        case Qt.Key_PageUp:
        case Qt.Key_PageDown:
            target += (event.key === Qt.Key_PageUp ? -1 : 1) * (event.modifiers & Qt.ShiftModifier ? 12 : 1);
            number = Math.min(day, _daysInMonth(target));
            break;
        default: return;
        }
        event.accepted = true;
        if (step) {
            // Move through disabled dates without ever selecting them.
            do {
                date.setUTCDate(date.getUTCDate() + step);
                target = (date.getUTCFullYear() - 1) * 12 + date.getUTCMonth();
                if (target < _firstMonth || target > _lastMonth) return;
            } while (!_isAllowed(date.getTime()));
            number = date.getUTCDate();
        } else if (target < _firstMonth || target > _lastMonth || !_isAllowed(_utcFor(target, number))) {
            return;
        }

        let grid = singleMonthLoader.item;
        if (_isRange) {
            const index = target - _firstMonth;
            if (!rangeMonthList.itemAtIndex(index)) {
                rangeMonthList.positionViewAtIndex(index, ListView.Beginning);
                rangeMonthList.forceLayout();
            }
            grid = rangeMonthList.itemAtIndex(index)?.grid;
        } else if (_displayedMonthIdx !== target) {
            _setDisplayedMonth(target);
        }
        grid?.button(number)?.forceActiveFocus(Qt.TabFocusReason);
    }

    function _revealDay(button) {
        for (let view = button.parent; view; view = view.parent) {
            if (!(view instanceof Flickable) || view.contentHeight <= view.height) continue;
            const y = button.mapToItem(view, 0, 0).y;
            if (y < 0) view.contentY += y;
            else if (y + button.height > view.height) view.contentY += y + button.height - view.height;
            if (view === rangeMonthList) rangeMonthList.publishMonth();
        }
    }

    function _formatIsoInput(utcMs) {
        if (utcMs === null || utcMs === undefined) return "";
        const d = new Date(utcMs);
        const y = String(d.getUTCFullYear()).padStart(4, "0");
        const m = String(d.getUTCMonth() + 1).padStart(2, "0");
        const day = String(d.getUTCDate()).padStart(2, "0");
        return y + "-" + m + "-" + day;
    }

    function _parseInput(raw) {
        const s = (raw || "").trim();
        if (!s) return { empty: true, valid: true, ms: null };
        const m = s.match(/^(\d{4})[-/.](\d{1,2})[-/.](\d{1,2})$/);
        if (!m) return { empty: false, valid: false, ms: null };
        const y = Number(m[1]), mo = Number(m[2]), da = Number(m[3]);
        if (mo < 1 || mo > 12 || y < 1) return { empty: false, valid: false, ms: null };
        const idx = (y - 1) * 12 + (mo - 1);
        if (da < 1 || da > _daysInMonth(idx)) return { empty: false, valid: false, ms: null };
        const utc = _utcFor(idx, da);
        if (!_isAllowed(utc)) return { empty: false, valid: false, ms: null };
        return { empty: false, valid: true, ms: utc };
    }

    readonly property real _headerHeight: _isRange ? _spec.rangeHeader : _spec.header
    implicitWidth: _spec.width
    implicitHeight: _inputMode ? (_headerHeight + 116) : (_headerHeight + (_isRange ? 360 : 388))
    Layout.minimumWidth: 280
    // Range months and years already scroll internally. Keep room for at least one row.
    Layout.minimumHeight: _inputMode || (!_isRange && !_yearMode) ? implicitHeight
        : _headerHeight + (_isRange ? weekdayRow.height + 40 + _spec.cell : monthNavRow.height + yearGrid.cellHeight)
    Accessible.role: Accessible.Grouping
    LayoutMirroring.childrenInherit: true

    Rectangle {
        objectName: "datePickerContainer"
        anchors.fill: parent
        // A dialog owns its surface, even when a Loader wraps the calendar.
        // An explicit panel color may differ, but must follow its top corners.
        readonly property Item dialog: {
            for (let host = root.parent; host; host = host.parent) {
                if ("_datePickerDialog" in host) return host._datePickerDialog;
            }
            return null;
        }
        color: root.colors.containerColor
        visible: !dialog || !Qt.colorEqual(color, dialog.colors.containerColor)
        topLeftRadius: dialog ? dialog.shape : 0
        topRightRadius: topLeftRadius
    }

    // Header (Title + Headline + Mode toggle + Divider)
    Item {
        id: headerArea
        objectName: "datePickerHeader"
        width: parent.width
        height: root._headerHeight

        Loader {
            id: titleSlot
            objectName: "datePickerTitle"
            x: 24
            y: 16
            width: Math.max(0, parent.width - 48)
            sourceComponent: root.title ? root.title : defaultTitle
        }

        Component {
            id: defaultTitle
            Text {
                text: root._isRange ? qsTr("Select dates") : qsTr("Select date")
                font.family: Typography.labelLarge.family
                font.pixelSize: Typography.labelLarge.pixelSize
                font.weight: Typography.labelLarge.weight
                color: root.colors.titleContentColor
                elide: Text.ElideRight
            }
        }

        Loader {
            id: headlineSlot
            objectName: "datePickerHeadline"
            x: 24
            y: parent.height - 52
            width: Math.max(0, parent.width - (root.showModeToggle ? 88 : 48))
            height: 40
            sourceComponent: root.headline ? root.headline : defaultHeadline
        }

        Component {
            id: defaultHeadline
            Text {
                verticalAlignment: Text.AlignVCenter
                font.family: (root._isRange ? Typography.titleLarge : Typography.headlineLarge).family
                font.pixelSize: (root._isRange ? Typography.titleLarge : Typography.headlineLarge).pixelSize
                font.weight: (root._isRange ? Typography.titleLarge : Typography.headlineLarge).weight
                color: root.colors.headlineContentColor
                elide: Text.ElideRight
                text: {
                    if (root._isRange) {
                        const s = root._startMs !== null
                            ? root.dateFormatter.formatDate(root._startMs, root._locale, false) : qsTr("Start date");
                        const e = root._endMs !== null
                            ? root.dateFormatter.formatDate(root._endMs, root._locale, false) : qsTr("End date");
                        return s + " – " + e;
                    }
                    if (root._startMs !== null)
                        return root.dateFormatter.formatDate(root._startMs, root._locale, false);
                    return root._inputMode ? qsTr("Entered date") : qsTr("Select date");
                }
            }
        }

        IconButton {
            objectName: "dateModeToggle"
            visible: root.showModeToggle
            anchors.right: parent.right
            anchors.rightMargin: 12
            y: parent.height - 56
            colors: IconButtonDefaults.iconButtonColors({ contentColor: root.colors.navigationContentColor })
            Accessible.name: root._inputMode ? qsTr("Switch to calendar mode") : qsTr("Switch to text input mode")
            onClick: () => {
                if (!root._stateObj) return;
                root._yearMode = false;
                root._stateObj.displayMode = root._inputMode ? DisplayMode.Picker : DisplayMode.Input;
            }
            MaterialSymbol {
                text: root._inputMode ? "calendar_today" : "edit"
            }
        }

        HorizontalDivider {
            anchors.bottom: parent.bottom
            width: parent.width
            color: root.colors.dividerColor
        }
    }

    Row {
        id: inputBody
        objectName: "dateInputBody"
        spacing: 12
        visible: root._inputMode
        x: 24
        y: headerArea.height + 16
        width: Math.max(0, parent.width - 48)

        // Draft text must survive an invalid edit even though the public selection is cleared.
        property bool syncing: false
        function restore() {
            if (syncing || !root._inputMode) return;
            syncing = true;
            startTextState.text = root._formatIsoInput(root._startMs);
            endTextState.text = root._formatIsoInput(root._endMs);
            startTextState.invalid = false;
            endTextState.invalid = false;
            syncing = false;
        }
        function edit(startChanged) {
            if (syncing || !root._inputMode || !root._stateObj) return;
            const start = root._parseInput(startTextState.text);
            const end = root._parseInput(endTextState.text);
            const reversed = start.ms !== null && end.ms !== null && start.ms > end.ms;
            startTextState.invalid = !start.valid || (reversed && startChanged);
            endTextState.invalid = !end.valid || (reversed && !startChanged);
            const first = startTextState.invalid ? null : start.ms;
            syncing = true;
            if (root._isRange)
                root._stateObj.setSelection(first, first === null || endTextState.invalid ? null : end.ms);
            else
                root._stateObj.selectedDateMillis = first;
            syncing = false;
        }
        // Seed the text before creating the editors. Their outline canvases need to be
        // ready before the first frame of a switch from calendar to input mode.
        Component.onCompleted: {
            restore();
            fields.model = root._isRange ? 2 : 1;
            forceLayout();
        }
        Connections {
            target: root
            function on_InputModeChanged() { inputBody.restore(); }
            function on_StartMsChanged() { inputBody.restore(); }
            function on_EndMsChanged() { inputBody.restore(); }
        }
        QtObject {
            id: startTextState
            property string text
            property bool invalid: false
            onTextChanged: inputBody.edit(true)
        }
        QtObject {
            id: endTextState
            property string text
            property bool invalid: false
            onTextChanged: inputBody.edit(false)
        }

        Repeater {
            id: fields
            delegate: OutlinedTextField {
                id: field
                required property int index
                readonly property bool isStart: index === 0
                objectName: isStart ? "dateStartField" : "dateEndField"
                width: root._isRange ? (inputBody.width - inputBody.spacing) / 2 : inputBody.width
                state: isStart ? startTextState : endTextState
                colors: root.colors.dateTextFieldColors
                isError: isStart ? startTextState.invalid : endTextState.invalid
                lineLimits: TextFieldLineLimits.SingleLine
                label: Text {
                    text: !root._isRange ? qsTr("Date") : field.isStart ? qsTr("Start date") : qsTr("End date")
                }
                placeholder: Text { text: "YYYY-MM-DD" }
                supportingText: Text {
                    text: !field.isError ? "YYYY-MM-DD" : field.isStart ? qsTr("Use YYYY-MM-DD") : qsTr("Invalid range")
                }
            }
        }
    }

    // Load a complete row or grid so the first click already has laid-out targets.
    // Keep the buttons when switching modes instead of rebuilding them each time.
    component CalendarLoader: Loader {
        required property bool selected
        visible: selected
        active: false
        onSelectedChanged: if (selected) active = true
    }

    CalendarLoader {
        id: monthNavRow
        objectName: "dateMonthNav"
        selected: !root._inputMode && !root._isRange
        y: headerArea.height
        width: parent.width
        height: 56

        sourceComponent: Item {
            TextButton {
                objectName: "dateYearMenuButton"
                anchors.left: parent.left
                anchors.leftMargin: 12
                anchors.verticalCenter: parent.verticalCenter
                colors: ButtonDefaults.textButtonColors({ contentColor: root.colors.subheadContentColor })
                onClick: () => { root._yearMode = !root._yearMode; }
                Text {
                    text: root.dateFormatter.formatMonthYear(root._utcFor(root._displayedMonthIdx, 1), root._locale)
                }
                MaterialSymbol {
                    text: root._yearMode ? "arrow_drop_up" : "arrow_drop_down"
                    iconSize: 18
                }
            }

            Row {
                visible: !root._yearMode
                anchors.right: parent.right
                anchors.rightMargin: 12
                anchors.verticalCenter: parent.verticalCenter

                IconButton {
                    objectName: "datePrevMonth"
                    enabled: root._displayedMonthIdx > root._firstMonth
                    colors: IconButtonDefaults.iconButtonColors({ contentColor: root.colors.navigationContentColor })
                    Accessible.name: qsTr("Previous month")
                    onClick: () => root._setDisplayedMonth(root._displayedMonthIdx - 1)
                    MaterialSymbol { text: root.LayoutMirroring.enabled ? "chevron_right" : "chevron_left" }
                }

                IconButton {
                    objectName: "dateNextMonth"
                    enabled: root._displayedMonthIdx < root._lastMonth
                    colors: IconButtonDefaults.iconButtonColors({ contentColor: root.colors.navigationContentColor })
                    Accessible.name: qsTr("Next month")
                    onClick: () => root._setDisplayedMonth(root._displayedMonthIdx + 1)
                    MaterialSymbol { text: root.LayoutMirroring.enabled ? "chevron_left" : "chevron_right" }
                }
            }
        }
    }

    // Weekday Header Row
    CalendarLoader {
        id: weekdayRow
        objectName: "dateWeekdays"
        selected: !root._inputMode && !root._yearMode
        anchors.horizontalCenter: parent.horizontalCenter
        y: headerArea.height + (root._isRange ? 0 : monthNavRow.height)
        sourceComponent: Row {
            Repeater {
                model: 7
                delegate: Text {
                    required property int index
                    readonly property int dow: (root._locale.firstDayOfWeek + index) % 7
                    width: root._spec.cell
                    height: 40
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    font.family: Typography.bodyLarge.family
                    font.pixelSize: Typography.bodyLarge.pixelSize
                    color: root.colors.weekdayContentColor
                    text: root._locale.dayName(dow, Locale.NarrowFormat)
                    Accessible.role: Accessible.ColumnHeader
                    Accessible.name: root._locale.dayName(dow, Locale.LongFormat)
                }
            }
        }
    }

    // Day Cell Component
    component DayButton: T.AbstractButton {
        id: cellBtn
        required property real utcMs
        required property int dayNumber
        required property bool inMonth
        readonly property bool isToday: inMonth && utcMs === root._todayUtc
        readonly property bool isSelected: inMonth && (utcMs === root._startMs || (root._isRange && utcMs === root._endMs))
        readonly property bool isBetween: inMonth && root._isRange && root._startMs !== null && root._endMs !== null
            && utcMs >= root._startMs && utcMs <= root._endMs

        visible: inMonth
        enabled: inMonth && root._isAllowed(utcMs)
        width: root._spec.cell
        height: root._spec.cell
        hoverEnabled: true
        focusPolicy: Qt.StrongFocus
        text: String(dayNumber)
        Accessible.role: Accessible.Button
        Accessible.selected: isSelected
        Accessible.name: inMonth ? root.dateFormatter.formatDate(utcMs, root._locale, true) : ""

        HoverHandler { enabled: cellBtn.enabled; cursorShape: Qt.PointingHandCursor }
        onClicked: root._pickDay(utcMs)
        onPressed: cellRipple.startAt(dayFace.width / 2, dayFace.height / 2)
        onReleased: cellRipple.finish()
        onCanceled: cellRipple.clear()
        Keys.onPressed: event => root._navigateDay(event, utcMs)
        Keys.onReturnPressed: click()
        Keys.onEnterPressed: click()
        onActiveFocusChanged: if (activeFocus && visualFocus) root._revealDay(cellBtn)

        readonly property color inkColor: {
            if (!enabled) return isSelected ? root.colors.disabledSelectedDayContentColor : root.colors.disabledDayContentColor;
            if (isSelected) return root.colors.selectedDayContentColor;
            if (isBetween) return root.colors.dayInSelectionRangeContentColor;
            if (isToday) return root.colors.todayContentColor;
            return root.colors.dayContentColor;
        }

        background: Item {
            Rectangle {
                visible: cellBtn.isBetween && root._startMs !== root._endMs
                anchors.verticalCenter: parent.verticalCenter
                height: root._spec.indicator
                width: cellBtn.isSelected ? parent.width / 2 : parent.width
                x: cellBtn.isSelected && ((cellBtn.utcMs === root._startMs) !== root.LayoutMirroring.enabled) ? parent.width / 2 : 0
                color: root.colors.dayInSelectionRangeContainerColor
            }

            Rectangle {
                id: dayFace
                anchors.centerIn: parent
                width: root._spec.indicator
                height: root._spec.indicator
                radius: height / 2
                color: !cellBtn.isSelected ? "transparent"
                    : (cellBtn.enabled ? root.colors.selectedDayContainerColor : root.colors.disabledSelectedDayContainerColor)
                border.width: cellBtn.isToday && !cellBtn.isSelected ? root._spec.outlineWidth : 0
                border.color: root.colors.todayDateBorderColor

                StateLayer {
                    anchors.fill: parent
                    layerRadius: dayFace.radius
                    hovered: cellBtn.enabled && cellBtn.hovered
                    focused: cellBtn.enabled && cellBtn.visualFocus
                    color: cellBtn.inkColor
                }
                RippleEffect {
                    id: cellRipple
                    anchors.fill: parent
                    shapeRadius: dayFace.radius
                    enabled: cellBtn.enabled
                    color: cellBtn.inkColor
                }
                Rectangle {
                    visible: cellBtn.enabled && cellBtn.visualFocus
                    anchors.fill: parent
                    anchors.margins: -3
                    radius: height / 2
                    color: "transparent"
                    border.width: root._spec.focusThickness
                    border.color: Theme.colors.secondary
                }
            }
        }

        contentItem: Text {
            text: cellBtn.text
            color: cellBtn.inkColor
            font.family: Typography.bodyLarge.family
            font.pixelSize: Typography.bodyLarge.pixelSize
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            Accessible.ignored: true
        }
    }

    component MonthGrid: Grid {
        id: grid
        required property int monthIndex
        readonly property int offset: root._firstDayOffset(monthIndex)
        readonly property int totalDays: root._daysInMonth(monthIndex)
        property int cellCount: Math.ceil((offset + totalDays) / 7) * 7
        columns: 7
        function button(day) { return cells.itemAt(offset + day - 1)?.button; }

        Repeater {
            id: cells
            model: grid.cellCount
            delegate: Item {
                required property int index
                readonly property int dayNum: index - grid.offset + 1
                readonly property bool inside: dayNum >= 1 && dayNum <= grid.totalDays
                // Qt 6.8 can misresolve an alias inside an inline component's delegate.
                readonly property DayButton button: dayCell
                width: root._spec.cell
                height: root._spec.cell

                DayButton {
                    id: dayCell
                    objectName: !inMonth ? "" : root._isRange ? "rangeDay-" + utcMs : "day-" + dayNumber
                    inMonth: parent.inside
                    dayNumber: Math.max(1, parent.dayNum)
                    utcMs: inMonth ? root._utcFor(grid.monthIndex, dayNumber) : 0
                }
            }
        }
    }

    CalendarLoader {
        id: singleMonthLoader
        selected: !root._inputMode && !root._yearMode && !root._isRange
        anchors.horizontalCenter: parent.horizontalCenter
        y: weekdayRow.y + weekdayRow.height
        sourceComponent: MonthGrid {
            objectName: "dateMonthGrid"
            monthIndex: root._displayedMonthIdx
            cellCount: 42
        }
    }

    // Vertical continuous months (DateRangePicker)
    ListView {
        id: rangeMonthList
        objectName: "dateRangeMonthList"
        visible: !root._inputMode && root._isRange
        anchors.horizontalCenter: parent.horizontalCenter
        y: weekdayRow.y + weekdayRow.height
        width: root._spec.cell * 7
        height: Math.max(0, root.height - y)
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        keyNavigationEnabled: false
        currentIndex: -1
        model: visible ? root._lastMonth - root._firstMonth + 1 : 0
        readonly property int requestedIndex: root._displayedMonthIdx - root._firstMonth
        property bool ready: false
        function firstMonth() { return indexAt(width / 2, contentY + 0.5); }
        function showMonth() {
            if (!ready || !visible || !count) return;
            forceLayout();
            if (firstMonth() !== requestedIndex) {
                cancelFlick();
                positionViewAtIndex(requestedIndex, ListView.Beginning);
            }
        }
        function publishMonth() {
            if (!ready || !visible) return;
            const index = firstMonth();
            if (index >= 0 && index !== requestedIndex) root._setDisplayedMonth(root._firstMonth + index);
        }
        Component.onCompleted: { ready = true; showMonth(); }
        onVisibleChanged: if (visible) Qt.callLater(showMonth)
        onRequestedIndexChanged: showMonth()
        onContentYChanged: if (moving) publishMonth()
        onMovementEnded: publishMonth()

        delegate: Column {
            id: monthBlock
            required property int index
            readonly property int mIdx: root._firstMonth + index
            readonly property alias grid: monthDays
            width: rangeMonthList.width

            Text {
                width: parent.width
                height: 40
                leftPadding: 12
                verticalAlignment: Text.AlignVCenter
                font.family: Typography.titleSmall.family
                font.pixelSize: Typography.titleSmall.pixelSize
                font.weight: Typography.titleSmall.weight
                color: root.colors.subheadContentColor
                text: root.dateFormatter.formatMonthYear(root._utcFor(monthBlock.mIdx, 1), root._locale)
            }

            MonthGrid {
                id: monthDays
                monthIndex: monthBlock.mIdx
            }
        }
    }

    // Year selection grid (3 columns, 72x36 pills, 16dp vertical gap -> cellHeight 52)
    GridView {
        id: yearGrid
        objectName: "dateYearGrid"
        visible: !root._inputMode && root._yearMode && !root._isRange
        anchors.horizontalCenter: parent.horizontalCenter
        y: monthNavRow.y + monthNavRow.height
        width: root._spec.cell * 7
        height: Math.max(0, root.height - y)
        clip: true
        cellWidth: width / 3
        cellHeight: 52
        boundsBehavior: Flickable.StopAtBounds
        model: visible ? (root._lastYear - root._firstYear + 1) : 0
        onVisibleChanged: {
            if (visible) {
                forceLayout();
                positionViewAtIndex(Math.max(0, root._displayedYear - root._firstYear), GridView.Center);
            }
        }

        HorizontalDivider {
            width: parent.width
            color: root.colors.dividerColor
        }

        delegate: Item {
            id: yrCell
            required property int index
            readonly property int yearVal: root._firstYear + index
            readonly property bool isCurrentYear: yearVal === root._todayYear
            readonly property bool isSelectedYear: yearVal === root._displayedYear
            width: yearGrid.cellWidth
            height: yearGrid.cellHeight

            T.AbstractButton {
                id: yearBtn
                objectName: "dateYear-" + yrCell.yearVal
                anchors.centerIn: parent
                width: root._spec.yearWidth
                height: root._spec.yearHeight
                enabled: root._isYearAllowed(yrCell.yearVal)
                hoverEnabled: true
                focusPolicy: Qt.StrongFocus
                text: String(yrCell.yearVal)
                HoverHandler { enabled: yearBtn.enabled; cursorShape: Qt.PointingHandCursor }
                onClicked: {
                    root._setDisplayedMonth((yrCell.yearVal - 1) * 12 + root._displayedMonth0);
                    root._yearMode = false;
                }
                onPressed: yrRipple.startAt(width / 2, height / 2)
                onReleased: yrRipple.finish()
                onCanceled: yrRipple.clear()

                readonly property color yrInk: !enabled
                    ? (yrCell.isSelectedYear ? root.colors.disabledSelectedYearContentColor : root.colors.disabledYearContentColor)
                    : yrCell.isSelectedYear ? root.colors.selectedYearContentColor
                    : yrCell.isCurrentYear ? root.colors.currentYearContentColor
                    : root.colors.yearContentColor

                background: Rectangle {
                    radius: height / 2
                    color: !yrCell.isSelectedYear ? "transparent"
                        : (yearBtn.enabled ? root.colors.selectedYearContainerColor : root.colors.disabledSelectedYearContainerColor)
                    border.width: yrCell.isCurrentYear && !yrCell.isSelectedYear ? root._spec.outlineWidth : 0
                    border.color: root.colors.todayDateBorderColor

                    StateLayer {
                        anchors.fill: parent
                        layerRadius: parent.radius
                        hovered: yearBtn.enabled && yearBtn.hovered
                        focused: yearBtn.enabled && yearBtn.visualFocus
                        color: yearBtn.yrInk
                    }
                    RippleEffect {
                        id: yrRipple
                        anchors.fill: parent
                        shapeRadius: parent.radius
                        enabled: yearBtn.enabled
                        color: yearBtn.yrInk
                    }
                }
                contentItem: Text {
                    text: yearBtn.text
                    color: yearBtn.yrInk
                    font.family: Typography.bodyLarge.family
                    font.pixelSize: Typography.bodyLarge.pixelSize
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    Accessible.ignored: true
                }
            }
        }
    }
}
