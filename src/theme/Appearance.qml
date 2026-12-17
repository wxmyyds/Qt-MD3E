pragma Singleton
import QtQuick
import MD3E.Color

// MD3E.Theme design tokens (shape, spacing, elevation, menu, list, scrollbar)
// ported from the source project Common/Appearance.qml. Colours are read from
// MD3E.Color's ColorScheme (live roles); this singleton adds the MD3E shape
// and layout contracts. Motion tokens are re-exported from MD3E.Animation so
// disabling the optional Animation module still leaves Appearance usable.
QtObject {
    id: root

    readonly property string name: "MD3E.Theme"
    readonly property string version: "0.1.0"

    readonly property QtObject m3colors: ColorScheme
    readonly property QtObject colors: ColorScheme.colors

    readonly property QtObject rounding: QtObject {
        property int extraSmall: 4
        property int small: 12
        property int normal: 17
        property int large: 23
        property int extraLarge: 28
        property int veryLarge: 30
        // Grouped-list rows: outer group corner and the 4dp seam between segments.
        property int group: 16
        property int seam: 4
        property int full: 9999
    }

    readonly property QtObject spacing: QtObject {
        property int xSmall: 4
        property int small: 8
        property int medium: 16
        property int large: 24
        property int panelPadding: 20
    }

    readonly property QtObject elevation: QtObject {
        readonly property real blur: 9
        readonly property real spread: 1
        readonly property vector2d lowOffset: Qt.vector2d(0, 1)
        readonly property vector2d elevatedOffset: Qt.vector2d(0, 4)
        readonly property real lowShadowBlur: 0.8
        readonly property real elevatedShadowBlur: 0.85
        readonly property real strongShadowBlur: 0.9
    }

    readonly property QtObject menu: QtObject {
        readonly property real shadowBlur: 9
        readonly property real shadowSpread: 0
        readonly property vector2d shadowOffset: Qt.vector2d(0, 1)
        readonly property color shadowColor: ColorScheme.applyAlpha(root.colors.colShadow, 0.16)
        readonly property int minimumWidth: 112
        readonly property int maximumWidth: 420
        readonly property color hoverColor: root.m3colors.m3surfaceContainerHighest
        readonly property color pressColor: ColorScheme.mix(hoverColor, root.m3colors.m3onSurface, 0.92)
        readonly property color surfaceColor: root.m3colors.m3surfaceContainerLow
        readonly property color selectedContainerColor: root.m3colors.m3tertiaryContainer
        readonly property color selectedContentColor: root.m3colors.m3onTertiaryContainer
        readonly property int outerRadius: root.rounding.group
        readonly property int itemRadius: root.rounding.extraSmall
        readonly property int selectedItemRadius: root.rounding.small
        readonly property int groupVerticalPadding: 2
        readonly property int itemOuterMargin: 4
        readonly property int itemHorizontalPadding: 12
        readonly property int itemMinHeight: 44
        readonly property int iconSize: 20
        readonly property int iconTextSpacing: 8
        readonly property int openScaleDuration: 220
        readonly property int openAlphaDuration: 110
        readonly property int closeScaleDuration: 160
        readonly property int closeAlphaDuration: 90
    }

    readonly property QtObject list: QtObject {
        readonly property int oneLineHeight: 56
        readonly property int twoLineHeight: 72
        readonly property int leadingSpace: 16
        readonly property int trailingSpace: 16
        readonly property int betweenSpace: 12
        readonly property int leadingIconSize: 24
        readonly property int trailingIconSize: 24
        readonly property int topPadding: 10
        readonly property int bottomPadding: 10
        readonly property int groupRadius: root.rounding.group
        readonly property int seamRadius: root.rounding.seam
        readonly property int gap: 2
        readonly property int leadingSlot: leadingIconSize
    }

    readonly property QtObject scrollBar: QtObject {
        property int width: 8
        property int margin: 4
        property int minLength: 24
        property int radius: root.rounding.full
        property real activeOpacity: 0.5
        property real inactiveOpacity: 0
        property color thumbColor: root.colors.colOnSurfaceVariant
    }

    // Expressive motion tokens (ported from Common/Animations.qml). They live
    // in MD3E.Theme so Components never depend on the optional
    // MD3E.Animation module; MD3E.Animation re-exports them.
    readonly property QtObject curves: QtObject {
        readonly property var emphasized: [0.05, 0, 0.1333, 0.06, 0.1667, 0.4, 0.2083, 0.82, 0.25, 1, 1, 1]
        readonly property var emphasizedAccel: [0.3, 0, 0.8, 0.15, 1, 1]
        readonly property var emphasizedDecel: [0.05, 0.7, 0.1, 1, 1, 1]
        readonly property var standard: [0.2, 0, 0, 1, 1, 1]
        readonly property var standardAccel: [0.3, 0, 1, 1, 1, 1]
        readonly property var standardDecel: [0, 0, 0, 1, 1, 1]
        readonly property var expressiveFastSpatial: [0.42, 1.67, 0.21, 0.9, 1, 1]
        readonly property var expressiveDefaultSpatial: [0.38, 1.21, 0.22, 1, 1, 1]
        readonly property var expressiveSlowSpatial: [0.39, 1.29, 0.35, 0.98, 1, 1]
        readonly property var expressiveFastEffects: [0.31, 0.94, 0.34, 1, 1, 1]
        readonly property var expressiveDefaultEffects: [0.34, 0.8, 0.34, 1, 1, 1]
        readonly property var expressiveSlowEffects: [0.34, 0.88, 0.34, 1, 1, 1]
        readonly property var expressiveEffects: expressiveDefaultEffects
    }

    readonly property QtObject durations: QtObject {
        readonly property int small: 200
        readonly property int normal: 400
        readonly property int large: 600
        readonly property int extraLarge: 1000
        readonly property int expressiveFastSpatial: 350
        readonly property int sidebarEnter: expressiveFastSpatial
        readonly property int sidebarExit: small
        readonly property int expressiveDefaultSpatial: 500
        readonly property int expressiveSlowSpatial: 650
        readonly property int expressiveFastEffects: 150
        readonly property int expressiveDefaultEffects: 200
        readonly property int expressiveSlowEffects: 300
        readonly property int expressiveEffects: expressiveDefaultEffects
        readonly property int emphasizedAccel: small
        readonly property int standardDecel: small
    }

    readonly property QtObject interaction: QtObject {
        readonly property int rippleDuration: 700
        readonly property real rippleOpacity: 0.22
        readonly property int stateLayerTransitionDuration: root.durations.expressiveFastEffects
        readonly property real hoverStateLayerOpacity: 0.08
        readonly property real focusStateLayerOpacity: 0.10
        readonly property real pressedStateLayerOpacity: 0.12
        readonly property real selectedStateLayerOpacity: 0.10
        readonly property int rippleEasing: Easing.OutCubic
    }

    readonly property QtObject animationCurves: root.curves
    readonly property QtObject animation: QtObject {
        readonly property QtObject standardSmall: QtObject {
            readonly property int duration: root.durations.small
            readonly property int type: Easing.BezierSpline
            readonly property var bezierCurve: root.curves.standard
        }
        readonly property QtObject standard: QtObject {
            readonly property int duration: root.durations.normal
            readonly property int type: Easing.BezierSpline
            readonly property var bezierCurve: root.curves.standard
        }
        readonly property QtObject standardLarge: QtObject {
            readonly property int duration: root.durations.large
            readonly property int type: Easing.BezierSpline
            readonly property var bezierCurve: root.curves.standard
        }
        readonly property QtObject standardExtraLarge: QtObject {
            readonly property int duration: root.durations.extraLarge
            readonly property int type: Easing.BezierSpline
            readonly property var bezierCurve: root.curves.standard
        }
        readonly property QtObject standardAccel: QtObject {
            readonly property int duration: root.durations.normal
            readonly property int type: Easing.BezierSpline
            readonly property var bezierCurve: root.curves.standardAccel
        }
        readonly property QtObject standardDecel: QtObject {
            readonly property int duration: root.durations.standardDecel
            readonly property int type: Easing.BezierSpline
            readonly property var bezierCurve: root.curves.standardDecel
        }
        readonly property QtObject emphasizedAccel: QtObject {
            readonly property int duration: root.durations.emphasizedAccel
            readonly property int type: Easing.BezierSpline
            readonly property var bezierCurve: root.curves.emphasizedAccel
        }
        readonly property QtObject expressiveFastSpatial: QtObject {
            readonly property int duration: root.durations.expressiveFastSpatial
            readonly property int type: Easing.BezierSpline
            readonly property var bezierCurve: root.curves.expressiveFastSpatial
        }
        readonly property QtObject expressiveDefaultSpatial: QtObject {
            readonly property int duration: root.durations.expressiveDefaultSpatial
            readonly property int type: Easing.BezierSpline
            readonly property var bezierCurve: root.curves.expressiveDefaultSpatial
        }
        readonly property QtObject expressiveSlowSpatial: QtObject {
            readonly property int duration: root.durations.expressiveSlowSpatial
            readonly property int type: Easing.BezierSpline
            readonly property var bezierCurve: root.curves.expressiveSlowSpatial
        }
        readonly property QtObject expressiveFastEffects: QtObject {
            readonly property int duration: root.durations.expressiveFastEffects
            readonly property int type: Easing.BezierSpline
            readonly property var bezierCurve: root.curves.expressiveFastEffects
        }
        readonly property QtObject expressiveDefaultEffects: QtObject {
            readonly property int duration: root.durations.expressiveDefaultEffects
            readonly property int type: Easing.BezierSpline
            readonly property var bezierCurve: root.curves.expressiveDefaultEffects
        }
        readonly property QtObject expressiveSlowEffects: QtObject {
            readonly property int duration: root.durations.expressiveSlowEffects
            readonly property int type: Easing.BezierSpline
            readonly property var bezierCurve: root.curves.expressiveSlowEffects
        }
        readonly property QtObject expressiveEffects: expressiveDefaultEffects
        readonly property QtObject desktopCardReflow: expressiveDefaultSpatial
        readonly property QtObject elementMoveFast: expressiveFastSpatial
        readonly property QtObject elementResize: QtObject {
            readonly property int duration: 300
            readonly property int type: Easing.BezierSpline
            readonly property var bezierCurve: root.curves.emphasized
        }
        readonly property QtObject scroll: standardDecel
        readonly property QtObject clickBounce: QtObject {
            readonly property int duration: root.durations.normal
            readonly property int type: Easing.BezierSpline
            readonly property var bezierCurve: root.curves.expressiveDefaultSpatial
        }
    }
}
