import QtQuick

// Renders a Material Symbols glyph from the system font. `fill` drives the
// FILL variation axis and the optical size tracks the rendered pixel size in
// coarse buckets so Qt keeps a small set of variable-font instances alive.
Item {
    id: root

    property alias text: glyph.text
    property alias color: glyph.color
    property alias font: glyph.font
    property string fontFamily: "Material Symbols Rounded"
    property real iconSize: 22
    property real fill: 1

    readonly property real roundedFill: Number(fill).toFixed(1)
    readonly property int renderedIconSize: Math.max(1, Math.round(root.iconSize))
    readonly property int opticalSize: root.renderedIconSize <= 20 ? 20
        : root.renderedIconSize <= 28 ? 24
        : root.renderedIconSize <= 44 ? 40 : 48

    implicitWidth: renderedIconSize
    implicitHeight: renderedIconSize

    Text {
        id: glyph
        anchors.centerIn: parent
        Accessible.ignored: true
        renderType: Text.NativeRendering
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        font {
            family: root.fontFamily
            pixelSize: root.renderedIconSize
            weight: Font.Normal + (Font.DemiBold - Font.Normal) * root.roundedFill
            variableAxes: {
                "FILL": root.roundedFill,
                "opsz": root.opticalSize
            }
        }
    }
}
