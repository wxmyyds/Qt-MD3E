import QtQuick

QtObject {
    property var isSelectableDateFn: null
    property var isSelectableYearFn: null

    function isSelectableDate(utcTimeMillis) {
        return typeof isSelectableDateFn === "function" ? !!isSelectableDateFn(utcTimeMillis) : true;
    }

    function isSelectableYear(year) {
        return typeof isSelectableYearFn === "function" ? !!isSelectableYearFn(year) : true;
    }
}
