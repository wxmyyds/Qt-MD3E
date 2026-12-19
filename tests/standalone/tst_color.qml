import QtQuick
import QtTest
import MD3E.Color

TestCase {
    name: "Color"

    readonly property color queried: ColorScheme.color("primary")

    function test_standalonePalette() {
        let rejected = false;
        try {
            ColorScheme.dark = false;
        } catch (error) {
            rejected = true;
        }
        verify(rejected);
        verify(ColorScheme.resetToDefaults(false));
        compare(ColorScheme.dark, false);
        compare(queried.toString(), "#09677f");
        compare(ColorScheme.primary.toString(), "#09677f");
        verify(ColorScheme.resetToDefaults(true));
        compare(ColorScheme.primary.toString(), "#88d0ec");
        compare(queried.toString(), "#88d0ec");
    }

    function test_standaloneRoles() {
        const names = ColorUtils.roleNames();
        compare(names.length, 46);
        verify(names.indexOf("onSurfaceVariant") >= 0);
        compare(names.indexOf("sourceColor"), -1);
        for (const name of names)
            compare(ColorScheme[name].toString(), ColorScheme.color(name).toString(), name);
    }

    function test_stringColors() {
        compare(ColorUtils.applyAlpha("#ff0000", 0.5).toString(), "#80ff0000");
        compare(ColorUtils.mix("red", "blue").toString(), "#800080");
        compare(ColorUtils.mix("red", "blue", 1).toString(), "#ff0000");
        compare(ColorUtils.mix(ColorScheme.primary, "blue", 0).toString(), "#0000ff");
    }
}
