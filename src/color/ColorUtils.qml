pragma Singleton
import QtQuick
import MD3E.Color

QtObject {
    id: root

    readonly property string name: "MD3E.Color"
    readonly property string version: "0.1.0"

    // Package-level palette helpers. These mirror the source project's
    // Appearance.qml functions and are also available as static C++ helpers.
    function mix(color1, color2, percentage) {
        return ColorScheme.mix(color1, color2, percentage === undefined ? 0.5 : percentage);
    }

    function transparentize(color, percentage) {
        return ColorScheme.transparentize(color, percentage === undefined ? 1 : percentage);
    }

    function applyAlpha(color, alpha) {
        return ColorScheme.applyAlpha(color, alpha);
    }

    function solveOverlayColor(baseColor, targetColor, overlayOpacity) {
        return ColorScheme.solveOverlayColor(baseColor, targetColor, overlayOpacity);
    }

    // All raw role names (snake_case) including source_color.
    function roleNames() {
        return ColorScheme.roleNames;
    }

    // All derived role names exposed by ColorScheme.colors.
    function derivedRoleNames() {
        return [
            "colSubtext",
            "colLayer0Base", "colLayer0", "colOnLayer0", "colLayer0Hover", "colLayer0Active", "colLayer0Border",
            "colLayer1Base", "colLayer1", "colOnLayer1", "colOnLayer1Inactive", "colLayer1Hover", "colLayer1Active",
            "colLayer2Base", "colLayer2", "colLayer2Hover", "colLayer2Active", "colLayer2Disabled",
            "colOnLayer2", "colOnLayer2Disabled",
            "colLayer3Base", "colLayer3", "colLayer3Hover", "colLayer3Active", "colOnLayer3",
            "colLayer4Base", "colLayer4", "colLayer4Hover", "colLayer4Active", "colOnLayer4",
            "colPrimary", "colOnPrimary", "colPrimaryHover", "colPrimaryActive",
            "colPrimaryContainer", "colOnPrimaryContainer", "colPrimaryContainerHover", "colPrimaryContainerActive",
            "colPrimaryFixed", "colPrimaryFixedDim", "colOnPrimaryFixed", "colOnPrimaryFixedVariant",
            "colSecondary", "colOnSecondary", "colSecondaryHover", "colSecondaryActive",
            "colSecondaryContainer", "colOnSecondaryContainer", "colSecondaryContainerHover",
            "colSecondaryContainerActive",
            "colSecondaryFixed", "colSecondaryFixedDim", "colOnSecondaryFixed", "colOnSecondaryFixedVariant",
            "colTertiary", "colOnTertiary", "colTertiaryHover", "colTertiaryActive",
            "colTertiaryContainer", "colOnTertiaryContainer", "colTertiaryContainerHover",
            "colTertiaryContainerActive",
            "colTertiaryFixed", "colTertiaryFixedDim", "colOnTertiaryFixed", "colOnTertiaryFixedVariant",
            "colBackgroundSurfaceContainer",
            "colSurfaceContainerLow", "colSurfaceContainer", "colSurfaceContainerHigh",
            "colSurfaceContainerHighest", "colSurfaceContainerHighestHover", "colSurfaceContainerHighestActive",
            "colOnSurface", "colOnSurfaceVariant", "colInversePrimary",
            "colOnImage", "colOnImageMuted",
            "colWeatherCardSurface", "colOnWeatherCardSurface", "colOnWeatherCardSurfaceVariant",
            "colTooltip", "colOnTooltip", "colScrim", "colShadow", "colOutline", "colOutlineVariant",
            "colError", "colOnError", "colErrorHover", "colErrorActive",
            "colErrorContainer", "colOnErrorContainer", "colErrorContainerHover", "colErrorContainerActive"
        ];
    }
}
