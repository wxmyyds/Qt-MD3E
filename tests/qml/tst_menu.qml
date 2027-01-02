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
            LayoutMirroring.childrenInherit: true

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
                    trailingIcon: M.DropdownMenuItemTrailingLabel { Text { text: "Ctrl+N" } }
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
                    M.DropdownMenuGroupLabel { objectName: "displayLabel"; Text { text: "Display" } }
                    M.CheckableDropdownMenuItem {
                        objectName: "chkGrid"
                        checked: eHost.gridChecked
                        checkedLeadingIcon: MaterialSymbol { text: "check" }
                        onCheckedChange: v => eHost.gridChecked = v
                        shapes: M.MenuDefaults.itemShape(0, 1)
                        colors: eHost.vibrant ? M.MenuDefaults.selectableItemVibrantColors() : M.MenuDefaults.selectableItemColors()
                        text: Text { text: "Show grid" }
                        supportingText: Text { text: "Snap items to cells" }
                    }
                }

                Item { implicitHeight: M.MenuDefaults.groupSpacing }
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

    M.MenuAnchorPositionCustom {
        id: customPosition
        xCandidates: scope => [-scope.menuSize.width, scope.anchorBounds.x + 12]
        yCandidates: scope => [scope.windowSize.height, scope.anchorBounds.y + 8]
    }

    Component {
        id: dynamicPosition
        M.MenuAnchorPositionCustom {
            xCandidates: () => [80]
            yCandidates: () => [96]
        }
    }

    Component {
        id: menuSpec
        QtObject {
            property bool focusable: false
            property real width: 3
            property color color: "red"
            property real start: 13
            property real top: 11
            property real end: 15
            property real bottom: 9
            property real spacing: 23
            property real topStart: 6
        }
    }

    Component {
        id: scrollingHost
        Item {
            id: anchor
            x: 125; y: 96; width: 80; height: 40
            property bool open: false
            property int count: 15
            property int activated: -1
            M.DropdownMenu {
                objectName: "scrollMenu"
                expanded: anchor.open
                onDismissRequest: () => anchor.open = false
                Repeater {
                    model: anchor.count
                    delegate: M.DropdownMenuItem {
                        id: option
                        required property int index
                        objectName: "option-" + index
                        text: Text { text: "Option " + option.index }
                        onClick: () => { anchor.activated = option.index; anchor.open = false; }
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
            verify(itemNew.activeFocus);
            const label = findChild(itemNew, "menuItemText").item;
            verify(surf.width >= itemNew.implicitWidth);
            verify(label.width >= label.implicitWidth && !label.truncated);
            compare(label.lineCount, 1);
            compare(itemShare.width, itemNew.width);
            compare(findChild(itemNew, "menuItemInput").Accessible.description, "Ctrl+N");
            compare(itemNew._textColor, Theme.colors.onSurface);
            compare(itemNew._leadingColor, Theme.colors.onSurfaceVariant);

            // Disabled item ignores clicks
            mouseClick(itemDis);
            compare(h.clicks, 0);

            keyClick(Qt.Key_Down);
            verify(itemShare.activeFocus && !itemDis.activeFocus);
            verify(findChild(itemShare, "menuItemFocus").visible);
            keyClick(Qt.Key_N);
            verify(itemNew.activeFocus);
            keyClick(Qt.Key_Up);
            verify(itemShare.activeFocus);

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
            const support = findChild(chk, "menuItemSupporting").item;
            compare(g1.parent.y - g0.parent.y - g0.height, 2);
            compare(g1.width, g0.width);
            verify(chk.activeFocus);
            verify(chk.height > 48);
            verify(support.width >= support.implicitWidth && !support.truncated);
            compare(support.font.pixelSize, Typography.bodyMedium.pixelSize);
            compare(support.lineCount, 1);
            compare(findChild(chk, "menuItemInput").Accessible.description, support.text);
            compare(chk._selectedState, false);
            mouseClick(chk);
            compare(h.gridChecked, true);
            compare(chk._containerColor, Theme.colors.tertiaryContainer);
            compare(chk._textColor, Theme.colors.onTertiaryContainer);
            const leading = findChild(chk, "menuItemLeading");
            verify(leading.visible);
            compare(leading.item.text, "check");
            tryCompare(leading, "opacity", 1);
            tryCompare(findChild(chk, "menuItemSurface"), "color", chk._containerColor);

            const selName = get("selName"), selDate = get("selDate");
            compare(selName._selectedState, true);
            // A selection does not create a check mark unless the caller supplied one.
            verify(!findChild(selName, "menuItemLeading").item);
            compare(selDate._selectedState, false);
            keyClick(Qt.Key_Down);
            verify(selName.activeFocus);
            keyClick(Qt.Key_Down);
            verify(selDate.activeFocus);
            keyClick(Qt.Key_Return);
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

        function test_positions_data() {
            return [
                { tag: "below", side: M.MenuAnchorPosition.Below, x: 205, y: 235 },
                { tag: "above", side: M.MenuAnchorPosition.Above, x: 205, y: 115 },
                { tag: "left", side: M.MenuAnchorPosition.Left, x: 85, y: 195 },
                { tag: "right", side: M.MenuAnchorPosition.Right, x: 285, y: 195 },
                { tag: "start-rtl", side: M.MenuAnchorPosition.Start, rtl: true, x: 275, y: 195 },
                { tag: "end-rtl", side: M.MenuAnchorPosition.End, rtl: true, x: 75, y: 195 },
                { tag: "left-rtl", side: M.MenuAnchorPosition.Left, rtl: true, x: 75, y: 195 },
                { tag: "below-rtl", side: M.MenuAnchorPosition.Below, rtl: true, x: 155, y: 235 },
                { tag: "custom", side: customPosition, x: 217, y: 203 }
            ];
        }
        function test_positions(data) {
            const provider = M.MenuDefaults.rememberDropdownMenuPopupPositionProvider(data.side, Qt.point(5, -5));
            const position = provider.calculatePosition(Qt.rect(200, 200, 80, 40), Qt.size(640, 480),
                data.rtl ? Qt.RightToLeft : Qt.LeftToRight, Qt.size(120, 80));
            compare(position, Qt.point(data.x, data.y));
        }

        function test_destroyedCustomPosition() {
            const anchor = dynamicPosition.createObject(scene);
            const provider = M.MenuDefaults.rememberDropdownMenuPopupPositionProvider(anchor);
            const position = () => provider.calculatePosition(Qt.rect(200, 200, 80, 40),
                Qt.size(640, 480), Qt.LeftToRight, Qt.size(120, 80));
            compare(position(), Qt.point(80, 96));
            anchor.destroy();
            tryCompare(provider, "_position", null);
            compare(position(), Qt.point(200, 240));
        }

        function test_detachProviderInCandidate() {
            const h = createTemporaryObject(expressivePopupHost, scene);
            const menu = findChild(h, "expPopup");
            const anchor = dynamicPosition.createObject(h);
            let yCalls = 0;
            anchor.xCandidates = () => { menu.popupPositionProvider = null; return [80]; };
            anchor.yCandidates = () => { ++yCalls; return [96]; };
            menu.popupPositionProvider = M.MenuDefaults.rememberDropdownMenuPopupPositionProvider(anchor);
            h.open = true;
            compare(menu.popupPositionProvider, null);
            compare(yCalls, 0);
            menu.popupPositionProvider = M.MenuDefaults.rememberDropdownMenuPopupPositionProvider(M.MenuAnchorPosition.Below);
            compare(get("dropdownMenuExpressivePopup").x, h.x);
        }

        function test_destroyedClassicMenuSpecs() {
            const h = createTemporaryObject(classicMenuHost, scene);
            const menu = findChild(h, "classicMenu");
            const spec = menuSpec.createObject(h);
            menu.properties = spec;
            menu.border = spec;
            spec.destroy();
            tryCompare(menu, "properties", null);
            compare(menu.border, null);
            h.open = true;
            verify(get("itemNew").activeFocus);
            const item = get("itemNew");
            const layout = menuSpec.createObject(h);
            item.shape = layout;
            item.contentPadding = layout;
            item.horizontalArrangement = layout;
            const input = findChild(item, "menuItemInput");
            compare(input.Accessible.role, Accessible.Button);
            layout.destroy();
            tryCompare(input.Accessible, "role", Accessible.MenuItem);
            compare(item.shape, null);
            compare(item.contentPadding, null);
            compare(item.horizontalArrangement, null);
            item.width += 10;
            compare(item.height, 48);
        }

        function test_destroyedGroupedMenuSpecs() {
            const h = createTemporaryObject(expressivePopupHost, scene, {open: true});
            const group = get("group0"), label = get("displayLabel"), item = get("chkGrid");
            const surface = findChild(group, "dropdownMenuGroupSurface");
            const spec = menuSpec.createObject(h);
            group.border = spec;
            group.contentPadding = spec;
            group.shapes.shape = spec;
            group.shapes.inactiveShape = spec;
            label.padding = spec;
            item.shapes.shape = spec;
            item.shapes.selectedShape = spec;
            compare(surface.border.width, 3);
            compare(item.shapes.selectedShape, spec);
            spec.destroy();
            tryVerify(() => surface.border.width === 0);
            compare(group.contentPadding, null);
            compare(group.shapes.shape, null);
            compare(group.shapes.inactiveShape, null);
            compare(label.padding, null);
            compare(item.shapes.shape, null);
            compare(item.shapes.selectedShape, null);
            h.gridChecked = true;
            label.width += 10;
            tryCompare(findChild(item, "menuItemSurface"), "topLeftRadius", 0);
        }

        function test_popupPositionAndMotion() {
            const h = createTemporaryObject(expressivePopupHost, scene, { x: 440, y: 88 });
            const menu = findChild(h, "expPopup");
            menu.popupPositionProvider = M.MenuDefaults.rememberDropdownMenuPopupPositionProvider(M.MenuAnchorPosition.End);
            h.open = true;
            const popup = get("dropdownMenuExpressivePopup");
            tryVerify(() => popup.zoom > 0.8 && popup.opacity > 0);
            tryCompare(popup, "zoom", 1);
            compare(popup.x + popup.width, h.x);
            compare(popup.y, h.y);
            compare(menu.popupPositionProvider.transformOrigin.x, 1);
            keyClick(Qt.Key_Down);
            verify(get("selName").activeFocus);
            h.open = false;
            tryVerify(() => popup.zoom < 1 && popup.opacity < 1);
            h.open = true;
            tryCompare(popup, "zoom", 1);
            tryCompare(popup, "opacity", 1);
            verify(get("chkGrid").activeFocus);
            keyClick(Qt.Key_Escape);
            tryCompare(h, "open", false);
            tryCompare(popup, "visible", false);
        }

        function test_naturalWidthChanges() {
            const h = createTemporaryObject(classicMenuHost, scene, { rtl: true, x: 250 });
            h.open = true;
            const popup = get("dropdownMenuPopup");
            const item = get("itemNew");
            const label = findChild(item, "menuItemText").item;
            const width = popup.width;
            compare(popup.x + popup.width, h.x + h.width);
            // Use glyphs in the bundled font so wrapping does not depend on system CJK fonts.
            label.text = "Save all changes to this workspace, create a backup and synchronize documents across devices before closing the application";
            tryCompare(popup, "width", 280);
            tryVerify(() => label.lineCount > 1 && label.height > 48);
            tryVerify(() => item.height >= label.height);
            verify(!label.truncated && label.width > 0);
            compare(popup.x + popup.width, h.x + h.width);
            item.visible = false;
            tryCompare(popup, "width", 112);
            label.text = "New file";
            item.visible = true;
            tryCompare(popup, "width", width);
            tryCompare(label, "lineCount", 1);
        }

        function test_reopenAfterScroll_data() {
            return [{ tag: "light", key: Qt.Key_Return }, { tag: "dark", key: Qt.Key_Space }];
        }
        function test_reopenAfterScroll(data) {
            Theme.setThemeMode(data.tag);
            const h = createTemporaryObject(scrollingHost, scene);
            const menu = findChild(h, "scrollMenu");
            h.open = true;
            const popup = get("dropdownMenuPopup"), view = get("menuViewport");
            tryCompare(popup, "opened", true);
            keyClick(Qt.Key_End);
            const offset = menu.scrollState.value;
            verify(offset > 0 && get("option-14").activeFocus);
            keyClick(Qt.Key_Escape);
            tryCompare(popup, "visible", false);

            h.open = true;
            tryCompare(popup, "opened", true);
            compare(view.contentY, offset);
            let first = -1;
            for (let i = 0; i < h.count; ++i) {
                const item = get("option-" + i);
                const y = item.mapToItem(view, 0, 0).y;
                if (y >= 0 && y + item.height <= view.height) {
                    first = i;
                    break;
                }
            }
            verify(first > 0 && get("option-" + first).activeFocus);
            keyClick(data.key);
            compare(h.activated, first);
            verify(!h.open);
        }

        function test_scrollFocusAndDisabledRows() {
            const h = createTemporaryObject(scrollingHost, scene);
            const menu = findChild(h, "scrollMenu");
            h.open = true;
            const popup = get("dropdownMenuPopup"), view = get("menuViewport");
            tryCompare(popup, "opened", true);
            const partial = get("option-5"), target = get("option-7");
            get("option-6").enabled = false;
            const offset = partial.mapToItem(view.contentItem, 0, partial.height / 2).y;
            menu.scrollState.value = offset;
            compare(view.contentY, offset);
            verify(target.activeFocus);
            keyClick(Qt.Key_Down);
            verify(get("option-8").activeFocus);
            menu.scrollState.value += 1;
            verify(get("option-8").activeFocus);

            h.open = false;
            tryCompare(popup, "visible", false);
            for (let i = 7; i < h.count; ++i) findChild(view, "option-" + i).enabled = false;
            h.open = true;
            tryCompare(popup, "opened", true);
            compare(view.contentY, offset + 1);
            keyClick(Qt.Key_Return);
            keyClick(Qt.Key_Space);
            compare(h.activated, -1);
            verify(h.open);
            keyClick(Qt.Key_Home);
            verify(get("option-0").activeFocus);
            keyClick(Qt.Key_Return);
            compare(h.activated, 0);
        }

        function test_scrollAndDismissPolicy() {
            const h = createTemporaryObject(scrollingHost, scene);
            const menu = findChild(h, "scrollMenu");
            menu.properties = { focusable: true, dismissOnBackPress: false, dismissOnClickOutside: false };
            h.open = true;
            const popup = get("dropdownMenuPopup");
            const view = get("menuViewport");
            tryCompare(popup, "height", scene.height - 96);
            compare(popup.y, 48);
            const bar = get("menuScrollBar");
            verify(bar.visible && bar.size > 0 && bar.size < 1);
            verify(get("option-0").activeFocus);
            keyClick(Qt.Key_End);
            const last = get("option-14");
            verify(last.activeFocus);
            verify(last.mapToItem(view, 0, last.height).y <= view.height + 0.01);
            verify(menu.scrollState.value > 0 && bar.position > 0);
            keyClick(Qt.Key_Down);
            verify(get("option-0").activeFocus);
            menu.scrollState.value = menu.scrollState.maxValue;
            compare(view.contentY, view.contentHeight - view.height);
            keyClick(Qt.Key_Home);
            verify(view.contentY <= 8);
            keyClick(Qt.Key_Escape);
            mouseClick(scene, 12, 12);
            verify(h.open);
            h.count = 2;
            tryVerify(() => !view.interactive && view.contentY === 0);
            verify(!bar.visible);
            menu.properties = M.MenuDefaults.defaultMenuProperties;
            keyClick(Qt.Key_Escape);
            tryCompare(h, "open", false);
        }

        function test_interaction_data() { return [{ tag: "light" }, { tag: "dark" }]; }
        function test_interaction(data) {
            Theme.setThemeMode(data.tag);
            const h = createTemporaryObject(expressivePopupHost, scene);
            h.open = true;
            const group = get("group0"), chk = get("chkGrid");
            const g0 = findChild(group, "dropdownMenuGroupSurface");
            const surface = findChild(chk, "menuItemSurface");
            const input = findChild(chk, "menuItemInput");
            const leading = findChild(chk, "menuItemLeading");
            tryCompare(get("dropdownMenuExpressivePopup"), "zoom", 1);
            compare(input.Accessible.role, Accessible.CheckBox);
            compare(input.Accessible.name, "Show grid");
            mouseMove(chk);
            tryVerify(() => input.hovered);
            mousePress(chk);
            verify(input.down);
            mouseRelease(chk);
            verify(h.gridChecked && input.Accessible.checked);
            tryCompare(surface, "color", Theme.colors.tertiaryContainer);
            tryCompare(leading, "opacity", 1);
            chk.enabled = false;
            verify(!input.enabled && !input.down);
            tryCompare(surface, "color", chk.colors.disabledContainerColor);
            mouseClick(chk);
            verify(h.gridChecked);
            chk.enabled = true;
            mouseMove(get("selDate"));
            tryCompare(g0, "topLeftRadius", M.MenuDefaults.inactiveGroupShape);
            mouseMove(chk);
            tryCompare(g0, "topLeftRadius", M.MenuDefaults.standaloneGroupShape);
            mouseClick(chk);
            tryVerify(() => !leading.item);
            compare(h.gridChecked, false);
        }

        function test_anchorVisibilityAndExit() {
            const host = createTemporaryObject(classicMenuHost, scene, {open: true});
            const popup = get("dropdownMenuPopup");
            tryCompare(popup, "opened", true);
            host.visible = false;
            verify(!popup.visible && !popup.opened);
            verify(host.open);
            host.visible = true;
            tryCompare(popup, "opened", true);
            verify(get("itemNew").activeFocus);
            host.open = false;
            keyClick(Qt.Key_Return);
            compare(host.clicks, 0);
            tryCompare(popup, "visible", false);
        }

        function test_anchorMovesAndHostControlsDismissal() {
            const h = createTemporaryObject(classicMenuHost, scene, { x: 144 });
            const menu = findChild(h, "classicMenu");
            menu.onDismissRequest = () => ++h.dismisses;
            h.open = true;
            const popup = get("dropdownMenuPopup");
            tryCompare(popup, "opened", true);
            h.x += 50;
            h.y += 50;
            tryCompare(popup, "x", h.x);
            tryCompare(popup, "y", h.y + h.height);
            keyClick(Qt.Key_Escape);
            compare(h.dismisses, 1);
            verify(popup.opened && h.open);
            mouseClick(scene, 10, 10);
            compare(h.dismisses, 2);
            verify(popup.opened && h.open);
            h.open = false;
            tryCompare(popup, "visible", false);
            compare(h.dismisses, 2);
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
