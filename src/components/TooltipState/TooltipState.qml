import QtQuick

QtObject {
    property bool initialIsVisible: false
    property bool isPersistent: false
    property bool isVisible: initialIsVisible

    function show() { isVisible = true; }
    function dismiss() { isVisible = false; }
}
