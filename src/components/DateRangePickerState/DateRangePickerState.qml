import QtQuick

QtObject {
    id: root

    property var initialSelectedStartDateMillis: undefined
    property var initialSelectedEndDateMillis: undefined
    property var initialDisplayedMonthMillis: undefined
    property int initialDisplayMode: DisplayMode.Picker

    property var selectedStartDateMillis: null
    property var selectedEndDateMillis: null
    property real displayedMonthMillis: {
        const now = new Date();
        return Date.UTC(now.getFullYear(), now.getMonth(), 1);
    }
    property int displayMode: initialDisplayMode
    property var yearRange: ({ first: 1900, last: 2100 })
    property SelectableDates selectableDates: SelectableDates {}
    property var locale: Qt.locale()

    function _normalizeDayUtc(ms) {
        if (ms === null || ms === undefined || Number.isNaN(Number(ms))) return null;
        const d = new Date(Number(ms));
        if (Number.isNaN(d.getTime())) return null;
        return Date.UTC(d.getUTCFullYear(), d.getUTCMonth(), 1 > 0 ? d.getUTCDate() : 1);
    }

    function setSelection(startDateMillis, endDateMillis) {
        const s = _normalizeDayUtc(startDateMillis);
        const e = _normalizeDayUtc(endDateMillis);
        if (s !== null && e !== null && s > e)
            throw new RangeError("startDateMillis must be <= endDateMillis");
        selectedStartDateMillis = s;
        selectedEndDateMillis = e;
    }

    Component.onCompleted: {
        const rawS = selectedStartDateMillis !== null && selectedStartDateMillis !== undefined
            ? selectedStartDateMillis : initialSelectedStartDateMillis;
        const rawE = selectedEndDateMillis !== null && selectedEndDateMillis !== undefined
            ? selectedEndDateMillis : initialSelectedEndDateMillis;
        const s = _normalizeDayUtc(rawS);
        const e = _normalizeDayUtc(rawE);
        selectedStartDateMillis = s;
        selectedEndDateMillis = e;
        if (initialDisplayedMonthMillis !== undefined && initialDisplayedMonthMillis !== null) {
            const dm = new Date(Number(initialDisplayedMonthMillis));
            if (!Number.isNaN(dm.getTime()))
                displayedMonthMillis = Date.UTC(dm.getUTCFullYear(), dm.getUTCMonth(), 1);
        } else if (s !== null) {
            const d = new Date(s);
            displayedMonthMillis = Date.UTC(d.getUTCFullYear(), d.getUTCMonth(), 1);
        }
    }
}
