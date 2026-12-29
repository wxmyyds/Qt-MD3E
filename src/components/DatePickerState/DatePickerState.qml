import QtQuick

DateStateBase {
    property var initialSelectedDateMillis: undefined
    property var selectedDateMillis: null
    _selectionStart: selectedDateMillis

    Component.onCompleted: {
        const seed = selectedDateMillis ?? initialSelectedDateMillis;
        if (seed != null) selectedDateMillis = _normalizeDayUtc(seed);
        _initializeMonth();
    }
}
