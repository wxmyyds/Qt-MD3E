pragma Singleton
import QtQuick

QtObject {
    id: root

    readonly property string name: "MD3E.Theme"
    readonly property string version: "0.1.0"

    readonly property QtObject spacing: QtObject {
        property int xSmall: 4
        property int small: 8
        property int medium: 16
        property int large: 24
    }

    readonly property QtObject shapes: QtObject {
        property int none: 0
        property int extraSmall: 4
        property int small: 8
        property int medium: 12
        property int large: 16
        property int largeIncreased: 20
        property int extraLarge: 28
        property int extraLargeIncreased: 32
        property int extraExtraLarge: 48
        property int full: 9999
    }

    readonly property QtObject elevation: QtObject {
        readonly property int level0: 0
        readonly property int level1: 1
        readonly property int level2: 3
        readonly property int level3: 6
        readonly property int level4: 8
        readonly property int level5: 12
    }

    readonly property QtObject rounding: QtObject {
        property int extraSmall: 4
        property int small: 12
        property int normal: 17
        property int large: 23
        property int extraLarge: 28
        property int veryLarge: 30
        property int group: 16
        property int seam: 4
        property int full: 9999
    }

    readonly property QtObject curves: QtObject {
        readonly property var fastOutSlowIn: [0.4, 0, 0.2, 1, 1, 1]
        readonly property var standard: [0.2, 0, 0, 1, 1, 1]
        readonly property var standardAccel: [0.3, 0, 1, 1, 1, 1]
        readonly property var standardDecel: [0, 0, 0, 1, 1, 1]
        readonly property var emphasized: [0.05, 0, 0.1333, 0.06, 0.1667, 0.4, 0.2083, 0.82, 0.25, 1, 1, 1]
        readonly property var emphasizedAccel: [0.3, 0, 0.8, 0.15, 1, 1]
        readonly property var emphasizedDecel: [0.05, 0.7, 0.1, 1, 1, 1]
        readonly property var expressiveFastSpatial: [0.42, 1.67, 0.21, 0.9, 1, 1]
        readonly property var expressiveDefaultSpatial: [0.38, 1.21, 0.22, 1, 1, 1]
        readonly property var expressiveSlowSpatial: [0.39, 1.29, 0.35, 0.98, 1, 1]
        readonly property var expressiveFastEffects: [0.31, 0.94, 0.34, 1, 1, 1]
        readonly property var expressiveDefaultEffects: [0.34, 0.8, 0.34, 1, 1, 1]
        readonly property var expressiveSlowEffects: [0.34, 0.88, 0.34, 1, 1, 1]
    }

    readonly property QtObject durations: QtObject {
        readonly property int small: 200
        readonly property int normal: 400
        readonly property int large: 600
        readonly property int extraLarge: 1000
        readonly property int expressiveFastSpatial: 350
        readonly property int expressiveDefaultSpatial: 500
        readonly property int expressiveSlowSpatial: 650
        readonly property int expressiveFastEffects: 150
        readonly property int expressiveDefaultEffects: 200
        readonly property int expressiveSlowEffects: 300
    }

    readonly property QtObject interaction: QtObject {
        readonly property int rippleFadeInDuration: 75
        readonly property int rippleExpandDuration: 225
        readonly property int rippleFadeOutDuration: 150
        readonly property real rippleOpacity: pressedStateLayerOpacity
        readonly property real rippleStartRadiusFactor: 0.30
        readonly property real rippleRadiusPadding: 10
        readonly property int hoverStateLayerDuration: 15
        readonly property int focusStateLayerDuration: 45
        readonly property int pressedStateLayerDuration: 15
        readonly property int draggedStateLayerDuration: 45
        readonly property int draggedStateLayerFadeOutDuration: 150
        readonly property int stateLayerFadeOutDuration: 15
        readonly property real hoverStateLayerOpacity: 0.08
        readonly property real focusStateLayerOpacity: 0.10
        readonly property real pressedStateLayerOpacity: 0.10
        readonly property real draggedStateLayerOpacity: 0.16
    }

    readonly property QtObject navigationRail: QtObject {
        property real collapsedWidth: 96
        property real narrowWidth: 80
        property real minimumWidth: 220
        property real maximumWidth: 360
        property real expandedWidth: 256
        property real topSpace: 44
        property real headerSpace: 40
        property real headerGap: 8
        property real itemSpacing: 4
        property real edgeInset: 20
        property real fullWidthInset: 16
        property real modalRadius: 16
        property real scrimOpacity: 0.32
        property real sectionTop: 12
        property real sectionBottom: 8
        property int minimumItems: 3
        property int maximumItems: 7
        property real minimumTarget: 48
        property real containerHeight: 64
        property real shortHeight: 56
        property real iconSize: 24
        property real verticalIndicatorWidth: 56
        property real verticalIndicatorHeight: 32
        property real verticalVerticalPadding: 6
        property real verticalIconLabelSpace: 4
        property real verticalHorizontalPadding: 8
        property real horizontalIndicatorHeight: 56
        property real horizontalVerticalPadding: 0
        property real horizontalLeadingSpace: 16
        property real horizontalTrailingSpace: 16
        property real horizontalIconLabelSpace: 8
        property real labelLineHeight: 16
        property real expandedLabelHeight: 20
        property real labelTracking: 0
        property real focusThickness: 3
        property real focusOffset: 2
        property real disabledOpacity: 0.38
        property QtObject typography: Typography.labelMedium
        property QtObject expandedTypography: Typography.labelLarge
        property QtObject indicatorMotion: root.fastSpatial
        property QtObject effectsMotion: root.fastEffects
        property QtObject expansionMotion: root.animation.expressiveDefaultSpatial
        property color containerColor: Theme.colors.surface
        property color modalColor: Theme.colors.surfaceContainer
        property color scrimColor: Theme.colors.scrim
        property color activeIndicatorColor: Theme.colors.secondaryContainer
        property color activeIconColor: Theme.colors.onSecondaryContainer
        property color activeLabelColor: Theme.colors.secondary
        property color inactiveIconColor: Theme.colors.onSurfaceVariant
        property color inactiveLabelColor: Theme.colors.onSurfaceVariant
        property color stateLayerColor: Theme.colors.onSecondaryContainer
        property color focusIndicatorColor: Theme.colors.secondary
    }

    readonly property QtObject navigationBar: QtObject {
        property real defaultWidth: 360
        property real containerHeight: 64
        property real minimumTarget: 48
        property real iconSize: 24
        property real verticalIndicatorWidth: 56
        property real verticalIndicatorHeight: 32
        property real verticalVerticalPadding: 6
        property real verticalIconLabelSpace: 4
        property real verticalHorizontalPadding: 8
        property real horizontalIndicatorHeight: 40
        property real horizontalVerticalPadding: 12
        property real labelLineHeight: 16
        property real labelTracking: 0
        property real horizontalLeadingSpace: 16
        property real horizontalTrailingSpace: 16
        property real horizontalIconLabelSpace: 4
        property real focusThickness: 3
        property real focusOffset: 2
        property real disabledOpacity: 0.38
        property int minimumItems: 3
        property int maximumVerticalItems: 5
        property int maximumHorizontalItems: 6
        property QtObject typography: Typography.labelMedium
        property QtObject indicatorMotion: root.fastSpatial
        property QtObject effectsMotion: root.fastEffects
        property color containerColor: Theme.colors.surfaceContainer
        property color activeIndicatorColor: Theme.colors.secondaryContainer
        property color activeIconColor: Theme.colors.onSecondaryContainer
        property color activeLabelColor: Theme.colors.secondary
        property color inactiveIconColor: Theme.colors.onSurfaceVariant
        property color inactiveLabelColor: Theme.colors.onSurfaceVariant
        property color stateLayerColor: Theme.colors.onSecondaryContainer
        property color focusIndicatorColor: Theme.colors.secondary
    }

    readonly property QtObject progressIndicator: QtObject {
        property real linearDefaultWidth: 240
        property real minimumLinearWidth: 40
        property real linearEdgeInset: 4
        property real activeThickness: 4
        property real trackThickness: 4
        property real gapSize: 4
        property real stopSize: 4
        property real linearWaveAmplitude: 3
        property real linearWavelength: 40
        property real linearIndeterminateWavelength: 20
        property real circularBaseDiameter: 36
        property real circularWavyBaseDiameter: 40.8
        property real minimumCircularSize: 24
        property real maximumCircularSize: 240
        property real circularWaveAmplitude: 1.6
        property real circularWavelength: 15
        property int linearCycleDuration: 1750
        property int circularCycleDuration: 6000
        property int amplitudeDuration: 500
        property int progressDuration: 500
        property color indicatorColor: Theme.colors.primary
        property color trackColor: Theme.colors.secondaryContainer
    }

    readonly property QtObject loadingIndicator: QtObject {
        property real containerSize: 48
        property real indicatorSize: 38
        property real minimumSize: 24
        property real maximumSize: 240
        property int morphInterval: 650
        property int rotationDuration: 4666
        property real morphStiffness: 200
        property real morphDamping: 0.6
        property color indicatorColor: Theme.colors.primary
        property color containedIndicatorColor: Theme.colors.onPrimaryContainer
        property color containedContainerColor: Theme.colors.primaryContainer
    }

    readonly property QtObject list: QtObject {
        property real horizontalPadding: root.spacing.medium
        property real verticalPadding: 10
        property real gap: 12
        property real segmentedGap: 2
        property real innerRadius: 4
        property real outerRadius: 16
        property real hoverRadius: 12
        property real iconSize: 20
        property real avatarSize: 40
        property real oneLineHeight: 56
        property real twoLineHeight: 72
        property real threeLineHeight: 88
        property real labelHeight: 24
        property real supportingHeight: 20
        property real captionHeight: 16
        property real disabledOpacity: 0.38
        property real focusThickness: 3
        property real draggedElevation: 8
        property color containerColor: Theme.colors.surface
        property color selectedColor: Theme.colors.secondaryContainer
        property color labelColor: Theme.colors.onSurface
        property color supportingColor: Theme.colors.onSurfaceVariant
        property color selectedContentColor: Theme.colors.onSecondaryContainer
    }

    readonly property color dividerColor: Theme.colors.outlineVariant

    function contentColorFor(background) {
        return toolbar.contentColorFor(background);
    }

    readonly property QtObject divider: QtObject {
        property color color: Theme.colors.outlineVariant
        property real thickness: 1
        property real inset: root.spacing.medium
        property real margin: root.spacing.small
        property real supportingTextGap: root.spacing.xSmall
    }

    readonly property QtObject snackbar: QtObject {
        property real singleLineHeight: 48
        property real twoLineHeight: 68
        property real maximumWidth: 600
        property real margin: 12
        property real padding: 16
        property real actionPadding: 8
        property real actionBottom: 4
        property real lineHeight: 20
        property real iconSize: 24
        property real shape: 4
        property real elevation: 6
        property color shadowColor: Theme.colors.shadow
        property color containerColor: Theme.colors.inverseSurface
        property color contentColor: Theme.colors.inverseOnSurface
        property color actionColor: Theme.colors.inversePrimary
        property color dismissActionContentColor: Theme.colors.inverseOnSurface
        property QtObject supportingText: Typography.bodyMedium
        property QtObject actionLabel: Typography.labelLarge
        property QtObject fade: root.animation.expressiveFastEffects
        property QtObject scale: root.animation.expressiveFastSpatial
        property real hiddenScale: 0.8
    }

    readonly property QtObject slider: QtObject {
        property var trackHeights: [16, 24, 40, 56, 96]
        property var handleHeights: [44, 44, 52, 68, 108]
        property var trackCorners: [8, 8, 12, 16, 28]
        property var iconSizes: [0, 0, 24, 24, 32]
        property var iconPaddings: [0, 0, 6, 6, 8]
        property real handleWidth: 4
        property real activeHandleWidth: 2
        property real handleGap: 6
        property real focusGap: 8
        property real innerCorner: 2
        property real stopSize: 4
        property real stopInset: 4
        property real minimumTarget: 48
        property real defaultLength: 240
        property real valueIndicatorWidth: 48
        property real valueIndicatorHeight: 44
        property real valueIndicatorGap: 12
        property real focusOffset: 2
        property real focusThickness: 3
        property real disabledActiveOpacity: 0.38
        property real disabledInactiveOpacity: 0.12
        property real disabledHandleOpacity: 0.38
        property color handleColor: Theme.colors.primary
        property color activeTrackColor: Theme.colors.primary
        property color inactiveTrackColor: Theme.colors.secondaryContainer
        property color activeTickColor: Theme.colors.secondaryContainer
        property color inactiveTickColor: Theme.colors.primary
        property color disabledColor: Theme.colors.onSurface
        property color disabledActiveTickColor: Theme.colors.onSurface
        property color valueIndicatorColor: Theme.colors.inverseSurface
        property color valueIndicatorTextColor: Theme.colors.inverseOnSurface
        property color focusColor: Theme.colors.secondary
        property QtObject valueIndicatorFont: Typography.labelLarge
        property QtObject motion: root.animation.expressiveFastEffects
    }

    readonly property QtObject sideSheet: QtObject {
        property real width: 256
        property real maxWidth: 400
        property real margin: 16
        property real corner: 16
        property real padding: 24
        property real navigationPadding: 16
        property real gap: 12
        property real iconSize: 24
        property real headerHeight: 72
        property QtObject headline: Typography.titleLarge
        property real headlineLineHeight: 28
        property real actionsHeight: 72
        property real actionsTop: 16
        property real actionsBottom: 24
        property color standardColor: Theme.colors.surface
        property color modalColor: Theme.colors.surfaceContainerLow
        property color contentColor: Theme.colors.onSurface
        property color headlineColor: Theme.colors.onSurfaceVariant
        property color iconColor: Theme.colors.onSurfaceVariant
        property color dividerColor: Theme.colors.outlineVariant
        property color scrimColor: Theme.colors.scrim
        property real scrimOpacity: 0.32
        property QtObject showMotion: root.animation.expressiveDefaultSpatial
        property QtObject hideMotion: root.animation.expressiveFastSpatial
        property QtObject scrimMotion: root.animation.expressiveEffects
    }

    readonly property QtObject bottomSheet: QtObject {
        property real maxWidth: 640
        property real wideBreakpoint: 640
        property real compactMargin: 72
        property real wideMargin: 56
        property real corner: 28
        property real handleWidth: 32
        property real handleHeight: 4
        property real handlePadding: 22
        property real handleTarget: 48
        property real handleOpacity: 0.4
        property real focusOffset: 2
        property real focusThickness: 3
        property real scrimOpacity: 0.32
        property real tonalElevation: 1
        property real positionalThreshold: 56
        property real velocityThreshold: 125
        property color containerColor: Theme.colors.surfaceContainerLow
        property color contentColor: Theme.colors.onSurface
        property color handleColor: Theme.colors.onSurfaceVariant
        property color focusColor: Theme.colors.secondary
        property color scrimColor: Theme.colors.scrim
        property color shadowColor: Theme.colors.shadow
        property QtObject showMotion: root.animation.expressiveDefaultSpatial
        property QtObject hideMotion: root.animation.expressiveFastEffects
        property QtObject scrimMotion: root.animation.expressiveEffects
    }

    readonly property QtObject dialog: QtObject {
        property real compactLimit: 600
        property real minWidth: 280
        property real maxWidth: 560
        property real preferredWidth: 360
        property real margin: 24
        property real wideMargin: 56
        property real padding: 24
        property real gap: 16
        property real actionGap: 8
        property real radius: 28
        property real icon: 24
        property real iconSize: 24
        property real headerHeight: 56
        property real divider: root.divider.thickness
        property real scrimOpacity: 0.32
        property real enterScale: 0.9
        property int spatialDuration: root.durations.expressiveFastSpatial
        property int duration: root.durations.expressiveFastEffects
    }

    readonly property QtObject toolbar: QtObject {
        property real containerSize: 64
        property real dockedPadding: 16
        property real dockedSpacing: 32
        property real floatingPadding: 8
        property real itemSpacing: 4
        property real floatingShape: 9999
        property real horizontalMargin: 16
        property real verticalMargin: 24
        property real floatingElevation: 0
        property real floatingWithFabElevation: 1
        property real fabGap: 8
        property real fabSize: 56
        property real mediumFabSize: 80
        property real fabRadius: 16
        property real mediumFabRadius: 20
        property real fabIcon: 24
        property real mediumFabIcon: 28
        property real fabElevation: 3
        property real fabHoverElevation: 6
        property real mediumFabElevation: 3
        property real mediumFabHoverElevation: 6
        property real scrollThreshold: 40
        property real focusThickness: 3
        property real focusOffset: 2
        property real disabledOpacity: 0.38
        property real disabledContainerOpacity: 0.10
        property color standardContainerColor: Theme.colors.surfaceContainer
        property color standardContentColor: Theme.colors.onSurface
        property color standardSelectedContainerColor: Theme.colors.secondaryContainer
        property color standardSelectedContentColor: Theme.colors.onSecondaryContainer
        property color vibrantContainerColor: Theme.colors.primaryContainer
        property color vibrantContentColor: Theme.colors.onPrimaryContainer
        property color vibrantSelectedContainerColor: Theme.colors.surfaceContainer
        property color vibrantSelectedContentColor: Theme.colors.onSurface
        property color standardFabContainerColor: Theme.colors.primaryContainer
        property color standardFabContentColor: Theme.colors.onPrimaryContainer
        property color vibrantFabContainerColor: Theme.colors.tertiaryContainer
        property color vibrantFabContentColor: Theme.colors.onTertiaryContainer

        function contentColorFor(background) {
            if (Qt.colorEqual(background, standardContainerColor)) return standardContentColor;
            if (Qt.colorEqual(background, vibrantContainerColor)) return vibrantContentColor;
            const c = Theme.colors;
            if (Qt.colorEqual(background, c.inverseSurface)) return c.inverseOnSurface;
            for (const role of ["primary", "secondary", "tertiary", "error", "primaryContainer",
                                "secondaryContainer", "tertiaryContainer", "errorContainer"]) {
                if (Qt.colorEqual(background, c[role]))
                    return c["on" + role[0].toUpperCase() + role.slice(1)];
            }
            for (const role of ["surface", "surfaceDim", "surfaceBright", "surfaceContainerLowest",
                                "surfaceContainerLow", "surfaceContainer", "surfaceContainerHigh", "surfaceContainerHighest"]) {
                if (Qt.colorEqual(background, c[role])) return c.onSurface;
            }
            for (const role of ["primary", "secondary", "tertiary"]) {
                if (Qt.colorEqual(background, c[role + "Fixed"]) || Qt.colorEqual(background, c[role + "FixedDim"]))
                    return c["on" + role[0].toUpperCase() + role.slice(1) + "Fixed"];
            }
            return standardContentColor;
        }
        property color disabledColor: Theme.colors.onSurface
        property color focusColor: Theme.colors.secondary
        property color shadowColor: Theme.colors.shadow
    }

    readonly property QtObject appBar: QtObject {
        property int smallHeight: 64
        property int mediumHeight: 112
        property int mediumWithSubtitleHeight: 136
        property int largeHeight: 120
        property int largeWithSubtitleHeight: 152
        property int edge: 4
        property int titleInset: 16
        property int titleBottom: 12
        property int mediumTitleBottom: 24
        property int largeTitleBottom: 28
        property int searchGap: 8
        property int searchBreakpoint: 312
        property real searchWidthFraction: 0.5
        property int smallTitleLineHeight: 28
        property int smallSubtitleLineHeight: 16
        property int mediumTitleLineHeight: 36
        property int mediumSubtitleLineHeight: 20
        property int largeTitleLineHeight: 44
        property int largeSubtitleLineHeight: 24
        property QtObject smallTitle: Typography.titleLarge
        property QtObject smallSubtitle: Typography.labelMedium
        property QtObject mediumTitle: Typography.headlineMedium
        property QtObject mediumSubtitle: Typography.labelLarge
        property QtObject largeTitle: Typography.displaySmall
        property QtObject largeSubtitle: Typography.titleMedium
        property color containerColor: Theme.colors.surface
        property color scrolledContainerColor: Theme.colors.surfaceContainer
        property color navigationIconColor: Theme.colors.onSurface
        property color actionIconColor: Theme.colors.onSurfaceVariant
        property color titleColor: Theme.colors.onSurface
        property color subtitleColor: Theme.colors.onSurfaceVariant
        property color searchContainerColor: Theme.colors.surfaceContainer
        property color scrolledSearchContainerColor: Theme.colors.surfaceContainerHighest
        property QtObject motion: root.animation.expressiveEffects
    }

    readonly property QtObject search: QtObject {
        property real barHeight: 56
        property real minWidth: 360
        property real maxWidth: 720
        property real margin: 24
        property real expandedMargin: 12
        property real verticalPadding: 8
        property real actionSize: 48
        property real iconSize: 24
        property real avatarSize: 30
        property real actionPadding: 4
        property real textPadding: 16
        property real resultsRadius: 12
        property real resultsGap: 2
        property real minResultsHeight: 240
        property real maxResultsRatio: 2 / 3
        property real withGapMaxResultsRatio: 1 / 2
        property real dockedShape: 28
        property real fullScreenHorizontalPadding: 8
        property real focusOffset: 2
        property real focusThickness: 3
        property real disabledOpacity: 0.38
        property real scrimOpacity: 0.32
        property color scrimColor: Theme.colors.scrim
        property color containerColor: Theme.colors.surfaceContainerHigh
        property color fullScreenColor: Theme.colors.surfaceContainerLow
        property color inputColor: Theme.colors.onSurface
        property color supportingColor: Theme.colors.onSurfaceVariant
        property color leadingIconColor: Theme.colors.onSurface
        property color trailingIconColor: Theme.colors.onSurfaceVariant
        property color focusColor: Theme.colors.secondary
        property color cursorColor: Theme.colors.primary
        property color selectionColor: Theme.colors.primaryContainer
        property color selectedTextColor: Theme.colors.onPrimaryContainer
        property color shadowColor: Theme.colors.shadow
        property QtObject textStyle: Typography.bodyLarge
        property QtObject motion: root.animation.expressiveFastSpatial
        property int contentFadeDuration: 100
        property int contentFadeDelay: 50
    }

    readonly property QtObject scrollField: QtObject {
        property var minWidths: [100, 120, 186]
        property var horizontalPadding: [16, 16, 24]
        property real minimumHeight: 120
        property real containerHeight: 120
        property real itemHeight: 52
        property real minimumTarget: 48
        property real radius: 16
        property real outlineWidth: 2
        property real focusOffset: 2
        property real focusThickness: 3
        property real disabledOpacity: 0.38
        property color containerColor: Theme.colors.surfaceContainerLowest
        property color contentColor: Theme.colors.outline
        property color selectedContentColor: Theme.colors.onSurface
        property color disabledColor: Theme.colors.onSurface
        property color interactionColor: Theme.colors.onSurface
        property color focusIndicatorColor: Theme.colors.secondary
        property QtObject selectedStyle: Typography.displayLarge
        property int selectedWeight: Font.Medium
        property QtObject unselectedStyle: Typography.displayMedium
        property QtObject selectionMotion: root.animation.expressiveFastSpatial
        property QtObject snapMotion: root.animation.expressiveFastEffects
    }

    readonly property QtObject timePicker: QtObject {
        property real fieldWidth: 100
        property real wideFieldWidth: 132
        property real fieldHeight: 120
        property real fieldRadius: 16
        property real separator: 16
        property real target: 48
        property real activeHeight: 52
        property real scrollHeight: 2 * target + activeHeight
        property real inlinePeriod: 40
        property real modalPeriod: 56
        property real periodRadius: 12
        property real modalRadius: 28
        property real gap: 8
        property real padding: 12
        property real horizontalGap: 52
        property real dialSize: 256
        property real handle: 48
        property real center: 8
        property real track: 2
        property real outline: 2
        property real focusThickness: 3
        property real focusOffset: 2
        property real disabledOpacity: 0.38
        property real scrimOpacity: 0.32
        property real enterScale: 0.9
        property int spatialDuration: root.durations.expressiveFastSpatial
        property int duration: root.durations.expressiveFastEffects
    }

    readonly property QtObject datePicker: QtObject {
        property real cell: 48
        property real indicator: 40
        property real yearWidth: 72
        property real yearHeight: 36
        property real margin: 12
        property real width: 7 * cell + 2 * margin
        property real modalHeight: 568
        property real header: 120
        property real rangeHeader: 128
        property real dockedHeader: 64
        property real dockedRadius: 16
        property real modalRadius: 28
        property real fieldHeight: 56
        property real fieldRadius: 4
        property real outlineWidth: 1
        property real focusThickness: 3
        property real disabledOpacity: 0.38
        property real scrimOpacity: 0.32
        property real enterFraction: 0.72
        property real monthOffset: cell
        property int spatialDuration: root.durations.expressiveFastSpatial
        property int duration: root.durations.expressiveFastEffects
    }

    readonly property QtObject chip: QtObject {
        property real height: 32
        property real minimumTarget: 48
        property real radius: 12
        property real pressedRadius: 8
        property real iconSize: 18
        property real avatarSize: 24
        property real horizontalSpacing: 8
        property real compactHorizontalSpacing: 4
        property real iconPadding: 8
        property real avatarPadding: 4
        property real outlineWidth: 1
        property real focusThickness: 3
        property real focusOffset: 2
        property real disabledContentOpacity: 0.38
        property real disabledContainerOpacity: 0.12
        property real restingElevation: 1
        property real hoveredElevation: 3
        property real draggedElevation: 8
    }

    readonly property QtObject textField: QtObject {
        property real minWidth: 280
        property real minHeight: 56
        property real filledShape: 4
        property real outlinedShape: 4
        property real radius: 12
        property real outlineWidth: 1
        property real focusedOutlineWidth: 2
        property real cutoutPadding: 4
        property real horizontalPadding: 16
        property real verticalPadding: 8
        property real inputPadding: 16
        property real iconSize: 24
        property real actionSize: 48
        property real iconEdgePadding: 12
        property real iconGap: 16
        property real affixGap: 2
        property real supportingGap: 4
        property real aboveLabelHorizontalPadding: 4
        property real aboveLabelBottomPadding: 4
        property real supportingPadding: 16
        property real focusInset: 3
        property real focusThickness: 3
        property real cursorWidth: 2
        property QtObject inputStyle: Typography.bodyLarge
        property QtObject labelStyle: Typography.bodySmall
        property real inputLineHeight: 24
        property real labelLineHeight: 16
        property color filledContainerColor: Theme.colors.surfaceContainerHighest
        property color filledUnfocusedIndicatorColor: Theme.colors.onSurfaceVariant
        property color unfocusedIndicatorColor: Theme.colors.onSurfaceVariant
        property color focusedIndicatorColor: Theme.colors.primary
        property color focusedLabelColor: Theme.colors.primary
        property color outlinedUnfocusedBorderColor: Theme.colors.outline
        property color outlinedBorderColor: Theme.colors.outline
        property color hoverOutlineColor: Theme.colors.onSurface
        property color errorHoverOutlineColor: Theme.colors.onErrorContainer
        property color containerColor: Theme.colors.surfaceContainer
        property color outlineColor: Theme.colors.outlineVariant
        property color inputColor: Theme.colors.onSurface
        property color supportingColor: Theme.colors.onSurfaceVariant
        property color cursorColor: Theme.colors.primary
        property color focusColor: Theme.colors.primary
        property color selectionColor: Theme.colors.primaryContainer
        property color selectedTextColor: Theme.colors.onPrimaryContainer
        property color errorColor: Theme.colors.error
        property color errorContainerColor: Theme.colors.errorContainer
        property color errorContentColor: Theme.colors.onErrorContainer
        property color stateLayerColor: Theme.colors.onSurface
        property color errorStateLayerColor: Theme.colors.onError
        property color disabledColor: Theme.colors.onSurface
        property real filledDisabledContainerOpacity: 0.04
        property real disabledBorderOpacity: 0.12
        property real disabledOutlineOpacity: 0.12
        property real disabledContainerOpacity: 0.04
        property real disabledOpacity: 0.38
        property QtObject spatialMotion: root.fastSpatial
        property QtObject effectsMotion: root.fastEffects
        property QtObject placeholderMotion: root.slowEffects
    }

    readonly property QtObject tabs: QtObject {
        property real height: 48
        property real stackedHeight: 72
        property real iconSize: 24
        property real inlineSpacing: 8
        property real stackedBaselineOffset: 14
        property real stackedTwoLineBaselineOffset: 6
        property real stackedIconBaselineDistance: 20
        property real horizontalPadding: 16
        property real edgePadding: 52
        property real minTabWidth: 90
        property real indicatorInset: 0
        property real minIndicatorWidth: 24
        property real primaryIndicatorHeight: 3
        property real primaryIndicatorRadius: 3
        property real secondaryIndicatorHeight: 3
        property real focusThickness: 3
        property real focusInset: 3
        property real focusRadius: 12
        property QtObject typography: Typography.titleSmall
        property real lineHeight: 20
        property color containerColor: Theme.colors.surface
        property color primaryContentColor: Theme.colors.primary
        property color secondaryContentColor: Theme.colors.onSurface
        property color inactiveColor: Theme.colors.onSurfaceVariant
        property color interactionColor: Theme.colors.onSurface
        property color indicatorColor: Theme.colors.primary
        property color focusColor: Theme.colors.secondary
        property color dividerColor: Theme.colors.outlineVariant
        property color disabledColor: Theme.colors.onSurface
        property real disabledOpacity: 0.38
        property QtObject spatialMotion: root.defaultSpatial
        property QtObject selectMotion: root.animation.expressiveDefaultEffects
        property QtObject deselectMotion: root.animation.expressiveFastEffects
    }

    readonly property QtObject switchControl: QtObject {
        property real minimumTarget: 48
        property real trackWidth: 52
        property real trackHeight: 32
        property real outlineWidth: 2
        property real uncheckedSize: 16
        property real checkedSize: 24
        property real iconHandleSize: 24
        property real pressedSize: 28
        property real iconSize: 16
        property real stateLayerSize: 40
        property real focusThickness: 3
        property real focusOffset: 2
        property color focusIndicatorColor: Theme.colors.secondary
        property color checkedTrackColor: Theme.colors.primary
        property color checkedThumbColor: Theme.colors.onPrimary
        property color checkedIconColor: Theme.colors.onPrimaryContainer
        property color checkedBorderColor: "transparent"
        property color checkedActiveThumbColor: Theme.colors.primaryContainer
        property color checkedStateLayerColor: Theme.colors.primary
        property color uncheckedTrackColor: Theme.colors.surfaceContainerHighest
        property color uncheckedThumbColor: Theme.colors.outline
        property color uncheckedIconColor: Theme.colors.surfaceContainerHighest
        property color uncheckedBorderColor: Theme.colors.outline
        property color uncheckedActiveThumbColor: Theme.colors.onSurfaceVariant
        property color uncheckedStateLayerColor: Theme.colors.onSurface
        property color surfaceColor: Theme.colors.surface
        property color disabledColor: Theme.colors.onSurface
        property color disabledContainerColor: Theme.colors.surfaceContainerHighest
        property real disabledTrackOpacity: 0.12
        property real disabledContentOpacity: 0.38
        property QtObject spatialMotion: root.fastSpatial
        property QtObject colorMotion: root.animation.expressiveFastEffects
    }

    readonly property QtObject radioButton: QtObject {
        property real minimumTarget: 48
        property real stateLayerSize: 40
        property real iconSize: 20
        property real iconPadding: 2
        property real strokeWidth: 2
        property real dotSize: 12
        property real disabledOpacity: 0.38
        property real focusThickness: 3
        property real focusOffset: 2
        property color selectedColor: Theme.colors.primary
        property color unselectedColor: Theme.colors.onSurfaceVariant
        property color interactionColor: Theme.colors.onSurface
        property color disabledColor: Theme.colors.onSurface
        property color focusIndicatorColor: Theme.colors.secondary
        property QtObject dotMotion: root.fastSpatial
        property QtObject colorMotion: root.animation.expressiveDefaultEffects
    }

    readonly property QtObject checkBox: QtObject {
        property real minimumTarget: 48
        property real stateLayerSize: 40
        property real size: 18
        property real radius: 2
        property real outlineWidth: 2
        property real markWidth: 2
        property real focusThickness: 3
        property real focusOffset: 2
        property real disabledOpacity: 0.38
        property int transitionDuration: root.durations.expressiveFastEffects
    }

    readonly property QtObject carousel: QtObject {
        property real preferredItemWidth: 280
        property real itemHeight: 220
        property real anchorSize: 10
        property real smallWidth: 48
        property real minimumSmallWidth: 40
        property real maximumSmallWidth: 56
        property real spacing: 0
        property real radius: 28
        property real outlineWidth: 1
        property real disabledOpacity: 0.38
        property int snapDuration: root.durations.expressiveFastSpatial
        property real snapStiffness: 400
        property real maxFlickPagesPerSecond: 9
        property real decelerationPagesPerSecondSquared: 10
        property real wheelLineHeight: 16
        property int wheelSettleDelay: 100
    }

    readonly property QtObject card: QtObject {
        property real radius: 12
        property real padding: 16
        property real minimumTarget: 48
        property real outlineWidth: 1
        property real focusThickness: 3
        property real focusOffset: 2
        property real disabledOutlineOpacity: 0.12
        property real disabledContainerOpacity: 0.38
        property real disabledContentOpacity: 0.38
        property real restingElevation: 1
        property real hoveredElevation: 3
        property real draggedElevation: 8
        property real flatHoveredElevation: 1
        property real flatDraggedElevation: 6
    }

    readonly property QtObject badge: QtObject {
        property real dotSize: 6
        property real height: 16
        property real maximumWidth: 34
        property real horizontalPadding: 4
        property real trailingInset: 12
        property real bottomFromTop: 14
        property QtObject typography: Typography.labelSmall
        property color containerColor: Theme.colors.error
        property color contentColor: Theme.colors.onError
    }

    readonly property QtObject tooltip: QtObject {
        property QtObject typography: Typography.bodySmall
        property int showDelay: 500
        property int dismissDelay: 1500
        property real minimumWidth: 40
        property real minimumHeight: 24
        property real plainMaximumWidth: 200
        property real maximumWidth: 320
        property real horizontalPadding: 8
        property real verticalPadding: 4
        property real gap: 4
        property real edgePadding: 8
        property real cornerRadius: 4
        property real radius: 4
        property real caretWidth: 16
        property real caretHeight: 8
        property real richMinimumWidth: 40
        property real richMinimumHeight: 24
        property real richHorizontalPadding: 16
        property real richTopPadding: 12
        property real richBottomPadding: 8
        property real richNoActionBottomPadding: 16
        property real richTextSpacing: 4
        property real richActionGap: 12
        property real richSpacing: 8
        property real richElevation: 3
        property real richCornerRadius: 12
        property real richRadius: 12
        property QtObject titleTypography: Typography.titleSmall
        property QtObject supportingTypography: Typography.bodyMedium
    }

    readonly property QtObject fab: QtObject {
        property real minimumTarget: 48
        property real focusThickness: 3
        property real focusOffset: 2
        property real disabledContainerOpacity: 0.10
        property real disabledContentOpacity: 0.38
        property real restingElevation: 6
        property real hoveredElevation: 8
        property real focusedElevation: 6
        property real pressedElevation: 6
        property real loweredElevation: 1
        property real loweredHoveredElevation: 3
        property real shadowBlur: 6
        property real shadowOffsetY: 3
        property var sizes: ({
            small: { height: 40, icon: 24, radius: 12 },
            fab: { height: 56, icon: 24, radius: 16 },
            medium: { height: 80, icon: 28, radius: 20 },
            large: { height: 96, icon: 36, radius: 28 }
        })
        property var extendedSizes: ({
            baseline: { height: 56, minWidth: 80, icon: 24, radius: 16, startPadding: 16, endPadding: 20, textPadding: 20, gap: 12, font: Typography.labelLarge },
            small: Object.assign({}, sizes.fab, { padding: 16, gap: 8, font: Typography.titleMedium }),
            medium: Object.assign({}, sizes.medium, { padding: 26, gap: 12, font: Typography.titleLarge }),
            large: Object.assign({}, sizes.large, { padding: 28, gap: 16, font: Typography.headlineSmall })
        })
    }

    // Sample the unit-mass step response as cubic Hermite segments. Spatial springs
    // overshoot, whereas critically damped effects remain in the opacity range.
    component MotionSpring: QtObject {
        required property int duration
        required property real stiffness
        required property real dampingRatio
        readonly property var curve: {
            const omega = Math.sqrt(stiffness);
            const decay = dampingRatio * omega;
            const frequency = Math.sqrt(Math.max(0, stiffness - decay * decay));
            // QEasingCurve in Qt 6.8 supports at most ten cubic segments.
            const steps = 10;
            const dt = duration / (1000 * steps);
            const points = [];
            let y = 0, slope = 0;
            for (let i = 1; i <= steps; ++i) {
                const t = i * dt;
                const e = Math.exp(-decay * t);
                const s = frequency ? Math.sin(frequency * t) / frequency : t;
                const value = i === steps ? 1 : 1 - e * (Math.cos(frequency * t) + decay * s);
                const tangent = i === steps ? 0 : e * stiffness * s * dt / 3;
                points.push((i - 2/3) / steps, y + slope, (i - 1/3) / steps, value - tangent,
                            i / steps, value);
                y = value;
                slope = tangent;
            }
            return points;
        }
    }
    readonly property MotionSpring defaultSpatial: MotionSpring {
        stiffness: 380; dampingRatio: 0.8; duration: root.durations.expressiveDefaultSpatial
    }
    readonly property MotionSpring fastSpatial: MotionSpring {
        stiffness: 800; dampingRatio: 0.6; duration: root.durations.expressiveFastSpatial
    }
    readonly property MotionSpring fastEffects: MotionSpring {
        stiffness: 3800; dampingRatio: 1; duration: root.durations.expressiveFastEffects
    }
    readonly property MotionSpring slowEffects: MotionSpring {
        stiffness: 800; dampingRatio: 1; duration: root.durations.expressiveSlowEffects
    }

    readonly property QtObject menu: QtObject {
        property real minimumWidth: 112
        property real maximumWidth: 280
        property real edge: 8
        property real verticalMargin: 48
        property real verticalPadding: 8
        property real padding: 4
        property real supportingInset: 2
        property real groupPadding: 2
        property real groupSpacing: 2
        property real groupLabelHeight: 32
        property real groupLabelEndPadding: 4
        property real groupRadius: root.shapes.large
        property real inactiveRadius: root.shapes.small
        property real disabledOpacity: 0.38
        property real innerRadius: root.shapes.extraSmall
        property real itemRadius: root.shapes.medium
        property real selectedRadius: root.shapes.medium
        property real focusThickness: 3
        property real focusInset: 2
        property color focusColor: Theme.colors.secondary
        property real itemHeight: 44
        property real targetHeight: 48
        property real iconSize: 20
        property real classicIconSize: 24
        property real spacing: 8
        property real horizontalPadding: 12
        property real itemVerticalPadding: 12
        property real scrollWidth: 4
        property color scrollColor: Theme.colors.outline
        property QtObject label: Typography.labelLarge
        property QtObject supporting: Typography.bodyMedium
        property QtObject trailing: Typography.labelLarge
        property real closedScale: 0.8
        property QtObject motion: root.fastSpatial
        property QtObject effectsMotion: root.fastEffects
    }

    readonly property QtObject fabMenu: QtObject {
        property real closeSize: 56
        property real closeIcon: 20
        property real closeGap: 8
        property real itemGap: 4
        property real edgePadding: 16
        property real itemHeight: 56
        property real itemHorizontalPadding: 24
        property real itemIconSpacing: 8
        property real itemIconSize: 24
        property QtObject itemFont: Typography.titleMedium
        property QtObject staggerMotion: root.slowEffects
        property QtObject itemMotion: root.fastSpatial
        property QtObject effectsMotion: root.fastEffects
    }

    readonly property QtObject splitButton: QtObject {
        property real spacing: 2
        property int rotationDuration: 350
        property var rotationCurve: [0.27, 1.06, 0.18, 1, 1, 1]
        // Unexpanded arrows are optically shifted toward the inner seam.
        property var sizes: ({
            extraSmall: { inner: 4, active: 8, endPadding: 10, arrow: 22, width: 48, shift: 1 },
            small: { inner: 4, active: 12, endPadding: 12, arrow: 22, width: 48, shift: 1 },
            medium: { inner: 4, active: 12, endPadding: 24, arrow: 26, width: 56, shift: 2 },
            large: { inner: 8, active: 20, endPadding: 48, arrow: 38, width: 96, shift: 3 },
            extraLarge: { inner: 12, active: 20, endPadding: 64, arrow: 50, width: 136, shift: 6 }
        })
    }

    readonly property QtObject buttonGroup: QtObject {
        property real connectedSpacing: 2
        property real expandedRatio: 0.15
        property var sizes: ({
            extraSmall: { spacing: 18, inner: 4, pressed: 2 },
            small: { spacing: 12, inner: 8, pressed: 4 },
            medium: { spacing: 8, inner: 8, pressed: 4 },
            large: { spacing: 8, inner: 16, pressed: 12 },
            extraLarge: { spacing: 8, inner: 20, pressed: 16 }
        })
    }

    readonly property QtObject button: QtObject {
        property real minWidth: 58
        property real minHeight: 40
        property real classicIconSize: 18
        property real classicHorizontalPadding: 24
        property real classicWithIconStartPadding: 16
        property real classicVerticalPadding: 8
        property real textButtonHorizontalPadding: 12
        property real textButtonWithIconEndPadding: 16
        property real restingElevation: 1
        property real hoveredElevation: 3
        property real minimumTarget: 48
        property real focusThickness: 3
        property real focusOffset: 2
        property real disabledContainerOpacity: 0.10
        property real tonalDisabledContainerOpacity: 0.12
        property real disabledOutlineOpacity: 0.10
        property real disabledContentOpacity: 0.38
        property var sizes: ({
            extraSmall: { height: 32, padding: 12, verticalPadding: 6, icon: 20, gap: 4, square: 12, pressed: 8, outline: 1, font: Typography.labelLarge },
            small: { height: 40, padding: 16, verticalPadding: 10, icon: 20, gap: 8, square: 12, pressed: 8, outline: 1, font: Typography.labelLarge },
            medium: { height: 56, padding: 24, verticalPadding: 16, icon: 24, gap: 8, square: 16, pressed: 12, outline: 1, font: Typography.titleMedium },
            large: { height: 96, padding: 48, verticalPadding: 32, icon: 32, gap: 12, square: 28, pressed: 16, outline: 2, font: Typography.headlineSmall },
            extraLarge: { height: 136, padding: 64, verticalPadding: 48, icon: 40, gap: 16, square: 28, pressed: 16, outline: 3, font: Typography.headlineLarge }
        })
    }

    readonly property QtObject iconButton: QtObject {
        property real minimumTarget: 48
        property real focusThickness: 3
        property real focusOffset: 2
        property real disabledContainerOpacity: 0.10
        property real disabledContentOpacity: 0.38
        property var sizes: ({
            extraSmall: { height: 32, widths: { narrow: 28, uniform: 32, wide: 40 }, icon: 20, square: 12, pressed: 8, outline: 1 },
            small: { height: 40, widths: { narrow: 32, uniform: 40, wide: 52 }, icon: 24, square: 12, pressed: 8, outline: 1 },
            medium: { height: 56, widths: { narrow: 48, uniform: 56, wide: 72 }, icon: 24, square: 16, pressed: 12, outline: 1 },
            large: { height: 96, widths: { narrow: 64, uniform: 96, wide: 128 }, icon: 32, square: 28, pressed: 16, outline: 2 },
            extraLarge: { height: 136, widths: { narrow: 104, uniform: 136, wide: 184 }, icon: 40, square: 28, pressed: 16, outline: 3 }
        })
    }

    readonly property QtObject animation: QtObject {
        readonly property QtObject standard: QtObject {
            readonly property int duration: root.durations.normal
            readonly property int type: Easing.BezierSpline
            readonly property var bezierCurve: root.curves.standard
        }
        readonly property QtObject standardAccel: QtObject {
            readonly property int duration: root.durations.normal
            readonly property int type: Easing.BezierSpline
            readonly property var bezierCurve: root.curves.standardAccel
        }
        readonly property QtObject standardDecel: QtObject {
            readonly property int duration: root.durations.normal
            readonly property int type: Easing.BezierSpline
            readonly property var bezierCurve: root.curves.standardDecel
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
        readonly property QtObject expressiveEffects: QtObject {
            readonly property int duration: root.durations.expressiveDefaultEffects
            readonly property int type: Easing.BezierSpline
            readonly property var bezierCurve: root.curves.expressiveDefaultEffects
        }
    }
}
