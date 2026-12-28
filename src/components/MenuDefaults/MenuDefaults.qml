pragma Singleton
import QtQuick
import MD3E.Theme

QtObject {
    id: root

    readonly property real tonalElevation: 0
    readonly property real shadowElevation: Appearance.elevation.level2
    readonly property real shape: Appearance.shapes.extraSmall
    readonly property color containerColor: Theme.colors.surfaceContainer
    readonly property color groupStandardContainerColor: Theme.colors.surfaceContainerLow
    readonly property color groupVibrantContainerColor: Theme.colors.tertiaryContainer
    readonly property var dropdownMenuItemContentPadding: ({ start: 12, top: 0, end: 12, bottom: 0 })
    readonly property var dropdownMenuSelectableItemContentPadding: ({ start: 12, top: 12, end: 12, bottom: 12 })

    readonly property Component _itemColorsFactory: Component { MenuItemColors {} }
    readonly property Component _selColorsFactory: Component { SelectableMenuItemColors {} }
    readonly property Component _itemShapesFactory: Component { MenuItemShapes {} }
    readonly property Component _groupShapesFactory: Component { MenuGroupShapes {} }

    function itemColors(overrides = {}) {
        return _itemColorsFactory.createObject(null, overrides);
    }

    function itemVibrantColors(overrides = {}) {
        return _itemColorsFactory.createObject(null, Object.assign({
            textColor: Theme.colors.onTertiaryContainer,
            leadingIconColor: Theme.colors.onTertiaryContainer,
            trailingIconColor: Theme.colors.onTertiaryContainer
        }, overrides));
    }

    function selectableItemColors(overrides = {}) {
        return _selColorsFactory.createObject(null, overrides);
    }

    function selectableItemVibrantColors(overrides = {}) {
        return _selColorsFactory.createObject(null, Object.assign({
            textColor: Theme.colors.onTertiaryContainer,
            leadingIconColor: Theme.colors.onTertiaryContainer,
            trailingContentColor: Theme.colors.onTertiaryContainer,
            selectedContainerColor: Theme.colors.tertiary,
            selectedTextColor: Theme.colors.onTertiary,
            selectedLeadingIconColor: Theme.colors.onTertiary,
            selectedTrailingContentColor: Theme.colors.onTertiary
        }, overrides));
    }

    function itemShapes(overrides = {}) {
        return _itemShapesFactory.createObject(null, overrides);
    }

    function itemShape(index, count) {
        const outer = Appearance.menu.itemRadius; // 12
        const inner = Appearance.menu.innerRadius; // 4
        const top = index <= 0 ? outer : inner;
        const bottom = (count <= 1 || index >= count - 1) ? outer : inner;
        return _itemShapesFactory.createObject(null, {
            shape: { topStart: top, topEnd: top, bottomEnd: bottom, bottomStart: bottom },
            selectedShape: outer
        });
    }

    function groupShapes(overrides = {}) {
        return _groupShapesFactory.createObject(null, overrides);
    }

    function groupShape(index, count) {
        const outer = Appearance.menu.groupRadius; // 16
        const inner = Appearance.shapes.small; // 8
        const top = index <= 0 ? outer : inner;
        const bottom = (count <= 1 || index >= count - 1) ? outer : inner;
        return _groupShapesFactory.createObject(null, {
            shape: { topStart: top, topEnd: top, bottomEnd: bottom, bottomStart: bottom },
            inactiveShape: inner
        });
    }

    component DropdownMenuGroupLabel: Item {
        default property alias content: labelHost.data
        implicitWidth: Math.max(112, labelHost.childrenRect.width + 24)
        implicitHeight: Math.max(32, labelHost.childrenRect.height + 8)

        Item {
            id: labelHost
            x: 12
            anchors.verticalCenter: parent.verticalCenter
            implicitWidth: childrenRect.width
            implicitHeight: childrenRect.height
            function _style() {
                for (let i = 0; i < children.length; ++i) {
                    const ch = children[i];
                    if (ch instanceof Text) {
                        if (Qt.colorEqual(ch.color, "#000000"))
                            ch.color = Qt.binding(() => Theme.colors.onSurfaceVariant);
                        ch.font.family = Qt.binding(() => Typography.labelLarge.family);
                        ch.font.pixelSize = Qt.binding(() => Typography.labelLarge.pixelSize);
                        ch.font.weight = Qt.binding(() => Typography.labelLarge.weight);
                    }
                }
            }
            onChildrenChanged: _style()
            Component.onCompleted: _style()
        }
    }

    component DropdownMenuItemTrailingLabel: Text {
        font.family: Typography.labelLarge.family
        font.pixelSize: Typography.labelLarge.pixelSize
        font.weight: Typography.labelLarge.weight
        color: Theme.colors.onSurfaceVariant
    }
}
