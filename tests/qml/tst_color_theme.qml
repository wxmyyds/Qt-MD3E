import QtQuick
import QtTest
import MD3E.Color
import MD3E.Theme

TestCase {
    name: "ColorTheme"

    readonly property string darkPrimary: Theme.dynamicColor ? "#a0cde0" : "#88d0ec"
    readonly property string lightPrimary: Theme.dynamicColor ? "#25667c" : "#09677f"

    function cleanup() {
        Theme.reset();
    }

    function test_publicationAndNestedWrites() {
        const snapshots = [];
        const observe = () => snapshots.push([Theme.dark, ColorScheme.dark, Theme.seedColor.toString(),
                                               Theme.colors.sourceColor.toString(), Theme.errorString]);
        const changeSeed = () => Theme.setSeedColor("#80112233");
        Theme.setThemeMode("invalid");
        ColorScheme.roleValueChanged.connect(observe);
        Theme.darkChanged.connect(changeSeed);
        try {
            Theme.setDark(false);
            compare(Theme.seedColor.toString(), "#80112233");
            compare(snapshots, [[false, false, "#669cb1", "#669cb1", ""],
                                [false, false, "#80112233", "#80112233", ""]]);
        } finally {
            Theme.darkChanged.disconnect(changeSeed);
            ColorScheme.roleValueChanged.disconnect(observe);
        }
        verify(Theme.setColorEngineName("static"));
        compare(Theme.colors.sourceColor.toString(), "#80112233");
    }

    function test_nestedModeReversal() {
        const observed = [];
        const reverse = () => {
            if (!Theme.dark) {
                Theme.setDark(true);
                Theme.setSeedColor("#80112233");
            }
        };
        const observe = () => observed.push([Theme.dark, Theme.colors.dark]);
        ColorScheme.roleValueChanged.connect(reverse);
        Theme.darkChanged.connect(observe);
        try {
            Theme.setDark(false);
            compare(observed, [[false, false], [true, true]]);
            compare(Theme.dark, true);
            compare(Theme.seedColor.toString(), "#80112233");
        } finally {
            Theme.darkChanged.disconnect(observe);
            ColorScheme.roleValueChanged.disconnect(reverse);
        }
    }

    function test_seedPrecision() {
        const seed = Qt.rgba(0.5, 0.1, 0.8, 0.5);
        Theme.setSeedColor(seed);
        compare(Theme.colors.sourceColor.a, seed.a);
        compare(Theme.colors.sourceColor.r, seed.r);
        verify(Theme.setColorEngineName("static"));
        compare(Theme.colors.sourceColor.a, seed.a);
        compare(Theme.colors.sourceColor.r, seed.r);
    }

    function test_invalidSettings() {
        Theme.setDark(false);
        const before = Theme.colors.roles();
        Theme.setThemeMode("ligth");
        verify(Theme.errorString.length > 0);
        compare(Theme.dark, false);
        for (const level of [NaN, Infinity, -Infinity]) {
            Theme.refresh();
            compare(Theme.errorString, "");
            Theme.setContrastLevel(level);
            verify(Theme.errorString.length > 0);
            compare(Theme.contrastLevel, 0);
            compare(Theme.colors.roles(), before);
        }
    }

    function test_colorBindings() {
        const bound = Qt.createQmlObject('import QtQuick; import MD3E.Theme; import MD3E.Color; QtObject {'
                + 'property string role: "primary"; property color themeColor: Theme.color(role);'
                + 'property color schemeColor: ColorScheme.color(role) }', this);
        try {
            Theme.setDark(false);
            compare(bound.themeColor.toString(), lightPrimary);
            compare(bound.schemeColor.toString(), lightPrimary);
            Theme.colors.primary = "#80123456";
            compare(bound.themeColor.toString(), "#80123456");
            compare(bound.schemeColor.toString(), "#80123456");
            bound.role = "secondary";
            compare(bound.schemeColor, Theme.colors.secondary);
            compare(bound.themeColor, Theme.colors.secondary);
        } finally {
            bound.destroy();
        }
    }

    function test_contentColorBindingWithStableBackground() {
        const bound = Qt.createQmlObject('import QtQuick; import MD3E.Theme; QtObject {'
                + 'property color background: Theme.colors.primary;'
                + 'property color content: Appearance.contentColorFor(background);'
                + 'property color toolbar: Appearance.toolbar.contentColorFor(background) }', this);
        try {
            compare(bound.content, Theme.colors.onPrimary);
            verify(Theme.setRole("onPrimary", "#123456"));
            compare(bound.content.toString(), "#123456");
            compare(bound.toolbar, bound.content);
            Theme.clearRole("onPrimary");
            compare(bound.content, Theme.colors.onPrimary);
        } finally {
            bound.destroy();
        }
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
        compare(Theme.colors.primary.toString(), darkPrimary);
        compare(Theme.colors.surfaceContainer.toString(), Theme.dynamicColor ? "#141b1d" : "#1b2023");
        compare(Theme.colors.onSurfaceVariant.toString(), Theme.dynamicColor ? "#a3acb1" : "#bfc8cc");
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
        compare(Theme.colors.primary.toString(), lightPrimary);
        Theme.colors.primary = "#012345";
        compare(Theme.roleOverrides.primary, "#012345");
        Theme.clearRoleOverrides();
        compare(Theme.colors.primary.toString(), lightPrimary);
    }

    function test_invalidBatchDoesNotMutatePalette() {
        for (const name of ["background", "onBackground", "surfaceVariant", "m3primary", "colPrimary",
                            "colPrimaryHover", "on_primary", "sourceColor", "source_color", "unknown"]) {
            const batch = { primary: "#453633" };
            batch[name] = "#ffffff";
            verify(!Theme.setRoles(batch), name);
            verify(!Theme.setRole(name, "#000000"), name);
        }
        compare(Theme.colors.primary.toString(), darkPrimary);
        compare(Object.keys(Theme.roleOverrides).length, 0);
        Theme.refresh();
        compare(Theme.colors.primary.toString(), darkPrimary);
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
        compare(ColorScheme.primary.toString(), darkPrimary);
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
        compare(Theme.colors.primary.toString(), lightPrimary);
        Theme.setThemeMode("dark");
        compare(Theme.dark, true);
        compare(Theme.colors.primary.toString(), darkPrimary);
    }
}
