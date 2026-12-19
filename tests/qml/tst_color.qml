import QtQuick
import QtTest
import MD3E.Color

TestCase {
    name: "Color"

    function test_stringColors() {
        compare(ColorUtils.applyAlpha("#ff0000", 0.5).toString(), "#80ff0000");
        compare(ColorUtils.mix("red", "blue").toString(), "#800080");
        compare(ColorUtils.mix("red", "blue", 1).toString(), "#ff0000");
        compare(ColorUtils.mix(ColorScheme.colPrimary, "blue", 0).toString(), "#0000ff");
    }
}
