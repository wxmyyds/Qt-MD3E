import QtQuick
import MD3E.Theme

Rectangle {
    id: surface
    required property color baseColor
    required property real tonalElevation
    required property real shadowElevation
    property color shadowColor: Appearance.search.shadowColor
    color: {
        if (tonalElevation <= 0 || !Qt.colorEqual(baseColor, Theme.colors.surface)) return baseColor;
        const tint = Theme.colors.surfaceTint;
        return Qt.tint(baseColor, Qt.rgba(tint.r, tint.g, tint.b, (4.5 * Math.log(tonalElevation + 1) + 2) / 100));
    }
    SurfaceShadow {
        targetElevation: surface.shadowElevation
        leftCorner: surface.topLeftRadius
        tint: surface.shadowColor
    }
}
