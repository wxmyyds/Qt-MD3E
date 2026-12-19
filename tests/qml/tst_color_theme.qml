import QtQuick
import QtTest
import MD3E.Color
import MD3E.Theme

TestCase {
    id: testCase
    name: "ColorTheme"

    function cleanup() {
        Theme.clearRoleOverrides();
        Theme.setThemeMode("dark");
    }

    function test_stringColors() {
        compare(ColorUtils.applyAlpha("#ff0000", 0.5).toString(), "#80ff0000");
        compare(ColorUtils.mix("red", "blue").toString(), "#800080");
        compare(ColorUtils.mix("red", "blue", 1).toString(), "#ff0000");
        compare(ColorUtils.mix(ColorScheme.colPrimary, "blue", 0).toString(), "#0000ff");
    }

    function test_stateColors() {
        compare(Appearance.interaction.hoverStateLayerOpacity, 0.08);
        compare(Appearance.interaction.pressedStateLayerOpacity, 0.10);
        compare(Appearance.interaction.rippleOpacity, Appearance.interaction.pressedStateLayerOpacity);
        compare(ColorScheme.colPrimaryHover.toString(), "#7dc4df");
        Theme.setThemeMode("light");
        compare(ColorScheme.colPrimaryHover.toString(), "#1d7389");
    }

    function test_overrideRoundTrip() {
        verify(Theme.setRole("m3primary", "#80112233"));
        compare(Theme.roleOverrides.primary, "#80112233");
        Theme.refresh();
        Theme.setThemeMode("light");
        compare(ColorScheme.colPrimary.toString(), "#80112233");
        Theme.clearRole("primary");
        compare(ColorScheme.colPrimary.toString(), "#09677f");
        ColorScheme.colPrimary = "#012345";
        compare(Theme.roleOverrides.colPrimary, "#012345");
        Theme.clearRoleOverrides();
        compare(ColorScheme.colPrimary.toString(), "#09677f");
    }

    function test_invalidBatchDoesNotMutatePalette() {
        verify(!Theme.setRoles({primary: "#453633", unknown: "#ffffff"}));
        compare(ColorScheme.colPrimary.toString(), "#88d0ec");
        verify(!Theme.setRole("m3Primary", "#000000"));
        compare(Object.keys(Theme.roleOverrides).length, 0);
        Theme.refresh();
        compare(ColorScheme.colPrimary.toString(), "#88d0ec");
    }

    function test_sourceOverride() {
        verify(Theme.setRoles({sourceColor: "#80445566", on_primary: "#121212"}));
        compare(ColorScheme.sourceColor.toString(), "#80445566");
        Theme.refresh();
        compare(Theme.color("source_color").toString(), "#80445566");
        Theme.clearRole("source_color");
        compare(ColorScheme.sourceColor.toString(), "#669cb1");
        compare(Theme.color("on_primary").toString(), "#121212");
    }

    function test_defaultsFollowThemeMode() {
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
        compare(ColorScheme.m3primary.toString(), "#88d0ec");
    }

    function test_staticEngine() {
        verify(Theme.setColorEngineName("static"));
        Theme.setDynamicColor(true);
        compare(Theme.dynamicColor, false);
        compare(Theme.engineName, "static");
        Theme.reset();
    }

    function test_themeSwitchLightDark() {
        Theme.setThemeMode("light");
        compare(Theme.dark, false);
        compare(ColorScheme.colPrimary.toString(), Theme.color("primary").toString());
        Theme.setThemeMode("dark");
        compare(Theme.dark, true);
    }
}
