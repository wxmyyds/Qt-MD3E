import QtQuick

QtObject {
    id: root
    property bool initialIsExpanded: false
    property bool isExpanded: initialIsExpanded

    function show() { isExpanded = true; }
    function dismiss() { isExpanded = false; }
}
