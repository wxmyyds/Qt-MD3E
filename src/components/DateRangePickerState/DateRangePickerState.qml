import QtQuick

DateStateBase {
    property var initialSelectedStartDateMillis: undefined
    property var initialSelectedEndDateMillis: undefined
    property var selectedStartDateMillis: null
    property var selectedEndDateMillis: null
    _selectionStart: selectedStartDateMillis

    function setSelection(startDateMillis, endDateMillis) {
        const s = _normalizeDayUtc(startDateMillis);
        const e = _normalizeDayUtc(endDateMillis);
        if (s !== null && e !== null && s > e)
            throw new RangeError("startDateMillis must be <= endDateMillis");
        selectedStartDateMillis = s;
        selectedEndDateMillis = e;
    }

    Component.onCompleted: {
        selectedStartDateMillis = _normalizeDayUtc(selectedStartDateMillis ?? initialSelectedStartDateMillis);
        selectedEndDateMillis = _normalizeDayUtc(selectedEndDateMillis ?? initialSelectedEndDateMillis);
        _initializeMonth();
    }
}
