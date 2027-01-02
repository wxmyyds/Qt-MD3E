import QtQuick
import QtTest
import MD3E.Color
import MD3E.Theme

TestCase {
    name: "ThemeTokens"

    TextMetrics {
        id: metrics
        font.family: Fonts.numeric
        font.pixelSize: 24
    }

    function init() {
        Theme.reset();
    }

    function test_readOnlySettings() {
        const changes = { themeMode: "light", dark: false, themeScheme: "scheme-neutral",
            seedColor: "#abcdef", colorSpec: 2021, contrastLevel: 0.5, dynamicColor: !Theme.dynamicColor };
        for (const key in changes) {
            let rejected = false;
            try {
                Theme[key] = changes[key];
            } catch (error) {
                rejected = true;
            }
            verify(rejected, key + " must be read-only");
        }
        Theme.setDark(false);
        compare(Theme.themeMode, "light");
        compare(ColorScheme.dark, false);
        Theme.setThemeScheme(changes.themeScheme);
        Theme.setSeedColor(changes.seedColor);
        Theme.setColorSpec(changes.colorSpec);
        Theme.setContrastLevel(0.5);
        Theme.setDynamicColor(false);
        for (const key in changes) {
            if (key !== "dynamicColor")
                compare(Theme[key].toString(), changes[key].toString(), key);
        }
        compare(Theme.dynamicColor, false);
        Theme.reset();
        compare(Theme.dark, true);
        compare(Theme.seedColor.toString(), "#669cb1");
        compare(Theme.colorSpec, 2025);
        compare(Theme.effectiveColorSpec, Theme.dynamicColor ? 2025 : 2021);
    }

    function test_managedPalette() {
        const original = Theme.colors.primary;
        Theme.colors.primary = "#abcdef";
        compare(ColorScheme.resetToDefaults(false), false);
        compare(Theme.dark, true);
        compare(ColorScheme.dark, true);
        compare(Theme.colors.primary.toString(), "#abcdef");
        Theme.reset();
        compare(Theme.colors.primary, original);
    }

    function test_spacingAndRounding() {
        const spacing = Appearance.spacing;
        compare([spacing.xSmall, spacing.small, spacing.medium, spacing.large], [4, 8, 16, 24]);
        compare(Appearance.rounding.small, 12);
        try {
            spacing.medium = 18;
            Appearance.rounding.small = 7;
            compare(Appearance.spacing.medium, 18);
            compare(Appearance.rounding.small, 7);
        } finally {
            spacing.medium = 16;
            Appearance.rounding.small = 12;
        }
    }

    function test_temporaryObjectOverride() {
        const badge = Appearance.badge;
        const original = badge.typography;
        const first = Qt.createQmlObject('import QtQuick; QtObject {}', this);
        const second = Qt.createQmlObject('import QtQuick; QtObject {}', this);
        let changes = 0;
        const observe = () => ++changes;
        badge.typographyChanged.connect(observe);
        try {
            badge.typography = first;
            badge.typography = second;
            first.destroy();
            wait(1);
            compare(badge.typography, second);
            compare(changes, 2);
            second.destroy();
            tryVerify(() => changes === 3);
            compare(badge.typography, original);
        } finally {
            badge.typographyChanged.disconnect(observe);
            badge.typography = original;
        }
    }

    function test_springValidation() {
        const motion = Appearance.fastSpatial;
        const initial = [motion.duration, motion.stiffness, motion.dampingRatio];
        const curve = Array.from(motion.curve);
        try {
            motion.duration = -1;
            for (const value of [NaN, Infinity, -1]) {
                motion.stiffness = value;
                motion.dampingRatio = value;
            }
            compare([motion.duration, motion.stiffness, motion.dampingRatio], initial);
            compare(Array.from(motion.curve), curve);
            motion.stiffness = 500;
            verify(motion.curve[3] !== curve[3]);
            verify(Array.from(motion.curve).every(Number.isFinite));
        } finally {
            motion.duration = initial[0];
            motion.stiffness = initial[1];
            motion.dampingRatio = initial[2];
        }
    }

    function test_emphasizedCurve() {
        compare(Appearance.curves.emphasized, [0.05, 0, 0.1333, 0.06, 0.1667, 0.4, 0.2083, 0.82, 0.25, 1, 1, 1]);
        compare(Appearance.curves.standard, [0.2, 0, 0, 1, 1, 1]);
    }

    function test_fontFamilies() {
        compare(Fonts.defaultUi, Qt.application.font.family);
        compare(Fonts.ui, Fonts.defaultUi);
        compare(Fonts.expressive, Fonts.ui);
        verify(!Fonts.familyAvailable("  "));
        compare(Fonts.mono, Fonts.defaultMono);
        compare(Fonts.numeric, Fonts.mono);
        verify(Fonts.mono.length > 0);
        metrics.text = "iiii";
        const narrow = metrics.advanceWidth;
        verify(narrow > 0);
        metrics.text = "WWWW";
        fuzzyCompare(metrics.advanceWidth, narrow, 0.1);
        const ui = Fonts.ui;
        const mono = Fonts.mono;
        try {
            Fonts.ui = mono;
            Fonts.mono = ui;
            compare(Fonts.numeric, ui);
            for (const group of ["display", "headline", "title", "body", "label"]) {
                for (const size of ["Large", "Medium", "Small"])
                    compare(Typography[group + size].family, mono);
            }
        } finally {
            Fonts.ui = undefined;
            Fonts.mono = undefined;
        }
        compare(Typography.labelLarge.family, ui);
        compare(Fonts.numeric, mono);
    }
}
