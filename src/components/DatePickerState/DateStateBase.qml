import QtQuick

QtObject {
    property var initialDisplayedMonthMillis: undefined
    property int initialDisplayMode: DisplayMode.Picker
    property int displayMode: initialDisplayMode
    property real displayedMonthMillis: {
        const now = new Date();
        return Date.UTC(now.getFullYear(), now.getMonth(), 1);
    }
    property var yearRange: ({ first: 1900, last: 2100 })
    property SelectableDates selectableDates: SelectableDates {}
    property var locale: Qt.locale()

    property var _selectionStart: null
    property bool _initialized: false

    function _normalizeDayUtc(ms, monthStart = false) {
        if (ms === null || ms === undefined) return null;
        const date = new Date(Number(ms));
        if (Number.isNaN(date.getTime())) return null;
        // Mutate the UTC date: Date.UTC would reinterpret years 0–99 as 1900–1999.
        if (monthStart) date.setUTCDate(1);
        return date.setUTCHours(0, 0, 0, 0);
    }

    function _initializeMonth() {
        const month = _normalizeDayUtc(initialDisplayedMonthMillis ?? _selectionStart, true);
        if (month !== null) displayedMonthMillis = month;
        _initialized = true;
    }

    onDisplayModeChanged: {
        if (_initialized && _selectionStart != null)
            displayedMonthMillis = _normalizeDayUtc(_selectionStart, true);
    }
}
