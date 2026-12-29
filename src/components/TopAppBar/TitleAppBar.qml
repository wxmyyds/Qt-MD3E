import QtQuick

AppBarFrame {
    id: bar
    required property Component title
    property Component subtitle: null
    property int titleHorizontalAlignment: Qt.AlignLeft
    property real expandedHeight: _spec.smallHeight
    property TopAppBarColors colors: TopAppBarDefaults.topAppBarColors()

    property QtObject _titleStyle: null
    property QtObject _subtitleStyle: null
    property real _titleLineHeight: 0
    property real _subtitleLineHeight: 0
    property real _titleBottom: _spec.titleBottom

    readonly property bool _flexible: _titleStyle !== null
    readonly property bool _center: titleHorizontalAlignment === Qt.AlignHCenter
    readonly property real _fraction: _limit < 0 ? Math.max(0, Math.min(1, _offset / _limit)) : 0
    readonly property real _colorFraction: _flexible ? _fraction : (_scrolled ? 1 : 0)
    readonly property real _leading: Math.max(_spec.titleInset, _start + _spec.edge)
    readonly property real _trailing: Math.max(_spec.titleInset, _end + _spec.edge)
    readonly property real _available: Math.max(0, _room - _leading - _trailing)
    FontMetrics { id: titleMetrics; font: bar._titleStyle ?? bar._spec.smallTitle }
    FontMetrics { id: subMetrics; font: bar._subtitleStyle ?? bar._spec.smallSubtitle }
    readonly property real _effectiveBottom: {
        if (!_flexible) return _titleBottom;
        // Compose TwoRowsTopAppBar: paddingFromBottom = titleBottomPadding - (height - baseline)
        // AppBarLabel uses FixedHeight + AlignVCenter: baseline sits at (lineHeight + ascent - descent) / 2,
        // so (lineHeight - baseline) = (lineHeight - ascent + descent) / 2.
        const hasSub = expandedSub.height > 0;
        const lh = hasSub ? _subtitleLineHeight : _titleLineHeight;
        const fm = hasSub ? subMetrics : titleMetrics;
        const fromBottomToBaseline = Math.max(0, (lh - fm.ascent + fm.descent) / 2);
        return Math.max(0, Math.round(_titleBottom - fromBottomToBaseline));
    }

    _background: colors ? colors.containerColorFor(_colorFraction) : _spec.containerColor
    _navigationColor: colors ? colors.navigationIconContentColor : _spec.navigationIconColor
    _actionColor: colors ? colors.actionIconContentColor : _spec.actionIconColor
    // Compose TwoRowsTopAppBar: bottomRow maxLayoutHeight = max(expandedHeight - collapsedHeight, titlePlaceable.height);
    // paddingFromBottom is adjusted down to fit inside maxLayoutHeight rather than enlarging the bar.
    _fullHeight: _flexible ? Math.max(expandedHeight, _minimumHeight + expanded.height) : expandedHeight

    Column {
        id: compact
        objectName: "appBarCompact"
        readonly property real desiredWidth: Math.ceil(Math.max(compactTitle.item?.implicitWidth ?? 0,
                                                              compactSubtitle.item?.implicitWidth ?? 0))
        readonly property real start: bar._rtl ? bar._trailing : bar._leading
        x: bar._left + (bar._center ? Math.max(start, Math.min((bar._room - width) / 2,
            start + bar._available - width)) : start)
        width: bar._center ? Math.min(desiredWidth, bar._available) : bar._available
        y: bar._rowY + (bar._rowHeight - height) / 2
        // TopTitleAlphaEasing = CubicBezierEasing(0.8, 0, 0.8, 0.15)
        opacity: {
            if (!bar._flexible) return 1;
            const x = bar._fraction;
            if (x <= 0) return 0;
            if (x >= 1) return 1;
            // Solve 3*(1-t)^2*t*0.8 + 3*(1-t)*t^2*0.8 + t^3 = x for t, then evaluate y(t) = 3*(1-t)*t^2*0.15 + t^3
            let lo = 0, hi = 1;
            for (let i = 0; i < 14; ++i) {
                const m = (lo + hi) * 0.5;
                const om = 1 - m;
                const bx = 2.4 * om * m + m * m * m;
                if (bx < x) lo = m; else hi = m;
            }
            const t = (lo + hi) * 0.5;
            return 0.45 * (1 - t) * t * t + t * t * t;
        }
        visible: opacity > 0 && bar.implicitHeight > 0
        AppBarLabel {
            id: compactTitle
            width: parent.width; sourceComponent: bar.title
            headline: true; centered: bar._center; multiline: false
            style: bar._spec.smallTitle; ink: bar.colors.titleContentColor
            lineHeight: bar._spec.smallTitleLineHeight
            exposed: compact.opacity >= 0.5
        }
        AppBarLabel {
            id: compactSubtitle
            width: parent.width; sourceComponent: bar.subtitle
            centered: bar._center; multiline: false
            style: bar._spec.smallSubtitle; ink: bar.colors.subtitleContentColor
            lineHeight: bar._spec.smallSubtitleLineHeight
            exposed: compact.opacity >= 0.5
        }
    }

    Column {
        id: expanded
        objectName: "appBarExpanded"
        x: bar._left + bar._spec.titleInset
        width: Math.max(0, bar._room - 2 * bar._spec.titleInset)
        y: bar._rowY + Math.max(bar._minimumHeight, bar._fullHeight - height - bar._effectiveBottom)
        opacity: bar._flexible ? Math.max(0, Math.min(1, 1 - bar._fraction)) : 0
        visible: bar._flexible && opacity > 0
        AppBarLabel {
            width: parent.width; sourceComponent: bar._flexible ? bar.title : null
            headline: true; centered: bar._center; multiline: true
            style: bar._titleStyle; ink: bar.colors.titleContentColor
            lineHeight: bar._titleLineHeight
            exposed: expanded.opacity > 0.5
        }
        AppBarLabel {
            id: expandedSub
            width: parent.width; sourceComponent: bar._flexible ? bar.subtitle : null
            centered: bar._center; multiline: true
            style: bar._subtitleStyle; ink: bar.colors.subtitleContentColor
            lineHeight: bar._subtitleLineHeight
            exposed: expanded.opacity > 0.5
        }
    }
}
