#pragma once

namespace md3e::palette {

inline constexpr char seed[] = "#669cb1";

struct Role {
    const char *key;
    const char *name;
    const char *dark;
    const char *light;
};

inline constexpr Role roles[] = {
    {"primary", "primary", "#88d0ec", "#09677f"},
    {"on_primary", "onPrimary", "#003544", "#ffffff"},
    {"primary_container", "primaryContainer", "#004d61", "#b8eaff"},
    {"on_primary_container", "onPrimaryContainer", "#b8eaff", "#004d61"},
    {"primary_fixed", "primaryFixed", "#b8eaff", "#b8eaff"},
    {"primary_fixed_dim", "primaryFixedDim", "#88d0ec", "#88d0ec"},
    {"on_primary_fixed", "onPrimaryFixed", "#001f28", "#001f28"},
    {"on_primary_fixed_variant", "onPrimaryFixedVariant", "#004d61", "#004d61"},
    {"secondary", "secondary", "#b3cad5", "#4c626b"},
    {"on_secondary", "onSecondary", "#1e333c", "#ffffff"},
    {"secondary_container", "secondaryContainer", "#354a53", "#cfe6f1"},
    {"on_secondary_container", "onSecondaryContainer", "#cfe6f1", "#354a53"},
    {"secondary_fixed", "secondaryFixed", "#cfe6f1", "#cfe6f1"},
    {"secondary_fixed_dim", "secondaryFixedDim", "#b3cad5", "#b3cad5"},
    {"on_secondary_fixed", "onSecondaryFixed", "#071e26", "#071e26"},
    {"on_secondary_fixed_variant", "onSecondaryFixedVariant", "#354a53", "#354a53"},
    {"tertiary", "tertiary", "#c3c3eb", "#5b5b7e"},
    {"on_tertiary", "onTertiary", "#2c2d4d", "#ffffff"},
    {"tertiary_container", "tertiaryContainer", "#434465", "#e1e0ff"},
    {"on_tertiary_container", "onTertiaryContainer", "#e1e0ff", "#434465"},
    {"tertiary_fixed", "tertiaryFixed", "#e1e0ff", "#e1e0ff"},
    {"tertiary_fixed_dim", "tertiaryFixedDim", "#c3c3eb", "#c3c3eb"},
    {"on_tertiary_fixed", "onTertiaryFixed", "#171837", "#171837"},
    {"on_tertiary_fixed_variant", "onTertiaryFixedVariant", "#434465", "#434465"},
    {"error", "error", "#ffb4ab", "#ba1a1a"},
    {"on_error", "onError", "#690005", "#ffffff"},
    {"error_container", "errorContainer", "#93000a", "#ffdad6"},
    {"on_error_container", "onErrorContainer", "#ffdad6", "#93000a"},
    {"surface", "surface", "#0f1416", "#f5fafd"},
    {"on_surface", "onSurface", "#dee3e6", "#171c1f"},
    {"on_surface_variant", "onSurfaceVariant", "#bfc8cc", "#40484c"},
    {"surface_dim", "surfaceDim", "#0f1416", "#d6dbde"},
    {"surface_bright", "surfaceBright", "#353a3d", "#f5fafd"},
    {"surface_container_lowest", "surfaceContainerLowest", "#0a0f11", "#ffffff"},
    {"surface_container_low", "surfaceContainerLow", "#171c1f", "#f0f4f7"},
    {"surface_container", "surfaceContainer", "#1b2023", "#eaeef2"},
    {"surface_container_high", "surfaceContainerHigh", "#252b2d", "#e4e9ec"},
    {"surface_container_highest", "surfaceContainerHighest", "#303638", "#dee3e6"},
    {"outline", "outline", "#8a9296", "#70787c"},
    {"outline_variant", "outlineVariant", "#40484c", "#bfc8cc"},
    {"inverse_surface", "inverseSurface", "#dee3e6", "#2c3134"},
    {"inverse_on_surface", "inverseOnSurface", "#2c3134", "#edf1f4"},
    {"inverse_primary", "inversePrimary", "#09677f", "#88d0ec"},
    {"shadow", "shadow", "#000000", "#000000"},
    {"scrim", "scrim", "#000000", "#000000"},
    {"surface_tint", "surfaceTint", "#88d0ec", "#09677f"},
};

}
