pragma Singleton
import QtQuick

QtObject {
    function inside(isAlwaysMinimized = false, minimizedAlignment = Qt.AlignLeft, expandedAlignment = Qt.AlignLeft) {
        return { mode: "inside", above: false, cutout: false, isAlwaysMinimized, minimizedAlignment, expandedAlignment };
    }
    function cutout(isAlwaysMinimized = false, minimizedAlignment = Qt.AlignLeft, expandedAlignment = Qt.AlignLeft) {
        return { mode: "cutout", above: false, cutout: true, isAlwaysMinimized, minimizedAlignment, expandedAlignment };
    }
    function above(alignment = Qt.AlignLeft) {
        return { mode: "above", above: true, cutout: false, isAlwaysMinimized: true, minimizedAlignment: alignment, expandedAlignment: alignment };
    }
}
