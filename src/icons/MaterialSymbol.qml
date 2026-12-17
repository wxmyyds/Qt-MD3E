import QtQuick

// Material Symbols Rounded renderer, ported from the source project
// Components/MaterialSymbol.qml. The font is expected from the system
// (`ttf-material-symbols-variable`); the family name can be overridden.
Text {
    id: root

    property string fontFamily: "Material Symbols Rounded"
    property real iconSize: 22
    property real fill: 1
    readonly property real roundedFill: Number(fill).toFixed(1)
    // Keep the rendered font on a small stable set of sizes; Qt creates a new
    // variable-font face for every distinct pixel/opsz combination.
    readonly property int renderedIconSize: Math.max(1, Math.round(root.iconSize))
    readonly property int opticalSize: {
        if (root.renderedIconSize <= 20)
            return 20;
        if (root.renderedIconSize <= 28)
            return 24;
        if (root.renderedIconSize <= 44)
            return 40;
        return 48;
    }

    renderType: Text.NativeRendering
    font {
        family: root.fontFamily
        pixelSize: root.renderedIconSize
        weight: Font.Normal + (Font.DemiBold - Font.Normal) * root.roundedFill
        variableAxes: {
            "FILL": root.roundedFill,
            "opsz": root.opticalSize
        }
    }
    horizontalAlignment: Text.AlignHCenter
    verticalAlignment: Text.AlignVCenter
}
