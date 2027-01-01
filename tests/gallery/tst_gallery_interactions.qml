import QtQuick
import QtTest
import MD3E.Theme
import QtMD3E.Gallery

Item {
    width: 900
    height: 560

    Gallery {
        id: gallery
        anchors.fill: parent
        currentId: "Button"
    }

    TestCase {
        name: "GalleryInteractions"
        when: windowShown

        function control(name) {
            const item = findChild(gallery, name);
            verify(item !== null, name);
            return item;
        }

        function isDescendant(item, ancestor) {
            for (let current = item; current; current = current.parent) {
                if (current === ancestor)
                    return true;
            }
            return false;
        }

        function initTestCase() {
            verify(control("currentButton").visible);
            for (const name of ["IconButtonExample", "CardExample", "currentNavigationRail"])
                verify(!findChild(gallery, name), name + " created before first visit");
        }

        function test_pageNames() {
            const heading = control("pageHeading"), label = control("inspectorPageLabel");
            for (const page of gallery.pages) {
                gallery.currentId = page.id;
                compare(heading.text, page.name + " " + page.label);
                compare(label.text, "页面：" + page.label);
                compare(!!control("pageOptions").item, page.id !== "tokens", page.id);
            }
            gallery.currentId = "DatePicker";
            compare(control("date-modal").text, "模态日期选择器");
            gallery.currentId = "TimePicker";
            compare(control("time-input").text, "输入式时间选择器");
            gallery.currentId = "Chip";
            compare(control("chip-filter").text, "筛选标签");
            gallery.currentId = "Card";
            compare(control("card-variant-filled").text, "填充卡片");
            gallery.currentId = "Button";
        }

        function test_optionsLifetime() {
            gallery.currentId = "Button";
            const options = control("pageOptions");
            const old = control("squareMode");
            const initial = old.checked;
            old.click();
            compare(old.checked, !initial);
            gallery.currentId = "tokens";
            compare(options.item, null);
            tryVerify(() => !findChild(gallery, "squareMode"));
            gallery.currentId = "Button";
            const restored = control("squareMode");
            compare(restored.checked, !initial);
            restored.click();
            compare(restored.checked, initial);
        }

        function test_collapsedInspectorLeavesTabOrder() {
            const toggle = control("inspectorToggle");
            control("seedColorField").forceActiveFocus(Qt.TabFocusReason);
            toggle.click();
            tryVerify(() => !gallery.inspectorOpen);
            tryVerify(() => toggle.activeFocus);
            const field = control("seedColorField");
            verify(!field.enabled);
            control("currentButton").forceActiveFocus(Qt.TabFocusReason);
            for (let i = 0; i < 30; ++i) {
                keyClick(Qt.Key_Tab);
                wait(15);
                verify(!isDescendant(gallery.Window.window.activeFocusItem, control("inspectorPanel")));
            }
        }

        function test_tabFocusScrollsIntoBothViewports() {
            function inView(item, view) {
                const y = item.mapToItem(view, 0, 0).y;
                return y >= -1 && y + item.height <= view.availableHeight + 1;
            }
            const middle = control("size-extraLarge");
            const page = control("componentPage");
            const panel = control("inspectorPanel");
            const right = control("enablePreview");
            page.contentItem.contentY = 0;
            panel.contentItem.contentY = 0;
            verify(!inView(middle, page));
            verify(!inView(right, panel));
            control("size-large").forceActiveFocus(Qt.TabFocusReason);
            keyClick(Qt.Key_Tab);
            tryVerify(() => middle.activeFocus && inView(middle, page));
            control("leadingIcon").forceActiveFocus(Qt.TabFocusReason);
            keyClick(Qt.Key_Tab);
            tryVerify(() => right.activeFocus && inView(right, panel));
        }

        function test_pageSwitchCancelsPress() {
            for (const name of ["Button", "IconButton"]) {
                gallery.currentId = name;
                const b = control("current" + name);
                const example = control(name + "Example");
                const before = example.clicks;
                b.forceActiveFocus(Qt.TabFocusReason);
                keyPress(Qt.Key_Space);
                verify(b.pressed);
                gallery.currentId = "tokens";
                keyRelease(Qt.Key_Space);
                verify(!b.activeFocus && !b.pressed);
                compare(example.clicks, before);
            }
        }

        function test_previewRelease() {
            gallery.currentId = "Tabs";
            const first = control("tabs-primary");
            gallery.currentId = "Button";
            gallery.currentId = "Tabs";
            verify(waitForPolish(gallery.Window.window));
            compare(control("tabs-primary"), first);
            gallery.currentId = "Button";
            tryVerify(() => !findChild(gallery, "tabs-primary"));
            gallery.currentId = "Tabs";
            const section = control("tabs-primary");
            verify(waitForPolish(gallery.Window.window));
            mouseClick(control("tabs-primary-1"));
            compare(section.current, 1);
            gallery.currentId = "Divider";
            verify(control("horizontalDivider").visible);
            gallery.currentId = "Button";
            tryVerify(() => !findChild(gallery, "horizontalDivider"));
            gallery.currentId = "Tabs";
            compare(control("tabs-primary"), section);
            compare(section.current, 1);
            gallery.currentId = "Button";
        }

        function test_idlePreviewRelease() {
            for (const [page, name] of [["AppBar", "appBarFlickable"], ["Dialog", "openDialog"],
                    ["FloatingActionButtonMenu", "fabMenuToggle"], ["Slider", "galleryStandardSlider"],
                    ["SplitButton", "currentSplitButton"], ["Tooltip", "richTooltipAnchor"]]) {
                gallery.currentId = page;
                verify(control(name).visible);
                verify(waitForPolish(gallery.Window.window));
                gallery.currentId = "Button";
                tryVerify(() => !findChild(gallery, name), 5000, page);
            }
        }

        // grabImage(item) crops the window at the item's local position on
        // the software backend. Compare the actual label's rendered pixels.
        function labelPixels(label) {
            const window = gallery.Window.window.contentItem;
            const image = grabImage(window);
            const origin = label.mapToItem(window, 0, 0);
            const scale = gallery.GraphicsInfo.api === GraphicsInfo.Software
                ? gallery.Screen.devicePixelRatio : image.width / window.width;
            const x = Math.round(origin.x * scale), y = Math.round(origin.y * scale);
            const pixels = [];
            for (let dy = 0; dy < Math.round(label.height * scale); ++dy)
                for (let dx = 0; dx < Math.round(label.width * scale); ++dx)
                    pixels.push(image.pixel(x + dx, y + dy).toString());
            return pixels.join(",");
        }

        function test_sliderAndAppBarLifetime() {
            gallery.currentId = "Slider";
            const slider = control("galleryStandardSlider");
            const label = control("sliderVolumeLabel");
            verify(waitForRendering(label));
            const initial = labelPixels(label);
            slider.state.value = 35;
            tryVerify(() => initial !== labelPixels(label));
            const edited = labelPixels(label);
            gallery.currentId = "AppBar";
            const directory = control("appBarFlickable");
            tryVerify(() => directory.contentHeight > directory.height + 80);
            directory.contentY = 80;
            gallery.currentId = "Divider";
            verify(control("horizontalDivider").visible);
            gallery.currentId = "Slider";
            tryVerify(() => !findChild(gallery, "horizontalDivider"));
            compare(control("galleryStandardSlider"), slider);
            compare(slider.state.value, 35);
            tryVerify(() => edited === labelPixels(label));
            gallery.currentId = "AppBar";
            compare(control("appBarFlickable"), directory);
            compare(directory.contentY, 80);
        }

        function test_railScrollLifetime() {
            gallery.currentId = "NavigationRail";
            verify(control("currentNavigationRail").visible);
            gallery.currentId = "Badge";
            tryVerify(() => !findChild(gallery, "currentNavigationRail"));
            control("badge-NEW").click();
            gallery.currentId = "NavigationRail";
            tryVerify(() => !findChild(gallery, "currentBadge"));
            const tracks = control("navigationRailPage");
            tryVerify(() => tracks.contentHeight > tracks.height + 32);
            tracks.contentY = 32;
            gallery.currentId = "Badge";
            compare(control("currentBadgeText").text, "NEW");
            gallery.currentId = "Button";
            tryVerify(() => !findChild(gallery, "currentBadge"));
            gallery.currentId = "NavigationRail";
            compare(control("navigationRailPage"), tracks);
            compare(tracks.contentY, 32);
            gallery.currentId = "Button";
        }

        function test_pendingPreviewAction() {
            gallery.currentId = "LoadingIndicator";
            const action = control("loadingActionButton");
            action.click();
            verify(!action.enabled);
            gallery.currentId = "Switch";
            const sound = control("soundSwitch").checked;
            control("switch-sound").click();
            compare(control("soundSwitch").checked, !sound);
            gallery.currentId = "Button";
            tryVerify(() => !findChild(gallery, "soundSwitch"));
            gallery.currentId = "LoadingIndicator";
            compare(control("loadingActionButton"), action);
            tryVerify(() => action.enabled);
            gallery.currentId = "Switch";
            tryVerify(() => !findChild(gallery, "loadingActionButton"));
            compare(control("soundSwitch").checked, !sound);
            control("switch-sound").click();
            gallery.currentId = "Button";
        }

        function test_previewLifetime() {
            gallery.currentId = "Button";
            const example = control("ButtonExample");
            const button = control("currentButton");
            button.click();
            const clicks = example.clicks;
            gallery.currentId = "IconButton";
            tryVerify(() => control("currentIconButton").visible);
            verify(!button.visible);
            gallery.currentId = "Button";
            compare(control("ButtonExample"), example);
            compare(example.clicks, clicks);
            verify(button.visible);
            const icons = control("IconButtonExample");
            gallery.currentId = "IconButton";
            control("currentIconButton").click();
            compare(icons.clicks, 1);
            gallery.currentId = "Divider";
            verify(control("horizontalDivider").visible);
            gallery.currentId = "Button";
            tryVerify(() => !findChild(gallery, "horizontalDivider"));
            gallery.currentId = "IconButton";
            compare(control("IconButtonExample"), icons);
            compare(icons.clicks, 1);
            gallery.currentId = "Button";
        }

        function test_invalidSeedAndReset() {
            const field = control("seedColorField");
            field.forceActiveFocus();
            field.selectAll();
            keyClick(Qt.Key_Z);
            keyClick(Qt.Key_Z);
            keyClick(Qt.Key_Return);
            tryVerify(() => control("seedColorError").visible);
            compare(field.text, "zz");
            const originalSeed = Theme.seedColor.toString();
            control("resetTheme").click();
            tryVerify(() => field.text === Theme.seedColor.toString());
            compare(field.text, originalSeed);
            verify(!control("seedColorError").visible);
            field.forceActiveFocus();
            field.clear();
            field.insert(0, "#80112233");
            keyClick(Qt.Key_Return);
            compare(Theme.seedColor.toString(), "#80112233");
            compare(field.text, Theme.seedColor.toString());
        }

        function test_requestedAndEffectiveColorSpec() {
            Theme.setThemeScheme("scheme-rainbow");
            Theme.setColorSpec(2025);
            compare(Theme.colorSpec, 2025);
            compare(Theme.effectiveColorSpec, 2021);
            verify(control("requestedColorSpecLabel").text.indexOf("请求 2025 · 生效 2021") !== -1);
            verify(control("effectiveColorSpec").text.indexOf("请求 2025 · 生效 2021") !== -1);
            Theme.setThemeScheme("scheme-vibrant");
            compare(Theme.effectiveColorSpec, 2025);
            verify(Theme.setColorEngineName("static"));
            compare(Theme.effectiveColorSpec, 2021);
            verify(control("effectiveColorSpec").text.indexOf("请求 2025 · 生效 2021") !== -1);
        }

        function test_resetReappliesWallpaperSeed() {
            const originalSeed = gallery.wallpaperSeed;
            try {
                gallery.wallpaperSeed = "#123abc";
                control("seedColorField").text = "#abcdef";
                control("seedColorField").editingFinished();
                compare(Theme.seedColor.toString(), "#abcdef");
                Theme.reset();
                compare(Theme.seedColor.toString(), "#123abc");
                compare(control("seedColorField").text, "#123abc");
            } finally {
                gallery.wallpaperSeed = originalSeed;
                Theme.reset();
            }
        }

        // Inspect the composed window: a covered label can still have valid
        // text, geometry and visibility, and render fine in isolation.
        function hasContent(image, slot) {
            const origin = slot.mapToItem(gallery.Window.window.contentItem, 0, 0);
            const x = Math.round(origin.x), y = Math.round(origin.y);
            const corner = image.pixel(x, y);
            for (let dy = 1; dy < slot.height; ++dy) {
                for (let dx = 1; dx < slot.width; ++dx) {
                    if (!Qt.colorEqual(image.pixel(x + dx, y + dy), corner)) return true;
                }
            }
            return false;
        }

        function test_galleryBackgroundAndInitialMenu() {
            gallery.currentId = "Menu";
            const list = control("componentListSurface");
            const showcase = control("componentPreviewSurface");
            for (const dark of [true, false]) {
                Theme.setDark(dark);
                verify(waitForRendering(gallery));
                const image = grabImage(gallery);
                for (const area of [list, showcase]) {
                    const point = area.mapToItem(gallery, 4, 80);
                    compare(image.pixel(point.x, point.y), Theme.colors.surfaceContainer);
                }
                compare(control("menuArea").color, Theme.colors.surfaceBright);
                // Open the initial example directly, without recreating its delegates.
                mouseClick(control("menuTrigger"));
                const popup = findChild(control("currentMenu"), "dropdownMenuExpressivePopup");
                tryCompare(popup, "opened", true);
                const group = findChild(popup.contentItem, "currentMenuGroup0");
                compare(group.containerColor, Theme.colors.surfaceContainerLow);
                const windowImage = grabImage(gallery.Window.window.contentItem);
                for (let i = 0; i < 5; ++i) {
                    const row = findChild(group, "currentMenuRow" + i);
                    const label = findChild(row, "menuItemText");
                    verify(hasContent(windowImage, label), label.item.text);
                    verify(hasContent(windowImage, findChild(row, "menuItemLeading")), label.item.text + " icon");
                }
                keyClick(Qt.Key_Escape);
                tryCompare(popup, "visible", false);
            }
        }

        function cleanup() {
            Theme.reset();
            if (!gallery.inspectorOpen) {
                gallery.inspectorOpen = true;
                wait(200);
            }
            gallery.currentId = "Button";
        }
    }
}
