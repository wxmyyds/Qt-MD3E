pragma Singleton
import QtQuick

// Package-level colour helpers for MD3E.Color. They operate on QColor values
// and do not depend on the live palette.
QtObject {
    id: root

    readonly property string name: "MD3E.Color"
    readonly property string version: "0.1.0"

    // Blends toward `first`; amount 0 returns `second`, amount 1 returns `first`.
    function mix(first, second, amount) {
        const a = Math.max(0, Math.min(1, amount === undefined ? 0.5 : amount));
        return Qt.rgba(a * first.r + (1 - a) * second.r,
                       a * first.g + (1 - a) * second.g,
                       a * first.b + (1 - a) * second.b,
                       a * first.a + (1 - a) * second.a);
    }

    function applyAlpha(color, alpha) {
        return Qt.rgba(color.r, color.g, color.b, Math.max(0, Math.min(1, alpha)));
    }

    function roleNames() {
        return ColorScheme.roleNames;
    }
}
