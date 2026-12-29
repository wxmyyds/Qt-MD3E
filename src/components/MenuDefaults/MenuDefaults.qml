pragma Singleton
import QtQuick
import QtQuick.Layouts
import MD3E.Color
import MD3E.Theme

QtObject {
    readonly property QtObject defaultMenuProperties: QtObject {
        readonly property bool focusable: true
        readonly property bool dismissOnBackPress: true
        readonly property bool dismissOnClickOutside: true
    }
    readonly property real tonalElevation: Appearance.elevation.level0
    readonly property real shadowElevation: Appearance.elevation.level2
    readonly property real leadingIconSize: Appearance.menu.iconSize
    readonly property real trailingIconSize: Appearance.menu.iconSize
    readonly property real shape: Appearance.shapes.extraSmall
    readonly property color containerColor: Theme.colors.surfaceContainer
    readonly property color groupStandardContainerColor: Theme.colors.surfaceContainerLow
    readonly property color groupVibrantContainerColor: Theme.colors.tertiaryContainer

    function _corners(top, bottom) {
        return { topStart: top, topEnd: top, bottomStart: bottom, bottomEnd: bottom };
    }
    readonly property var leadingGroupShape: _corners(standaloneGroupShape, middleGroupShape)
    readonly property real middleGroupShape: Appearance.menu.inactiveRadius
    readonly property var trailingGroupShape: _corners(middleGroupShape, standaloneGroupShape)
    readonly property real standaloneGroupShape: Appearance.menu.groupRadius
    readonly property real inactiveGroupShape: Appearance.menu.inactiveRadius
    readonly property var leadingItemShape: _corners(Appearance.menu.itemRadius, middleItemShape)
    readonly property real middleItemShape: Appearance.menu.innerRadius
    readonly property var trailingItemShape: _corners(middleItemShape, Appearance.menu.itemRadius)
    readonly property real standaloneItemShape: middleItemShape
    readonly property real selectedItemShape: Appearance.menu.selectedRadius

    readonly property real groupSpacing: Appearance.menu.groupSpacing
    function _padding(horizontal, vertical) {
        return { start: horizontal, end: horizontal, top: vertical, bottom: vertical };
    }
    readonly property var horizontalDividerPadding: _padding(Appearance.menu.horizontalPadding, Appearance.menu.groupPadding)
    readonly property var dropdownMenuGroupLabelHorizontalPadding: ({
        start: Appearance.menu.horizontalPadding, end: Appearance.menu.groupLabelEndPadding, top: 0, bottom: 0
    })
    readonly property var dropdownMenuItemTrailingLabelHorizontalPadding: _padding(0, 0)
    readonly property var dropdownMenuItemHorizontalArrangement: ({
        spacing: Appearance.menu.spacing, leadingSpacing: Appearance.menu.spacing, trailingSpacing: Appearance.menu.spacing
    })
    readonly property var dropdownMenuItemContentPadding: _padding(Appearance.menu.horizontalPadding, 0)
    readonly property var dropdownMenuSelectableItemContentPadding: _padding(Appearance.menu.horizontalPadding, Appearance.menu.itemVerticalPadding)
    readonly property var dropdownMenuGroupContentPadding: _padding(0, Appearance.menu.groupPadding)

    readonly property Component _itemColorsFactory: Component { MenuItemColors {} }
    readonly property Component _selColorsFactory: Component { SelectableMenuItemColors {} }
    readonly property Component _itemShapesFactory: Component { MenuItemShapes {} }
    readonly property Component _groupShapesFactory: Component { MenuGroupShapes {} }
    readonly property Component _positionFactory: Component { DropdownMenuPopupPositionProvider {} }

    function rememberDropdownMenuPopupPositionProvider(dropdownMenuAnchorPosition, offset = Qt.point(0, 0)) {
        return _positionFactory.createObject(null, { _position: dropdownMenuAnchorPosition, _offset: offset });
    }

    function groupShapes(overrides = {}) {
        return _groupShapesFactory.createObject(null, {
            shape: overrides.shape ?? standaloneGroupShape,
            inactiveShape: overrides.inactiveShape ?? inactiveGroupShape
        });
    }
    function groupShape(index, count) {
        return groupShapes({ shape: count === 1 ? standaloneGroupShape : index === 0 ? leadingGroupShape
            : index === count - 1 ? trailingGroupShape : middleGroupShape });
    }
    function itemShapes(overrides = {}) {
        return _itemShapesFactory.createObject(null, {
            shape: overrides.shape ?? standaloneItemShape,
            selectedShape: overrides.selectedShape ?? selectedItemShape
        });
    }
    function itemShape(index, count) {
        return itemShapes({ shape: count === 1 ? standaloneItemShape : index === 0 ? leadingItemShape
            : index === count - 1 ? trailingItemShape : middleItemShape });
    }

    // Keep the scheme bindings on the returned palette, including when a caller
    // stores it instead of evaluating the factory again on theme changes.
    function _colors(vibrant, selectable, overrides) {
        const text = Qt.binding(() => vibrant ? Theme.colors.onTertiaryContainer : Theme.colors.onSurface);
        const icon = Qt.binding(() => vibrant ? Theme.colors.onTertiaryContainer : Theme.colors.onSurfaceVariant);
        const disabled = Qt.binding(() => ColorScheme.applyAlpha(
            vibrant ? Theme.colors.onTertiaryContainer : Theme.colors.onSurface, Appearance.menu.disabledOpacity));
        const container = Qt.binding(() => vibrant ? Theme.colors.tertiaryContainer : Theme.colors.surfaceContainerLow);
        const values = {
            textColor: overrides.textColor ?? text,
            leadingIconColor: overrides.leadingIconColor ?? icon,
            disabledTextColor: overrides.disabledTextColor ?? disabled,
            disabledLeadingIconColor: overrides.disabledLeadingIconColor ?? disabled
        };
        if (!selectable) {
            values.trailingIconColor = overrides.trailingIconColor ?? icon;
            values.disabledTrailingIconColor = overrides.disabledTrailingIconColor ?? disabled;
            if (vibrant) values.containerColor = values.disabledContainerColor = container;
            return _itemColorsFactory.createObject(null, values);
        }
        const selected = Qt.binding(() => vibrant ? Theme.colors.onTertiary : Theme.colors.onTertiaryContainer);
        values.containerColor = overrides.containerColor ?? container;
        values.disabledContainerColor = overrides.disabledContainerColor ?? container;
        values.trailingContentColor = overrides.trailingContentColor ?? icon;
        values.disabledTrailingContentColor = overrides.disabledTrailingContentColor ?? disabled;
        values.selectedContainerColor = overrides.selectedContainerColor
            ?? Qt.binding(() => vibrant ? Theme.colors.tertiary : Theme.colors.tertiaryContainer);
        values.selectedTextColor = overrides.selectedTextColor ?? selected;
        values.selectedLeadingIconColor = overrides.selectedLeadingIconColor ?? selected;
        values.selectedTrailingContentColor = overrides.selectedTrailingContentColor ?? selected;
        return _selColorsFactory.createObject(null, values);
    }
    function itemColors(overrides = {}) { return _colors(false, false, overrides); }
    function itemVibrantColors(overrides = {}) { return _colors(true, false, overrides); }
    function selectableItemColors(overrides = {}) { return _colors(false, true, overrides); }
    function selectableItemVibrantColors(overrides = {}) { return _colors(true, true, overrides); }

    function _styleText(item, slot) {
        if (Qt.colorEqual(item.color, "black")) item.color = Qt.binding(() => slot.contentColor);
        item.font.family = Qt.binding(() => slot.textStyle.family);
        item.font.pixelSize = Qt.binding(() => slot.textStyle.pixelSize);
        item.font.weight = Qt.binding(() => slot.textStyle.weight);
        item.font.letterSpacing = Qt.binding(() => slot.textStyle.letterSpacing);
        item.lineHeightMode = Text.FixedHeight;
        item.lineHeight = Qt.binding(() => slot.textStyle.lineHeight);
        item.height = Qt.binding(() => item.lineCount * slot.textStyle.lineHeight);
        item.horizontalAlignment = Text.AlignLeft;
        item.verticalAlignment = Text.AlignVCenter;
        if (item.wrapMode === Text.NoWrap && item.elide === Text.ElideNone) item.wrapMode = Text.Wrap;
        item.Accessible.ignored = true;
    }

    component DropdownMenuGroupLabel: Item {
        id: label
        default required property Component content
        property int contentAlignment: Qt.AlignVCenter | Qt.AlignLeft
        property var padding: MenuDefaults.dropdownMenuGroupLabelHorizontalPadding
        readonly property real _start: padding.start ?? 0
        readonly property real _end: padding.end ?? 0
        readonly property real _top: padding.top ?? 0
        readonly property real _bottom: padding.bottom ?? 0
        implicitWidth: Math.min(Appearance.menu.maximumWidth, Math.max(Appearance.menu.minimumWidth,
            Math.ceil(_start + groupText.implicitWidth + _end)))
        implicitHeight: Math.max(Appearance.menu.groupLabelHeight, _top + groupText.height + _bottom)
        Layout.fillWidth: true
        LayoutMirroring.childrenInherit: true
        Accessible.role: Accessible.Heading
        Accessible.name: groupText.item instanceof Text ? groupText.item.text : ""

        Loader {
            id: groupText
            readonly property color contentColor: {
                for (let node = label.parent; node; node = node.parent) {
                    if (node._isMenuGroup) return Appearance.contentColorFor(node.containerColor);
                }
                return Theme.colors.onSurface;
            }
            readonly property QtObject textStyle: Appearance.menu.label
            readonly property real available: Math.max(0, label.width - label._start - label._end)
            readonly property real freeY: label.height - label._top - label._bottom - height
            readonly property real start: label._start + (label.contentAlignment & Qt.AlignHCenter
                ? (available - width) / 2 : label.contentAlignment & Qt.AlignRight ? available - width : 0)
            x: label.LayoutMirroring.enabled ? label.width - start - width : start
            y: label._top + (label.contentAlignment & Qt.AlignVCenter ? freeY / 2
                : label.contentAlignment & Qt.AlignBottom ? freeY : 0)
            width: Math.min(available, implicitWidth)
            sourceComponent: label.content
            onLoaded: if (item instanceof Text) MenuDefaults._styleText(item, groupText)
        }
    }

    component DropdownMenuItemTrailingLabel: Item {
        id: label
        default required property Component content
        property var padding: MenuDefaults.dropdownMenuItemTrailingLabelHorizontalPadding
        readonly property string _description: caption.item instanceof Text ? caption.item.text : ""
        implicitWidth: Math.ceil((padding.start ?? 0) + caption.implicitWidth + (padding.end ?? 0))
        implicitHeight: (padding.top ?? 0) + caption.height + (padding.bottom ?? 0)
        LayoutMirroring.childrenInherit: true
        Accessible.ignored: true

        Loader {
            id: caption
            readonly property color contentColor: label.parent?.contentColor ?? Theme.colors.onSurfaceVariant
            readonly property QtObject textStyle: Appearance.menu.trailing
            x: (label.LayoutMirroring.enabled ? label.padding.end : label.padding.start) ?? 0
            y: label.padding.top ?? 0
            width: Math.max(0, label.width - (label.padding.start ?? 0) - (label.padding.end ?? 0))
            sourceComponent: label.content
            onLoaded: if (item instanceof Text) MenuDefaults._styleText(item, caption)
        }
    }
}
