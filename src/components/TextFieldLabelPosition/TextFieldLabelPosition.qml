pragma Singleton
import QtQuick

QtObject {
    function inside(isAlwaysMinimized = false, minimizedAlignment = Qt.AlignLeft, expandedAlignment = Qt.AlignLeft) {
        return {above: false, isAlwaysMinimized, minimizedAlignment, expandedAlignment};
    }
    function above(alignment = Qt.AlignLeft) {
        return {above: true, isAlwaysMinimized: true, minimizedAlignment: alignment};
    }
}
