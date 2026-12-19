pragma Singleton
import QtQuick

// Package-level colour helpers for MD3E.Color. They operate on QColor values
// and do not depend on the live palette.
QtObject {
    id: root

    readonly property string name: "MD3E.Color"
    readonly property string version: "0.1.0"

    function mix(first, second, amount) {
        return ColorScheme.mix(first, second, amount === undefined ? 0.5 : amount);
    }

    function applyAlpha(color, alpha) {
        return ColorScheme.applyAlpha(color, alpha);
    }

    function roleNames() {
        return ColorScheme.roleNames;
    }
}
