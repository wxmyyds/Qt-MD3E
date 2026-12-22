import QtQuick

AppBarFrame {
    id: bar
    required property Component title
    property Component subtitle
    property int titleHorizontalAlignment: Qt.AlignLeft
    property real expandedHeight: _spec.smallHeight
    readonly property QtObject colors: QtObject {
        property color containerColor: bar._spec.containerColor
        property color scrolledContainerColor: bar._spec.scrolledContainerColor
        property color navigationIconContentColor: bar._spec.navigationIconColor
        property color actionIconContentColor: bar._spec.actionIconColor
        property color titleContentColor: bar._spec.titleColor
        property color subtitleContentColor: bar._spec.subtitleColor
    }
    property QtObject _titleStyle
    property QtObject _subtitleStyle
    property real _titleLineHeight
    property real _subtitleLineHeight
    readonly property bool _flexible: _titleStyle !== null
    readonly property bool _center: titleHorizontalAlignment === Qt.AlignHCenter
    readonly property real _fraction: _limit < 0 ? _offset / _limit : 0
    readonly property real _leading: Math.max(_spec.titleInset, _start + _spec.edge)
    readonly property real _trailing: Math.max(_spec.titleInset, _end + _spec.edge)
    readonly property real _reserve: Math.max(_leading, _trailing)
    readonly property bool _symmetric: _center && _room > 2 * _reserve
    _background: _scrolled ? colors.scrolledContainerColor : colors.containerColor
    _navigationColor: colors.navigationIconContentColor
    _actionColor: colors.actionIconContentColor
    _fullHeight: _flexible ? Math.max(expandedHeight, _minimumHeight + expanded.height + _spec.titleBottom) : expandedHeight
    Column {
        id: compact
        objectName: "appBarCompact"
        x: bar._left + (bar._symmetric ? bar._reserve : bar._rtl ? bar._trailing : bar._leading)
        width: Math.max(0, bar._room - (bar._symmetric ? 2 * bar._reserve : bar._leading + bar._trailing))
        y: bar._rowY + (bar._rowHeight - height) / 2
        opacity: bar._flexible ? bar._fraction : 1
        visible: opacity > 0 && bar._fullHeight + bar._offset > 0
        AppBarLabel {
            width: parent.width; sourceComponent: bar.title
            headline: true; centered: bar._center; multiline: false
            style: bar._spec.smallTitle; ink: bar.colors.titleContentColor
            lineHeight: bar._spec.smallTitleLineHeight
            exposed: compact.opacity >= 0.5
        }
        AppBarLabel {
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
        y: bar._rowY + bar._fullHeight - height - bar._spec.titleBottom
        opacity: 1 - compact.opacity
        visible: bar._flexible && opacity > 0
        AppBarLabel {
            width: parent.width; sourceComponent: bar._flexible ? bar.title : null
            headline: true; centered: bar._center; multiline: true
            style: bar._titleStyle; ink: bar.colors.titleContentColor
            lineHeight: bar._titleLineHeight
            exposed: expanded.opacity > 0.5
        }
        AppBarLabel {
            width: parent.width; sourceComponent: bar._flexible ? bar.subtitle : null
            centered: bar._center; multiline: true
            style: bar._subtitleStyle; ink: bar.colors.subtitleContentColor
            lineHeight: bar._subtitleLineHeight
            exposed: expanded.opacity > 0.5
        }
    }
}
