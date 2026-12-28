import QtQuick

QtObject {
    id: root

    property var initialSelectedDateMillis: undefined
    property var initialDisplayedMonthMillis: undefined
    property int initialDisplayMode: DisplayMode.Picker

    property var selectedDateMillis: null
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
        return Date.UTC(d.getUTCFullYear(), d.getUTCMonth(), d.getUTCDate());
    }

    Component.onCompleted: {
        const seed = selectedDateMillis !== null && selectedDateMillis !== undefined
            ? selectedDateMillis
            : initialSelectedDateMillis;
        if (seed !== null && seed !== undefined) {
            const norm = _normalizeDayUtc(seed);
            selectedDateMillis = norm;
            if (norm !== null && initialDisplayedMonthMillis === undefined) {
                const d = new Date(norm);
                displayedMonthMillis = Date.UTC(d.getUTCFullYear(), d.getUTCMonth(), 1);
            }
        }
        if (initialDisplayedMonthMillis !== undefined && initialDisplayedMonthMillis !== null) {
            const dm = new Date(Number(initialDisplayedMonthMillis));
            if (!Number.isNaN(dm.getTime()))
                displayedMonthMillis = Date.UTC(dm.getUTCFullYear(), dm.getUTCMonth(), 1);
        }
    }
}
