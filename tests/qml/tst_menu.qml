pragma ComponentBehavior: Bound
import QtQuick
import QtTest
import MD3E.Components as M
import MD3E.Icons
import MD3E.Theme

Item {
    id: scene
    width: 640
    height: 420

    Component {
        id: classicMenuHost
        Item {
            id: host
            x: 24; y: 24; width: 100; height: 40
            property bool open: false
            property int clicks: 0
            property int dismisses: 0
            property bool rtl: false
            LayoutMirroring.enabled: rtl

            M.Button {
                objectName: "classicTrigger"
                onClick: () => host.open = !host.open
                Text { text: "Options" }
            }

            M.DropdownMenu {
                objectName: "classicMenu"
                expanded: host.open
                onDismissRequest: () => { ++host.dismisses; host.open = false; }

                M.DropdownMenuItem {
                    objectName: "itemNew"
                    onClick: () => { ++host.clicks; host.open = false; }
                    leadingIcon: MaterialSymbol { text: "add" }
                    text: Text { text: "New file" }
                    trailingIcon: M.MenuDefaults.DropdownMenuItemTrailingLabel { text: "Ctrl+N" }
                }
                M.HorizontalDivider {}
                M.DropdownMenuItem {
                    objectName: "itemDisabled"
                    enabled: false
                    onClick: () => ++host.clicks
                    text: Text { text: "Delete" }
                }
                M.DropdownMenuItem {
                    objectName: "itemShare"
                    onClick: () => ++host.clicks
                    text: Text { text: "Share" }
                }
            }
        }
    }

    Component {
        id: expressivePopupHost
        Item {
            id: eHost
            x: 200; y: 24; width: 120; height: 40
            property bool open: false
            property bool gridChecked: false
            property int sortIndex: 0
            property bool vibrant: false

            M.Button {
                objectName: "expTrigger"
                onClick: () => eHost.open = !eHost.open
                Text { text: "View" }
            }

            M.DropdownMenuPopup {
                objectName: "expPopup"
                expanded: eHost.open
                onDismissRequest: () => eHost.open = false

                M.DropdownMenuGroup {
                    objectName: "group0"
                    shapes: M.MenuDefaults.groupShape(0, 2)
                    containerColor: eHost.vibrant ? M.MenuDefaults.groupVibrantContainerColor : M.MenuDefaults.groupStandardContainerColor
                    M.MenuDefaults.DropdownMenuGroupLabel { Text { text: "Display" } }
                    M.CheckableDropdownMenuItem {
                        objectName: "chkGrid"
                        checked: eHost.gridChecked
                        onCheckedChange: v => eHost.gridChecked = v
                        shapes: M.MenuDefaults.itemShape(0, 1)
                        colors: eHost.vibrant ? M.MenuDefaults.selectableItemVibrantColors() : M.MenuDefaults.selectableItemColors()
                        text: Text { text: "Show grid" }
                        supportingText: Text { text: "Snap items to cells" }
                    }
                }

                M.DropdownMenuGroup {
                    objectName: "group1"
                    shapes: M.MenuDefaults.groupShape(1, 2)
                    containerColor: eHost.vibrant ? M.MenuDefaults.groupVibrantContainerColor : M.MenuDefaults.groupStandardContainerColor
                    M.SelectableDropdownMenuItem {
                        objectName: "selName"
                        selected: eHost.sortIndex === 0
                        onClick: () => eHost.sortIndex = 0
                        shapes: M.MenuDefaults.itemShape(0, 2)
                        colors: eHost.vibrant ? M.MenuDefaults.selectableItemVibrantColors() : M.MenuDefaults.selectableItemColors()
                        text: Text { text: "Sort by name" }
                    }
                    M.SelectableDropdownMenuItem {
                        objectName: "selDate"
                        selected: eHost.sortIndex === 1
                        onClick: () => eHost.sortIndex = 1
                        shapes: M.MenuDefaults.itemShape(1, 2)
                        colors: eHost.vibrant ? M.MenuDefaults.selectableItemVibrantColors() : M.MenuDefaults.selectableItemColors()
                        text: Text { text: "Sort by date" }
                    }
                }
            }
        }
    }

    TestCase {
        name: "Menu"
        when: windowShown
        readonly property var win: scene.Window.window

        function cleanup() { Theme.reset(); }
        function get(name) {
            const o = findChild(win.contentItem, name);
            verify(!!o, name);
            return o;
        }

        function test_classicDropdownMenu_data() { return [{ tag: "light" }, { tag: "dark" }]; }
        function test_classicDropdownMenu(data) {
            Theme.setThemeMode(data.tag);
            const h = createTemporaryObject(classicMenuHost, scene);
            mouseClick(findChild(h, "classicTrigger"));
            verify(h.open);
            const surf = get("dropdownMenuSurface");
            compare(surf.radius, 4);
            compare(surf.color, Theme.colors.surfaceContainer);
            verify(surf.width >= 112 && surf.width <= 280);

            const itemNew = get("itemNew"), itemDis = get("itemDisabled"), itemShare = get("itemShare");
            compare(itemNew.height, 48);
            compare(itemNew._textColor, Theme.colors.onSurface);
            compare(itemNew._leadingColor, Theme.colors.onSurfaceVariant);

            // Disabled item ignores clicks
            mouseClick(itemDis);
            compare(h.clicks, 0);

            // Keyboard arrow navigation skips disabled item
            const inNew = findChild(itemNew, "menuItemInput");
            inNew.forceActiveFocus(Qt.TabFocusReason);
            inNew.focusReason = Qt.TabFocusReason;
            verify(findChild(itemNew, "menuItemFocus").visible);
            keyClick(Qt.Key_Down);
            verify(itemShare.activeFocus && !itemDis.activeFocus);

            // Escape dismisses
            keyClick(Qt.Key_Escape);
            tryCompare(h, "open", false);
            compare(h.dismisses, 1);

            // Click item activates & closes
            h.open = true;
            mouseClick(get("itemNew"));
            compare(h.clicks, 1);
            compare(h.open, false);
        }

        function test_expressiveGroupedCheckableAndSelectable() {
            const h = createTemporaryObject(expressivePopupHost, scene);
            mouseClick(findChild(h, "expTrigger"));
            verify(h.open);

            const g0 = findChild(get("group0"), "dropdownMenuGroupSurface");
            const g1 = findChild(get("group1"), "dropdownMenuGroupSurface");
            compare(g0.color, Theme.colors.surfaceContainerLow);
            compare(g0.topLeftRadius, 16);
            compare(g0.bottomLeftRadius, 8);
            compare(g1.topLeftRadius, 8);
            compare(g1.bottomLeftRadius, 16);

            const chk = get("chkGrid");
            verify(chk.height > 48); // has supportingText
            compare(chk._selectedState, false);
            mouseClick(chk);
            compare(h.gridChecked, true);
            compare(chk._containerColor, Theme.colors.tertiaryContainer);
            compare(chk._textColor, Theme.colors.onTertiaryContainer);
            // Default check icon automatically appears when checked
            verify(findChild(chk, "menuItemLeading").visible);

            const selName = get("selName"), selDate = get("selDate");
            compare(selName._selectedState, true);
            compare(selDate._selectedState, false);
            mouseClick(selDate);
            compare(h.sortIndex, 1);
            compare(selDate._selectedState, true);
            tryCompare(findChild(selDate, "menuItemSurface"), "topLeftRadius", 12);

            // Vibrant palette
            h.vibrant = true;
            compare(g0.color, Theme.colors.tertiaryContainer);
            compare(selDate._containerColor, Theme.colors.tertiary);
            compare(selDate._textColor, Theme.colors.onTertiary);

            // Click outside dismisses
            mouseClick(scene, 5, 400);
            tryCompare(h, "open", false);
        }

        function test_flipAboveNearBottomEdge() {
            const h = createTemporaryObject(classicMenuHost, scene, { y: 370 });
            h.open = true;
            const popup = get("dropdownMenuPopup");
            verify(popup.y < 370);
            h.open = false;
        }
    }
}
