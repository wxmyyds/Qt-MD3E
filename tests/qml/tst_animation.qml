import QtQuick
import QtTest
import MD3E.Theme
import MD3E.Animation

TestCase {
    name: "Animation"

    function test_themeTokens() {
        compare(Motion.curves, Appearance.curves);
        compare(Motion.durations, Appearance.durations);
        compare(Motion.interaction, Appearance.interaction);
    }
}
