pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import MD3E.Components as M
import MD3E.Icons

M.DropdownMenuPopup {
    id: root
    required property var entries
    required property string mode
    required property bool vibrant
    signal picked(string label)
    // Once opened, even a closed menu may own selection or scroll state.
    property bool openedOnce: false
    property var selection: []
    property Item activeChild: null
    readonly property var groups: {
        const result = [];
        entries.forEach((entry, index) => {
            if (index === 0 || entry.groupBreak === "gap")
                result.push({ start: index, items: [] });
            result[result.length - 1].items.push(entry);
        });
        return result;
    }
    popupPositionProvider: M.MenuDefaults.rememberDropdownMenuPopupPositionProvider(
        M.MenuAnchorPosition.Below, Qt.point(0, 0))
    onEntriesChanged: selection = entries.map(entry => !!entry.selected)
    onExpandedChanged: {
        if (expanded) openedOnce = true;
        else activeChild = null;
    }

    function choose(position, label, checked) {
        if (mode === "multiple") selection = selection.map((value, i) => i === position ? checked : value);
        if (mode === "single") selection = selection.map((_, i) => i === position);
        picked(label);
        if (mode !== "multiple") onDismissRequest();
    }

    Repeater {
        model: root.groups
        delegate: ColumnLayout {
            id: section
            required property int index
            required property var modelData
            Layout.fillWidth: true
            spacing: 0
            Item {
                visible: section.index > 0
                implicitHeight: M.MenuDefaults.groupSpacing
            }
            MenuGroup {
                menu: root
                items: section.modelData.items
                start: section.modelData.start
                objectName: root.objectName + "Group" + section.index
                shapes: M.MenuDefaults.groupShape(section.index, root.groups.length)
            }
        }
    }

    // Each branch keeps its popup on the invoking item, including during the exit transition.
    Component {
        id: childPopup
        M.DropdownMenuPopup {
            id: child
            required property var ownerMenu
            required property var entries
            required property string path
            property Item activeChild: null
            property Item focusedRow: null
            objectName: ownerMenu.objectName + "Submenu"
            expanded: ownerMenu.expanded && ownerMenu.activeChild === child
            popupPositionProvider: M.MenuDefaults.rememberDropdownMenuPopupPositionProvider(
                M.MenuAnchorPosition.End, Qt.point(0, 0))
            // The outer popup handles clicks outside the entire cascade. Qt restores
            // the previous popup's focus when this level finishes closing.
            properties: ({ focusable: true, dismissOnBackPress: true, dismissOnClickOutside: false })
            onExpandedChanged: if (!expanded) activeChild = null
            onDismissRequest: () => ownerMenu.activeChild = null
            MenuGroup {
                menu: child
                items: child.entries
                prefix: child.path
                objectName: child.objectName + "Group0"
                shapes: M.MenuDefaults.groupShape(0, 1)
            }
        }
    }

    component MenuGroup: M.DropdownMenuGroup {
        id: group
        required property var menu
        required property var items
        property int start: 0
        property string prefix: ""
        Layout.fillWidth: true
        containerColor: root.vibrant ? M.MenuDefaults.groupVibrantContainerColor : M.MenuDefaults.groupStandardContainerColor
        Repeater {
            model: group.items
            delegate: ColumnLayout {
                id: row
                required property int index
                required property var modelData
                readonly property int position: group.start + index
                readonly property string name: group.menu.objectName + "Row" + position
                readonly property var shapeSpec: M.MenuDefaults.itemShape(index, group.items.length)
                Layout.fillWidth: true
                spacing: 0
                Loader {
                    active: !!row.modelData.groupLabel || row.modelData.groupBreak === "divider"
                    visible: active
                    Layout.fillWidth: true
                    sourceComponent: ColumnLayout {
                        spacing: 0
                        M.MenuDefaults.DropdownMenuGroupLabel {
                            objectName: row.name + "Label"
                            visible: !!row.modelData.groupLabel
                            Layout.fillWidth: true
                            Text { text: row.modelData.groupLabel ?? "" }
                        }
                        M.HorizontalDivider {
                            objectName: row.name + "Divider"
                            readonly property var padding: M.MenuDefaults.horizontalDividerPadding
                            Layout.leftMargin: padding.start
                            Layout.rightMargin: padding.end
                            Layout.topMargin: padding.top
                            Layout.bottomMargin: padding.bottom
                        }
                    }
                }
                Loader {
                    Layout.fillWidth: true
                    sourceComponent: root.mode === "multiple" ? checkable : root.mode === "single" ? exclusive : action
                }
                Component { id: leading; MaterialSymbol { text: row.modelData.iconName } }
                Component { id: description; Text { text: row.modelData.supportingText } }
                Component {
                    id: shortcut
                    M.MenuDefaults.DropdownMenuItemTrailingLabel {
                        Text {
                            id: caption
                            objectName: row.name + "Shortcut"
                            text: row.modelData.trailingText
                            Shortcut {
                                sequence: caption.text
                                enabled: caption.visible && caption.enabled && group.menu.expanded && !group.menu.activeChild
                                onActivated: root.choose(row.position, group.prefix + row.modelData.text)
                            }
                        }
                    }
                }
                Component {
                    id: more
                    MaterialSymbol { text: root.LayoutMirroring.enabled ? "chevron_left" : "chevron_right" }
                }
                Component { id: badge; M.Badge { Text { text: row.modelData.badge } } }
                Component {
                    id: action
                    M.DropdownMenuItem {
                        id: command
                        property Item submenu: null
                        function openChild() {
                            if (!submenu) submenu = childPopup.createObject(command, {
                                ownerMenu: group.menu, entries: row.modelData.children,
                                path: group.prefix + row.modelData.text + " › "
                            });
                            if (group.menu.activeChild === submenu) {
                                // Clicking an opener after hover gives it mouse focus again.
                                if (activeFocus && submenu.focusedRow)
                                    submenu.focusedRow.forceActiveFocus(Qt.PopupFocusReason);
                                return;
                            }
                            if (!activeFocus) forceActiveFocus(Qt.MouseFocusReason);
                            group.menu.activeChild = submenu;
                        }
                        objectName: row.name
                        enabled: row.modelData.enabled !== false
                        shape: row.shapeSpec.shape
                        colors: root.vibrant ? M.MenuDefaults.itemVibrantColors() : M.MenuDefaults.itemColors()
                        leadingIcon: row.modelData.iconName ? leading : null
                        text: Text { text: row.modelData.text }
                        supportingText: row.modelData.supportingText ? description : null
                        trailingContent: row.modelData.children ? more : row.modelData.trailingText ? shortcut : row.modelData.badge ? badge : null
                        onClick: () => {
                            if (row.modelData.children) openChild();
                            else root.choose(row.position, group.prefix + row.modelData.text);
                        }
                        onActiveFocusChanged: if (activeFocus && group.menu !== root) group.menu.focusedRow = command
                        onHoveredChanged: {
                            if (!hovered || !group.menu.expanded) return;
                            if (row.modelData.children) openChild();
                            else group.menu.activeChild = null;
                        }
                        Keys.onPressed: event => {
                            const rtl = root.LayoutMirroring.enabled;
                            if (row.modelData.children && event.key === (rtl ? Qt.Key_Left : Qt.Key_Right)) {
                                event.accepted = true;
                                openChild();
                            } else if (group.menu !== root && event.key === (rtl ? Qt.Key_Right : Qt.Key_Left)) {
                                event.accepted = true;
                                group.menu.onDismissRequest();
                            }
                        }
                    }
                }
                Component {
                    id: checkable
                    M.CheckableDropdownMenuItem {
                        objectName: row.name
                        shapes: row.shapeSpec
                        colors: root.vibrant ? M.MenuDefaults.selectableItemVibrantColors() : M.MenuDefaults.selectableItemColors()
                        text: Text { text: row.modelData.text }
                        checked: !!root.selection[row.position]
                        checkedLeadingIcon: MaterialSymbol { text: "check" }
                        onCheckedChange: checked => root.choose(row.position, row.modelData.text, checked)
                    }
                }
                Component {
                    id: exclusive
                    M.SelectableDropdownMenuItem {
                        objectName: row.name
                        shapes: row.shapeSpec
                        colors: root.vibrant ? M.MenuDefaults.selectableItemVibrantColors() : M.MenuDefaults.selectableItemColors()
                        text: Text { text: row.modelData.text }
                        selected: !!root.selection[row.position]
                        selectedLeadingIcon: MaterialSymbol { text: "check" }
                        onClick: () => root.choose(row.position, row.modelData.text)
                    }
                }
            }
        }
    }
}
