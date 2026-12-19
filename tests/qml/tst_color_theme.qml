import QtQuick
import QtTest
import MD3E.Color
import MD3E.Theme

TestCase {
    name: "ColorTheme"

    function cleanup() {
        Theme.reset();
    }

    function test_interactionTokens() {
        compare(Appearance.interaction.hoverStateLayerOpacity, 0.08);
        compare(Appearance.interaction.focusStateLayerOpacity, 0.10);
        compare(Appearance.interaction.pressedStateLayerOpacity, 0.10);
        compare(Appearance.interaction.draggedStateLayerOpacity, 0.16);
        compare(Appearance.interaction.rippleOpacity, Appearance.interaction.pressedStateLayerOpacity);
    }

    function test_publicRoles() {
        const names = Theme.colors.roleNames;
        compare(names.length, 46);
        compare(Object.keys(Theme.colors.roles()).length, 46);
        for (const name of names) {
            verify(/^[a-z][a-zA-Z]*$/.test(name), name);
            compare(Theme.colors[name].toString(), Theme.color(name).toString(), name);
            compare(Theme.colors[name].toString(), ColorScheme[name].toString(), name);
        }
        compare(Theme.colors.primary.toString(), "#88d0ec");
        compare(Theme.colors.surfaceContainer.toString(), "#1b2023");
        compare(Theme.colors.onSurfaceVariant.toString(), "#bfc8cc");
        compare(Theme.colors.scrim.toString(), "#000000");
        compare(Theme.colors.shadow.toString(), "#000000");
    }

    function test_overrideRoundTrip() {
        verify(Theme.setRoles({primary: "#80112233", onPrimary: "#121212"}));
        compare(Theme.roleOverrides.primary, "#80112233");
        compare(Theme.roleOverrides.onPrimary, "#121212");
        Theme.refresh();
        Theme.setThemeMode("light");
        compare(Theme.colors.primary.toString(), "#80112233");
        compare(Theme.color("onPrimary").toString(), "#121212");
        Theme.clearRole("primary");
        compare(Theme.colors.primary.toString(), "#09677f");
        Theme.colors.primary = "#012345";
        compare(Theme.roleOverrides.primary, "#012345");
        Theme.clearRoleOverrides();
        compare(Theme.colors.primary.toString(), "#09677f");
    }

    function test_invalidBatchDoesNotMutatePalette() {
        for (const name of ["background", "onBackground", "surfaceVariant", "m3primary", "colPrimary",
                            "colPrimaryHover", "on_primary", "sourceColor", "source_color", "unknown"]) {
            const batch = { primary: "#453633" };
            batch[name] = "#ffffff";
            verify(!Theme.setRoles(batch), name);
            verify(!Theme.setRole(name, "#000000"), name);
        }
        compare(Theme.colors.primary.toString(), "#88d0ec");
        compare(Object.keys(Theme.roleOverrides).length, 0);
        Theme.refresh();
        compare(Theme.colors.primary.toString(), "#88d0ec");
    }

    function test_sourceMetadata() {
        let rejected = false;
        try {
            Theme.colors.sourceColor = "#123456";
        } catch (error) {
            rejected = true;
        }
        verify(rejected);
        compare(Theme.colors.sourceColor.toString(), "#669cb1");
        Theme.setSeedColor("#6750a4");
        compare(Theme.colors.sourceColor.toString(), "#6750a4");
        compare(Theme.seedColor.toString(), "#6750a4");
        compare(Object.keys(Theme.roleOverrides).length, 0);
    }

    function test_manualRoleOverrides() {
        verify(ColorScheme.setRole("primary", "#123456"));
        compare(Theme.colors.primary.toString(), "#123456");
        ColorScheme.surfaceContainerHigh = "#abcdef";
        compare(Theme.roleOverrides.surfaceContainerHigh, "#abcdef");
        Theme.clearRoleOverrides();
        compare(ColorScheme.primary.toString(), "#88d0ec");
    }

    function test_staticEngine() {
        verify(Theme.setColorEngineName("static"));
        Theme.setDynamicColor(true);
        compare(Theme.dynamicColor, false);
        compare(Theme.engineName, "static");
    }

    function test_themeSwitchLightDark() {
        Theme.setThemeMode("light");
        compare(Theme.dark, false);
        compare(Theme.colors.primary.toString(), "#09677f");
        Theme.setThemeMode("dark");
        compare(Theme.dark, true);
        compare(Theme.colors.primary.toString(), "#88d0ec");
    }
}
