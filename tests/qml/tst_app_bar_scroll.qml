import QtQuick
import QtTest
import MD3E.Components as M

Item {
    width: 360; height: 480
    Flickable {
        id: view
        anchors.fill: parent
        contentHeight: 1800
        flickDeceleration: 1000
    }
    Flickable { id: other; width: 320; height: 300; contentHeight: 1000; topMargin: 12 }
    Component { id: pinned; M.TopAppBarPinnedScrollBehavior {} }
    Component { id: enter; M.TopAppBarEnterAlwaysScrollBehavior {} }
    Component { id: exitUntil; M.TopAppBarExitUntilCollapsedScrollBehavior {} }
    Component { id: search; M.SearchBarEnterAlwaysScrollBehavior {} }
    Component {
        id: searchBar
        M.SearchTopAppBar {
            state: M.SearchBarState {}
            inputField: Item {}
        }
    }
    Component {
        id: restored
        M.TopAppBarEnterAlwaysScrollBehavior {
            state: M.TopAppBarState {
                initialHeightOffsetLimit: -100
                initialHeightOffset: -40
                initialContentOffset: -25
            }
        }
    }
    Component {
        id: searchState
        M.SearchBarScrollState { initialScrollOffsetLimit: -80; initialScrollOffset: -20 }
    }

    TestCase {
        id: tests
        name: "AppBarScroll"
        when: windowShown
        function behavior(component) {
            return createTemporaryObject(component, tests, { flickable: view, _limit: -100 });
        }
        function init() {
            view.cancelFlick();
            view.contentY = 0;
        }
        function test_state() {
            const bar = createTemporaryObject(restored, tests);
            compare(bar._limit, 0);
            compare(bar.state.heightOffsetLimit, -100);
            compare(bar._offset, -40);
            compare(bar.state.collapsedFraction, 0.4);
            compare(bar.state.overlappedFraction, 0.25);
            bar._limit = -60;
            compare(bar._offset, -40);
            bar.state.heightOffset = -70;
            compare(bar._offset, -60);
            bar.state.heightOffset = 50;
            compare(bar._offset, 0);
            bar.state.heightOffsetLimit = 0;
            compare(bar.state.collapsedFraction, 0);
            compare(bar.state.overlappedFraction, 0);

            const state = createTemporaryObject(searchState, tests);
            const field = createTemporaryObject(search, tests, { scrollState: state });
            compare(field._offset, -20);
            field._limit = -10;
            compare(state.scrollOffset, -10);
            state.scrollOffset = 10;
            compare(field._offset, 0);
        }
        function test_pinned() {
            const bar = behavior(pinned);
            verify(bar.isPinned);
            view.contentY = 35;
            compare(bar._offset, 0);
            verify(bar._scrolled);
            compare(bar.state.overlappedFraction, 0.35);
            view.contentY = -15;
            compare(bar.state.contentOffset, 0);
            verify(!bar._scrolled);
        }
        function test_reverse() {
            const small = behavior(enter);
            const field = behavior(search);
            const large = behavior(exitUntil);
            view.contentY = 160;
            for (const bar of [small, field, large]) compare(bar._offset, -100);
            view.contentY = 120;
            compare(small._offset, -60);
            compare(field.scrollState.scrollOffset, -60);
            compare(field.scrollState.contentOffset, -120);
            verify(field._scrolled);
            compare(large._offset, -100);
            view.contentY = 0;
            for (const bar of [small, field, large]) {
                compare(bar._offset, 0);
                verify(!bar._scrolled);
            }
        }
        function test_attachment() {
            view.contentY = 160;
            const bar = createTemporaryObject(enter, tests, { flickable: view });
            bar._limit = -100;
            compare(bar._offset, -100);
            compare(bar.state.contentOffset, -160);
            other.contentY = 18;
            bar.flickable = other;
            compare(bar._offset, -30);
            view.contentY = 0;
            compare(bar._offset, -30);
            bar.canScroll = false;
            other.contentY = 180;
            compare(bar._offset, -30);
            bar.canScroll = true;
            compare(bar._offset, -100);
            bar.flickable = null;
            other.contentY = 0;
            compare(bar._offset, -100);
        }
        function test_reverseLayout() {
            view.contentY = view.contentHeight - view.height;
            const bar = createTemporaryObject(search, tests, { flickable: view, reverseLayout: true, _limit: -100 });
            compare(bar._offset, 0); verify(!bar._scrolled);
            view.contentY -= 130; compare(bar._offset, -100);
            view.contentY += 40; compare(bar._offset, -60);
            view.contentY += 90; compare(bar._offset, 0);
        }
        function test_rebound() {
            const bar = behavior(enter);
            view.contentY = view.contentHeight - view.height + 35;
            view.contentY -= 35;
            compare(bar._offset, -100);
        }
        function test_replaceState() {
            const field = behavior(search);
            view.contentY = 42;
            const previous = field.scrollState;
            const state = createTemporaryObject(searchState, tests);
            field.scrollState = state;
            compare(state.scrollOffsetLimit, -100);
            compare(state.scrollOffset, -42);
            view.contentY = 60;
            compare(state.scrollOffset, -60);
            compare(previous.scrollOffset, -42);
        }
        function test_parentlessBindings() {
            const bar = createTemporaryObject(searchBar, tests);
            function bind() {
                bar.scrollBehavior = search.createObject(null, {flickable: view});
                bar.scrollBehavior.scrollState = searchState.createObject(null);
            }
            bind();
            gc(); wait(0);
            verify(!!bar.scrollBehavior);
            verify(!!bar.scrollBehavior.scrollState);
            view.contentY = 20;
            compare(bar.scrollBehavior.scrollState.scrollOffset, -20);
        }
        function test_rebindDuringScroll() {
            const field = behavior(search);
            const previous = field.scrollState;
            const replacement = createTemporaryObject(searchState, tests);
            previous.contentOffsetChanged.connect(() => field.scrollState = replacement);
            view.contentY = 28;
            compare(field.scrollState, replacement);
            compare(replacement.scrollOffset, -28);
            compare(replacement.contentOffset, -28);
            replacement.contentOffsetChanged.connect(() => field.scrollState = null);
            view.contentY = 40;
            compare(field.scrollState, null);
            compare(field._offset, 0);
            verify(!field._draggable);
        }
        function test_snapExpanded() {
            const field = behavior(search);
            const bar = behavior(enter);
            bar.snapAnimationSpec = null;
            view.flick(0, -240);
            tryCompare(view, "moving", false);
            verify(view.contentY > 0 && view.contentY < 50);
            tryCompare(field, "_offset", 0);
            compare(bar._offset, -view.contentY);
            verify(field._scrolled);
        }
        function test_nativeFlick() {
            const bar = behavior(enter);
            view.flick(0, -360);
            verify(view.flicking);
            tryCompare(view, "moving", false);
            verify(view.contentY > 50 && view.contentY < 100);
            tryCompare(bar, "_offset", -100);
            compare(bar.state.contentOffset, -view.contentY);
        }
    }
}
