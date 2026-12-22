import QtQuick
import MD3E.Theme

NavigationDestination {
    id: root
    property bool expandedOnly: false
    property string section: ""
    spec: Appearance.navigationRail
    _bar: parent && parent.rail ? parent.rail : null
    readonly property real progress: _bar ? _bar.progress : 0
    readonly property bool horizontal: progress >= 0.5
    available: !!_bar && (!expandedOnly || horizontal)
    itemOrientation: horizontal ? "horizontal" : "vertical"
    layoutProgress: progress
    indicatorInset: fillIndicator ? spec.fullWidthInset : spec.edgeInset
    fillIndicator: !!_bar && _bar.fullWidthIndicator
    trailingBadge: horizontal
    wrapLabels: true
    labelStyle: horizontal ? spec.expandedTypography : spec.typography
    labelHeight: horizontal ? spec.expandedLabelHeight : spec.labelLineHeight
    width: parent ? parent.width : 0
    height: Math.max(horizontal ? spec.shortHeight : spec.containerHeight,
        horizontal ? fullPillHeight : verticalContentHeight + 2 * spec.verticalVerticalPadding)
    opacity: expandedOnly ? Math.max(0, 2 * progress - 1) : 1
    readonly property real sectionHeight: horizontal && section.length
        ? heading.implicitHeight + spec.sectionTop + spec.sectionBottom : 0
    y: _bar ? _bar.offsets[_bar.navItems.indexOf(root)] ?? 0 : 0
    onActiveFocusChanged: if (activeFocus && _bar) _bar.reveal(root)
    Text {
        id: heading
        objectName: "railSection"
        visible: root.sectionHeight > 0
        x: root.indicatorInset + root.spec.horizontalLeadingSpace
        y: -implicitHeight - root.spec.sectionBottom
        width: Math.max(0, root.width - 2 * x)
        text: root.section
        textFormat: Text.PlainText
        wrapMode: Text.Wrap
        horizontalAlignment: root.rtl ? Text.AlignRight : Text.AlignLeft
        font.family: root.spec.expandedTypography.family
        font.pixelSize: Math.round(root.spec.expandedTypography.pixelSize * root.textScale)
        font.weight: root.spec.expandedTypography.weight
        color: root.inactiveLabelColor
    }
}
