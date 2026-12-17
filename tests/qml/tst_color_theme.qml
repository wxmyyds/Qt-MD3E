import QtQuick
import QtTest
import MD3E.Color
import MD3E.Theme

TestCase {
    id: testCase
    name: "ColorTheme"

    function test_defaultsAreClavisPalette() {
        compare(ColorScheme.m3primary.toString(), "#88d0ec");
        compare(ColorScheme.m3surfaceContainer.toString(), "#1b2023");
        compare(ColorScheme.colPrimary.toString(), ColorScheme.m3primary.toString());
        compare(ColorScheme.sourceColor.toString(), "#669cb1");
    }

    function test_manualRoleOverrides() {
        ColorScheme.setRole("primary", "#123456");
        compare(ColorScheme.m3primary.toString(), "#123456");
        compare(ColorScheme.colPrimary.toString(), "#123456");
        ColorScheme.setRole("colLayer3", "#abcdef");
        compare(ColorScheme.colLayer3.toString(), "#abcdef");
        verify(!ColorScheme.setRole("nope", "#000000"));

        Theme.clearRoleOverrides();
        ColorScheme.clearOverrides();
        compare(ColorScheme.m3primary.toString(), "#88d0ec");
    }

    function test_themeSwitchLightDark() {
        Theme.setThemeMode("light");
        compare(Theme.dark, false);
        compare(ColorScheme.colPrimary.toString(), Theme.color("primary").toString());
        Theme.setThemeMode("dark");
        compare(Theme.dark, true);
    }
}
