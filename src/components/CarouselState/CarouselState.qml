import QtQuick

QtObject {
    id: root
    property int initialItem: 0
    property var itemCount: 0

    readonly property int _count: Math.max(0, typeof itemCount === "function" ? Number(itemCount()) : Number(itemCount))
    property int _currentItem: initialItem
    property real _offsetFraction: 0
    property bool _scrolling: false

    readonly property int currentItem: _count > 0 ? Math.max(0, Math.min(_count - 1, _currentItem)) : 0
    readonly property real currentItemOffsetFraction: _offsetFraction
    readonly property bool isScrollInProgress: _scrolling

    signal _jumpRequested(int item, bool animated)

    function scrollToItem(item) {
        const target = _count > 0 ? Math.max(0, Math.min(_count - 1, Math.round(item))) : 0;
        _currentItem = target;
        _offsetFraction = 0;
        _jumpRequested(target, false);
    }

    function animateScrollToItem(item) {
        const target = _count > 0 ? Math.max(0, Math.min(_count - 1, Math.round(item))) : 0;
        _jumpRequested(target, true);
    }
}
