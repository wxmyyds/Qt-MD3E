import QtQuick
import MD3E.Theme

Item {
    id: root

    property var value
    property Item target
    property bool shown: true
    property bool mirrored: LayoutMirroring.enabled || (target && target.LayoutMirroring.enabled)
        || Qt.application.layoutDirection === Qt.RightToLeft
    property color containerColor: Appearance.badge.containerColor
    property color contentColor: Appearance.badge.contentColor

    readonly property bool valid: value === undefined
        || (typeof value === "number" && Number.isInteger(value) && value >= 0)
        || (typeof value === "string" && value.trim().length > 0
            && !/[\r\n\u2028\u2029]/.test(value) && Array.from(value).length <= 4)
    readonly property string displayText: surface.formatted ?? ""
    readonly property bool active: shown && surface.formatted !== null

    implicitHeight: surface.dot ? Appearance.badge.dotSize : Appearance.badge.height
    implicitWidth: surface.dot ? implicitHeight : Math.min(Appearance.badge.maximumWidth,
        Math.max(implicitHeight, Math.ceil(label.implicitWidth) + 2 * Appearance.badge.horizontalPadding))
    visible: active || opacity > 0
    opacity: active ? 1 : 0
    scale: active ? 1 : 0
    Accessible.ignored: true

    // Attaching to the icon's coordinate system also tracks movement and transforms.
    Binding on parent { when: root.target !== null; value: root.target }
    Binding on x {
        when: root.target !== null
        value: root.mirrored ? surface.inset - root.width : (root.target?.width ?? 0) - surface.inset
    }
    Binding on y {
        when: root.target !== null
        value: (surface.dot ? Appearance.badge.dotSize : Appearance.badge.bottomFromTop) - root.height
    }

    Behavior on opacity {
        NumberAnimation {
            duration: Appearance.animation.expressiveFastEffects.duration
            easing.type: Appearance.animation.expressiveFastEffects.type
            easing.bezierCurve: Appearance.animation.expressiveFastEffects.bezierCurve
        }
    }
    Behavior on scale {
        id: scaleBehavior
        NumberAnimation {
            readonly property QtObject motion: scaleBehavior.targetValue === 1
                ? Appearance.animation.expressiveFastSpatial : Appearance.animation.expressiveFastEffects
            duration: motion.duration
            easing.type: motion.type
            easing.bezierCurve: motion.bezierCurve
        }
    }

    Rectangle {
        id: surface
        // null means hidden; an empty string is a visible dot.
        readonly property var formatted: !root.valid || root.value === 0 ? null
            : root.value === undefined ? ""
            : typeof root.value === "number" && root.value > 999 ? "999+" : String(root.value)
        // Preserve the previous label and geometry while fading out.
        onFormattedChanged: if (formatted !== null) label.text = formatted
        readonly property bool dot: label.text.length === 0
        readonly property real inset: dot ? Appearance.badge.dotSize : Appearance.badge.trailingInset
        anchors.fill: parent
        color: root.containerColor
        radius: height / 2

        Text {
            id: label
            anchors.centerIn: parent
            width: Math.max(0, parent.width - 2 * Appearance.badge.horizontalPadding)
            height: parent.height
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            textFormat: Text.PlainText
            fontSizeMode: Text.Fit
            minimumPixelSize: 1
            font.family: Appearance.badge.typography.family
            font.pixelSize: Appearance.badge.typography.pixelSize
            font.weight: Appearance.badge.typography.weight
            font.letterSpacing: Appearance.badge.typography.letterSpacing
            color: root.contentColor
            Accessible.ignored: true
        }
    }
}
