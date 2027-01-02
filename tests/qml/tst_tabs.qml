pragma ComponentBehavior: Bound
import QtQuick
import QtTest
import "../support"
import MD3E.Components as M
import MD3E.Theme
import MD3E.Icons

Rectangle {
    id: scene
    width: 660
    height: 360
    color: Theme.colors.surface
    Component {
        id: fixed
        M.PrimaryTabRow {
            id: bar
            x: 20; y: 30; width: 420
            selectedTabIndex: 0
            property bool accept: true
            property int clicks: 0
            property bool rtl: false
            LayoutMirroring.enabled: rtl
            function choose(index) {
                ++clicks;
                if (accept) selectedTabIndex = index;
            }
            Repeater {
                model: ["All", "Recent trips", "Flights"]
                delegate: M.Tab {
                    id: entry
                    required property int index
                    required property string modelData
                    objectName: "entry" + index
                    selected: bar.selectedTabIndex === index
                    onClick: () => bar.choose(index)
                    text: Text { text: entry.modelData }
                    icon: MaterialSymbol { text: "flight" }
                    interactionSource: QtObject {
                        property bool hovered
                        property bool pressed
                        property bool focused
                    }
                }
            }
        }
    }
    Component {
        id: secondary
        M.SecondaryTabRow {
            id: days
            width: 331; x: 20; y: 110
            selectedTabIndex: 1
            M.Tab {
                objectName: "entry0"
                selected: days.selectedTabIndex === 0
                onClick: () => days.selectedTabIndex = 0
                text: Text { text: "Today" }
            }
            M.LeadingIconTab {
                objectName: "entry1"
                selected: days.selectedTabIndex === 1
                onClick: () => days.selectedTabIndex = 1
                text: Text { text: "Tomorrow" }
                icon: MaterialSymbol { text: "today" }
            }
        }
    }
    Component {
        id: scrolling
        M.PrimaryScrollableTabRow {
            id: list
            x: 20; y: 200; width: 260
            property int count: 8
            property bool rtl: false
            LayoutMirroring.enabled: rtl
            selectedTabIndex: 0
            Repeater {
                model: list.count
                delegate: M.Tab {
                    id: number
                    required property int index
                    objectName: "entry" + index
                    selected: list.selectedTabIndex === index
                    onClick: () => list.selectedTabIndex = index
                    text: Text { text: "Item " + number.index }
                }
            }
        }
    }
    Component { id: state; QtObject { property real value: 80 } }
    Component { id: marker; Rectangle { implicitHeight: 5; color: "red"; readonly property var positions: parent.tabPositions } }
    Component { id: custom; Rectangle { objectName: "customRoot"; implicitWidth: 75; implicitHeight: 25; color: "red" } }
    WindowCapture { id: capture }

    TestCase {
        name: "Tabs"
        when: windowShown
        function make(factory, props = {}) {
            const item = createTemporaryObject(factory, scene, props);
            verify(!!item);
            return item;
        }
        function get(parent, name) {
            const item = findChild(parent, name);
            verify(!!item, name);
            return item;
        }
        function entry(bar, i) { return get(bar, "entry" + i); }
        function init() { mouseMove(scene, 5, 5); }
        function cleanup() { Theme.reset(); }
        function test_geometry_data() { return [{tag: "light"}, {tag: "dark"}]; }
        function test_geometry(data) {
            Theme.setThemeMode(data.tag);
            const bar = make(fixed), days = make(secondary);
            compare(bar.height, 72);
            compare(bar.containerColor, Theme.colors.surface);
            compare(bar.Accessible.role, Accessible.PageTabList);
            const first = entry(bar, 0), second = entry(bar, 1);
            compare(first.width, 140);
            compare(second.x, 140);
            const label = get(first, "tabLabel").item, icon = get(first, "tabIcon").item;
            compare(label.font.pixelSize, 14);
            compare(label.lineHeight, 20);
            compare(icon.width, 24);
            compare(icon.color.toString(), Theme.colors.primary.toString());
            compare(get(second, "tabLabel").item.color.toString(), Theme.colors.primary.toString());
            const mark = get(bar, "tabIndicator"), line = get(bar, "tabDivider");
            compare(mark.width, 24);
            compare(mark.x, 58);
            compare(mark.height, 3);
            compare(mark.item.topLeftRadius, 3);
            compare(mark.item.bottomLeftRadius, 0);
            compare(line.item.color, Theme.colors.outlineVariant);
            compare(line.height, 1);
            compare(days.height, 48);
            const inline = entry(days, 1), symbol = get(inline, "tabIcon"), title = get(inline, "tabLabel");
            fuzzyCompare(title.x - symbol.x - symbol.width, 8, 0.01);
            tryVerify(() => title.item.color.toString() === Theme.colors.onSurface.toString());
            const full = get(days, "tabIndicator");
            compare(full.height, 3);
            compare(full.x, 165.5);
            compare(full.width, 165.5);
            compare(full.item.color, Theme.colors.primary);
            const input = get(first, "tabInput");
            compare(input.Accessible.role, Accessible.PageTab);
            compare(input.Accessible.name, "All");
            verify(input.Accessible.selected);
            waitForRendering(bar);
            const pixels = grabImage(capture);
            compare(capture.pixel(pixels, bar, 70, 70).toString(), Theme.colors.primary.toString());
            compare(capture.pixel(pixels, bar, 120, 71).toString(), Theme.colors.outlineVariant.toString());
        }
        function test_controlled() {
            const bar = make(fixed, {accept: false}), tab = entry(bar, 1);
            mouseMove(tab, 40, 22);
            tryCompare(tab.interactionSource, "hovered", true);
            mousePress(tab, 40, 22);
            verify(tab.interactionSource.pressed && get(tab, "tabRipple").active);
            compare(get(tab, "tabState").activeState, "hovered");
            mouseRelease(tab, 40, 22);
            compare(bar.clicks, 1);
            compare(bar.selectedTabIndex, 0);
            verify(!tab.selected && !get(tab, "tabFocus").visible);
            bar.accept = true;
            tab.enabled = false;
            mouseClick(tab);
            compare(bar.clicks, 1);
            fuzzyCompare(get(tab, "tabLabel").item.color.a, 0.38, 0.005);
            tab.enabled = true;
            mouseClick(tab);
            verify(tab.selected);
            mouseClick(tab);
            compare(bar.clicks, 3);
        }
        function test_keyboard_data() { return [{tag: "ltr", rtl: false}, {tag: "rtl", rtl: true}]; }
        function test_keyboard(data) {
            const bar = make(fixed, {rtl: data.rtl}), a = entry(bar, 0), b = entry(bar, 1), c = entry(bar, 2);
            b.enabled = false;
            a.forceActiveFocus(Qt.TabFocusReason);
            verify(get(a, "tabFocus").visible);
            keyClick(data.rtl ? Qt.Key_Left : Qt.Key_Right);
            verify(c.interactionSource.focused && a.selected);
            keyClick(data.rtl ? Qt.Key_Left : Qt.Key_Right);
            verify(c.activeFocus);
            keyClick(Qt.Key_Space);
            verify(c.selected);
            keyClick(Qt.Key_Home);
            keyClick(Qt.Key_Return);
            verify(a.selected && get(a, "tabFocus").visible);
            mouseClick(a);
            verify(!get(a, "tabFocus").visible);
            b.enabled = true;
            keyClick(Qt.Key_Tab);
            verify(b.activeFocus && a.selected);
            const touch = touchEvent(b);
            touch.press(0, b, 40, 24).commit();
            touch.release(0, b, 40, 24).commit();
            tryVerify(() => b.selected && !get(b, "tabFocus").visible);
        }
        function test_motion() {
            const bar = make(fixed), mark = get(bar, "tabIndicator");
            const target = get(entry(bar, 1), "tabLabel").item.implicitWidth;
            bar.selectedTabIndex = 1;
            tryVerify(() => mark.x > 58 && mark.x < 160 && mark.width > 24 && mark.width < target);
            bar.selectedTabIndex = 2;
            wait(30);
            bar.selectedTabIndex = 1;
            tryVerify(() => Math.abs(mark.width - target) < 0.01 && Math.abs(mark.x + mark.width / 2 - 210) < 0.01);
        }
        function test_customAndWrap() {
            const bar = make(fixed, {indicator: marker, divider: null});
            const mark = get(bar, "tabIndicator");
            compare(mark.height, 5);
            compare(mark.item.positions.length, 3);
            verify(!get(bar, "tabDivider").item);
            const tab = entry(bar, 0);
            tab.content = custom;
            tryCompare(mark, "width", 75);
            compare(get(tab, "customRoot").color.toString(), "#ff0000");
            const longLabel = get(entry(bar, 1), "tabLabel").item;
            longLabel.text = "Recent trips and planned journeys with multiple stops";
            bar.width = 225;
            tryCompare(longLabel, "lineCount", 2);
            verify(longLabel.truncated);
            bar.selectedTabIndex = 1;
            tryCompare(mark, "width", longLabel.width);
            compare(mark.position.contentWidth, longLabel.width);
            bar.selectedTabIndex = -1;
            verify(!mark.visible);
        }
        function test_scroll_data() { return test_keyboard_data(); }
        function test_scroll(data) {
            const bar = make(scrolling, {rtl: data.rtl});
            const first = entry(bar, 0), last = entry(bar, 7);
            const view = get(bar, "tabViewport"), s = bar.scrollState;
            compare(first.width, 90);
            compare(s.maxValue, 564);
            tryVerify(() => !s.isScrollInProgress);
            compare(first.mapToItem(bar, 0, 0).x, data.rtl ? 118 : 52);
            bar.selectedTabIndex = 4;
            tryVerify(() => !s.isScrollInProgress && s.value > 0);
            fuzzyCompare(entry(bar, 4).mapToItem(bar, 45, 0).x, 130, 0.01);
            s.value = 100;
            compare(view.contentX, data.rtl ? s.maxValue - 100 : 100);
            bar.selectedTabIndex = 7;
            tryVerify(() => !s.isScrollInProgress && s.value === s.maxValue);
            verify(last.selected);
            bar.count = 0;
            tryCompare(view, "contentWidth", bar.width);
            verify(!get(bar, "tabIndicator").visible);
            // Let the empty layout settle before the model is repopulated.
            wait(50);
            compare(s.value, 0);
            bar.count = 8;
            tryVerify(() => s.maxValue > 0 && s.value === s.maxValue);
        }
        function test_focusReversal() {
            const bar = make(scrolling), first = entry(bar, 0);
            first.forceActiveFocus(Qt.TabFocusReason);
            keyClick(Qt.Key_End);
            keyClick(Qt.Key_Home);
            wait(560);
            verify(first.activeFocus && first.mapToItem(bar, 0, 0).x >= 0);
            compare(bar.selectedTabIndex, 0);
        }
        function test_restore() {
            const saved = make(state), bar = make(scrolling, {scrollState: saved});
            wait(550);
            compare(get(bar, "tabViewport").contentX, 80);
            saved.value = 5000;
            compare(saved.value, 564);
            saved.value = 600;
            compare(saved.value, 564);
        }
        function test_detachOnRangeChange() {
            const bar = make(scrolling), view = get(bar, "tabViewport");
            bar.scrollState.maximumChanged.connect(() => bar.scrollState = null);
            bar.width = 240;
            tryCompare(view, "contentWidth", 240);
            compare(bar.scrollState, null);
        }

        function test_replaceAndDestroyScrollState() {
            const bar = make(scrolling), view = get(bar, "tabViewport");
            bar.scrollState = null;
            const saved = make(state);
            bar.scrollState = saved;
            compare(view.contentX, 80);
            waitForRendering(bar);
            tryCompare(view, "moving", false);
            compare(view.contentX, 80);
            saved.destroy();
            tryCompare(view, "contentWidth", bar.width);
            compare(view.contentX, 0);
            compare(bar.scrollState, null);
        }

        function test_restoreBeforeModel() {
            const saved = make(state), bar = make(scrolling, {count: 0, scrollState: saved});
            bar.count = 8;
            wait(550);
            compare(saved.value, 80);
            compare(get(bar, "tabViewport").contentX, 80);
        }
        function test_resize() {
            const bar = make(scrolling), last = entry(bar, 7);
            entry(bar, 0).forceActiveFocus(Qt.TabFocusReason);
            keyClick(Qt.Key_End);
            tryVerify(() => last.activeFocus && !bar.scrollState.isScrollInProgress);
            bar.width = 210;
            tryVerify(() => last.mapToItem(bar, last.width, 0).x <= bar.width + 0.01);
            compare(bar.selectedTabIndex, 0);
        }
        function test_rtlRange() {
            const bar = make(scrolling, {rtl: true, selectedTabIndex: 7});
            tryCompare(bar.scrollState, "value", bar.scrollState.maxValue);
            bar.width = 1200;
            tryCompare(bar.scrollState, "maxValue", 0);
            tryCompare(bar.scrollState, "value", 0);
        }
        function test_flick() {
            const bar = make(scrolling), view = get(bar, "tabViewport");
            mousePress(bar, 200, 24);
            mouseMove(bar, 160, 24, 20);
            mouseMove(bar, 120, 24, 20);
            mouseMove(bar, 45, 24, 20);
            mouseRelease(bar, 45, 24);
            verify(view.contentX > 0);
            compare(bar.selectedTabIndex, 0);
        }
    }
}
