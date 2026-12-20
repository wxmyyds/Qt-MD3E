import QtQuick
import MD3E.Icons
import MD3E.Theme

FabBase {
    id: root

    property bool expanded: true
    property real fontSize: -1
    readonly property bool hasIcon: iconName.trim().length > 0
    readonly property bool effectiveExpanded: expanded || !hasIcon
    readonly property real effectiveFontSize: !sizeToken ? 0 : fontSize > 0 ? fontSize : sizeToken.font.pixelSize

    _sizes: Appearance.fab.extendedSizes
    _showLabel: effectiveExpanded
    implicitWidth: implicitHeight + (contents.fullWidth - implicitHeight) * contents.progress

    contentItem: Item {
        id: contents
        readonly property real padding: root.sizeToken ? root.sizeToken.padding : 0
        readonly property real iconSpace: root.hasIcon && root.sizeToken ? root.effectiveIconSize + root.sizeToken.gap : 0
        readonly property real fullWidth: Math.max(root.implicitHeight, 2 * padding + iconSpace + label.implicitWidth)
        // The spatial curve overshoots; never shrink below the collapsed square.
        readonly property real progress: root.hasIcon ? Math.max(0, expansion) : 1
        property real expansion: root.effectiveExpanded ? 1 : 0
        Behavior on expansion {
            NumberAnimation {
                duration: Appearance.animation.expressiveFastSpatial.duration
                easing.type: Appearance.animation.expressiveFastSpatial.type
                easing.bezierCurve: Appearance.animation.expressiveFastSpatial.bezierCurve
            }
        }

        MaterialSymbol {
            id: glyph
            objectName: "fabIcon"
            visible: root.hasIcon
            readonly property real leading: (parent.width - width - (contents.fullWidth - width - 2 * contents.padding) * contents.progress) / 2
            x: root.mirrored ? parent.width - leading - width : leading
            anchors.verticalCenter: parent.verticalCenter
            width: root.effectiveIconSize
            height: width
            text: root.valid ? root.iconName : ""
            textFormat: Text.PlainText
            iconSize: root.effectiveIconSize
            color: root.effectiveContentColor
            Accessible.ignored: true
        }

        Item {
            // Reveal the full label through a moving clip, without reflowing the text.
            readonly property real start: root.hasIcon ? glyph.leading + contents.iconSpace : contents.padding
            x: root.mirrored ? contents.padding : start
            width: Math.max(0, parent.width - start - contents.padding)
            height: parent.height
            clip: true
            opacity: root.effectiveExpanded ? 1 : 0
            visible: opacity > 0 && width > 0
            Behavior on opacity {
                NumberAnimation {
                    duration: Appearance.animation.expressiveEffects.duration
                    easing.type: Appearance.animation.expressiveEffects.type
                    easing.bezierCurve: Appearance.animation.expressiveEffects.bezierCurve
                }
            }
            Text {
                id: label
                objectName: "extendedFabLabel"
                x: !root.hasIcon ? (parent.width - width) / 2 : root.mirrored ? parent.width - width : 0
                anchors.verticalCenter: parent.verticalCenter
                text: root.text
                textFormat: Text.PlainText
                wrapMode: Text.NoWrap
                color: root.effectiveContentColor
                font.family: root.sizeToken ? root.sizeToken.font.family : ""
                font.pixelSize: Math.max(1, root.effectiveFontSize)
                font.weight: root.sizeToken ? root.sizeToken.font.weight : Font.Normal
                font.letterSpacing: root.sizeToken ? root.sizeToken.font.letterSpacing : 0
                Accessible.ignored: true
            }
        }
    }
}
