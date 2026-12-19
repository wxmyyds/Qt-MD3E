import QtQuick
import QtTest
import MD3E.Color
import MD3E.Theme

TestCase {
    name: "ThemeStartup"

    function test_observeColdStart() {
        verify(ColorScheme.resetToDefaults(false));
        const snapshots = [];
        const observe = () => snapshots.push([Theme.dark, Theme.colors.dark, Theme.engineReady]);
        ColorScheme.roleValueChanged.connect(observe);
        try {
            compare(Theme.dark, true);
            compare(snapshots, [[true, true, true]]);
        } finally {
            ColorScheme.roleValueChanged.disconnect(observe);
        }
    }
}
