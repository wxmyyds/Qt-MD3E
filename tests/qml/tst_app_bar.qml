import QtQuick
import QtTest
import MD3E.Components as M
import MD3E.Icons
import MD3E.Theme

Rectangle {
    id: scene
    width: 620; height: 540
    color: Theme.colors.surfaceContainerLow
    property bool rtl: false
    property bool extra: false
    property string heading: "My files"
    property int presses: 0
    LayoutMirroring.enabled: rtl
    LayoutMirroring.childrenInherit: true
    Component { id: titleText; Text { objectName: "heading"; text: scene.heading } }
    Component { id: detail; Text { objectName: "sub"; text: "12 items" } }
    Component {
        id: back
        M.IconButton {
            objectName: "back"; Accessible.name: "Back"
            onClick: () => scene.presses++
            MaterialSymbol { text: "arrow_back" }
        }
    }
    Component {
        id: buttons
        Row {
            M.IconButton { objectName: "sort"; Accessible.name: "Sort"; onClick: () => {}; MaterialSymbol { text: "sort" } }
            M.IconButton { Accessible.name: "Filter"; onClick: () => {}; MaterialSymbol { text: "filter_list" } }
        }
    }
    Flickable { id: list; width: 500; height: 400; contentHeight: 1500 }
    M.TopAppBar {
        id: small; width: parent.width
        title: titleText; subtitle: scene.extra ? detail : null
        navigationIcon: back; actions: buttons
        scrollBehavior: M.TopAppBarPinnedScrollBehavior { flickable: list }
    }
    M.MediumFlexibleTopAppBar {
        id: medium; y: 80; width: parent.width
        title: titleText; subtitle: scene.extra ? detail : null
        navigationIcon: back; actions: buttons
        scrollBehavior: M.TopAppBarExitUntilCollapsedScrollBehavior { flickable: list }
    }
    M.LargeFlexibleTopAppBar {
        id: large; y: 230; width: parent.width
        title: titleText; subtitle: scene.extra ? detail : null
        navigationIcon: back; actions: buttons
        scrollBehavior: M.TopAppBarEnterAlwaysScrollBehavior { flickable: list }
    }
    Component { id: widthSpec; QtObject { property real maxWidth: 300 } }
    M.SearchBarState { id: searchState }
    QtObject { id: query; property string text: "" }
    Component {
        id: field
        M.SearchBarInputField {
            textFieldState: query; searchBarState: searchState
            placeholder: Text { text: "Search files" }
        }
    }
    M.SearchTopAppBar {
        id: search; y: 400; width: 440
        state: searchState; inputField: field
        navigationIcon: back; actions: buttons
        scrollBehavior: M.SearchBarEnterAlwaysScrollBehavior { flickable: list }
    }
    M.ExpandedFullScreenContainedSearchBar { state: searchState; inputField: field; content: Item {} }
    TestCase {
        name: "AppBar"
        when: windowShown
        function cleanup() {
            searchState.snapTo(0); query.text = ""; scene.rtl = false; scene.extra = false;
            scene.heading = "My files"; scene.presses = 0; list.contentY = 0; search.width = 440;
            small.titleHorizontalAlignment = Qt.AlignLeft; small.enabled = true;
            small.width = Qt.binding(() => scene.width);
            search.searchBarWidth = M.SearchBarWidth.Bounded;
            search.windowInsets = Qt.rect(0,0,0,0); search.contentPadding = Qt.rect(0,0,0,0);
            small.windowInsets = Qt.rect(0,0,0,0); small.contentPadding = Qt.rect(0,0,0,0);
            Theme.reset(); scene.forceActiveFocus(); mouseMove(scene, 605, 515); wait(20);
        }
        function test_geometry() {
            wait(30);
            compare(small.height, 64); compare(medium.height, 112); compare(large.height, 120);
            compare(findChild(small,"heading").font.pixelSize, 22);
            const title = findChild(findChild(medium, "appBarExpanded"), "heading");
            compare(title.font.pixelSize, 28); compare(title.Accessible.role, Accessible.Heading);
            compare(title.mapToItem(medium, 0, 0).x, 16);
            compare(title.Accessible.name, scene.heading);
            compare(findChild(findChild(large, "appBarExpanded"), "heading").font.pixelSize, 36);
            scene.extra = true; wait(30);
            compare(small.height, 64); compare(medium.height, 136); compare(large.height, 152);
            compare(findChild(small, "sub").font.pixelSize, 12);
            small.windowInsets = Qt.rect(5,12,6,0); small.contentPadding = Qt.rect(3,4,3,4);
            compare(small.height, 84); compare(findChild(small, "back").mapToItem(small,0,0).x, 12);
            scene.heading = "A long title ".repeat(15);
            tryVerify(() => title.lineCount > 1 && medium.height >= 64 + title.implicitHeight);
            verify(findChild(small, "heading").truncated);
        }
        function test_mirroring() {
            const nav = findChild(small,"back"), label = findChild(small,"heading");
            compare(nav.mapToItem(small,0,0).x, 4); compare(label.mapToItem(small,0,0).x, 56);
            compare(nav._resolvedContentColor, Theme.colors.onSurface);
            compare(findChild(small,"sort")._resolvedContentColor, Theme.colors.onSurfaceVariant);
            scene.rtl = true;
            compare(nav.mapToItem(small,0,0).x, small.width - 52);
            compare(label.effectiveHorizontalAlignment, Text.AlignRight);
            small.titleHorizontalAlignment = Qt.AlignHCenter;
            compare(label.mapToItem(small,label.width/2,0).x, small.width/2);
        }
        function test_narrowCentered() {
            small.titleHorizontalAlignment = Qt.AlignHCenter;
            small.width = 211;
            scene.heading = "A title that must be elided";
            const label = findChild(small, "heading");
            compare(label.width, 51);
            compare(label.mapToItem(small,0,0).x, 56);
            scene.rtl = true;
            compare(label.mapToItem(small,0,0).x, 104);
            scene.heading = "Hi";
            verify(!label.truncated);
            compare(label.Accessible.name, scene.heading);
        }
        function test_remeasure() {
            list.contentY = 290; list.contentY = 200;
            compare(large.height, 120);
            scene.extra = true;
            compare(large.height, 152);
            compare(medium.height, 64);
            list.contentY = 244;
            compare(large.height, 108);
            scene.extra = false;
            compare(large.height, 92);
            compare(large.scrollBehavior.state.collapsedFraction, 0.5);
        }
        function test_hidePaddedBar() {
            search.windowInsets = Qt.rect(2,16,2,0);
            search.contentPadding = Qt.rect(0,4,0,4);
            compare(search.height, 88);
            list.contentY = 100;
            compare(search.height, 0);
            list.contentY = 80;
            compare(search.height, 20);
            verify(findChild(search,"appBarSearch").visible);
        }
        function test_scroll_data() { return [{tag:"light"},{tag:"dark"}]; }
        function test_scroll(data) {
            Theme.setThemeMode(data.tag);
            const bg = findChild(small,"appBarSurface");
            tryCompare(bg,"color",Theme.colors.surface);
            list.contentY = 24;
            compare(medium.height, 88); compare(large.height, 96); compare(search.height, 40);
            const compactOp = findChild(medium,"appBarCompact").opacity;
            verify(compactOp > 0.01 && compactOp < 0.10);
            compare(findChild(medium,"appBarExpanded").opacity, 0.5);
            compare(findChild(search,"appBarSearch").colors.containerColor,Theme.colors.surfaceContainerHighest);
            tryCompare(bg,"color",Theme.colors.surfaceContainer);
            list.contentY = 300; compare(medium.height,64); compare(small.height,64);
            compare(large.height,64); compare(search.height,0);
            list.contentY = 260; compare(medium.height,64); compare(large.height,104); compare(search.height,40);
            list.contentY = 0; tryCompare(medium,"height",112); compare(large.height,120);
            tryCompare(bg,"color",Theme.colors.surface);
        }
        function test_drag() {
            mouseDrag(medium, 210, 100, 0, -64, Qt.LeftButton);
            tryCompare(medium, "height", 64); compare(list.contentY, 0);
            mouseDrag(medium, 210, 18, 0, 62, Qt.LeftButton);
            tryCompare(medium, "height", 112);
            mouseDrag(small, 210, 45, 0, -38, Qt.LeftButton);
            compare(small.height, 64); compare(small.scrollBehavior.state.heightOffset, 0);
        }
        function test_keyboard() {
            scene.forceActiveFocus(); keyClick(Qt.Key_Tab);
            const nav = findChild(small,"back"); tryVerify(() => nav.activeFocus);
            keyClick(Qt.Key_Return); compare(scene.presses,1);
            keyClick(Qt.Key_Tab); verify(findChild(small,"sort").activeFocus);
            small.enabled = false; mouseClick(nav); compare(scene.presses,1);
        }
        function test_destroyedSearchWidth() {
            const entry = findChild(search, "appBarSearch");
            search.width = 1000;
            const old = createTemporaryObject(widthSpec, scene);
            const current = createTemporaryObject(widthSpec, scene);
            search.searchBarWidth = old;
            search.searchBarWidth = current;
            old.destroy();
            wait(0);
            compare(search.searchBarWidth, current);
            compare(entry.width, 300);
            current.destroy();
            tryCompare(search, "searchBarWidth", null);
            compare(entry.width, 720);
            search.width = 440;
            compare(entry.width, 272);
        }
        function test_search() {
            const entry = findChild(search,"appBarSearch");
            compare(search.searchBarWidth, M.SearchBarWidth.Bounded);
            compare(search.height,64); compare(entry.height,56); compare(entry.width,272);
            compare(entry.colors.containerColor, Theme.colors.surfaceContainer);
            search.width = 1000; compare(entry.width,720);
            compare(search.searchBarHorizontalAlignment, Qt.AlignHCenter);
            compare(entry.x, (entry.parent.width - entry.width) / 2);
            search.searchBarHorizontalAlignment = Qt.AlignLeft;
            compare(entry.x, 8);
            scene.rtl = true;
            compare(entry.x, entry.parent.width - 8 - entry.width);
            search.searchBarHorizontalAlignment = Qt.AlignRight;
            compare(entry.x, 8);
            scene.rtl = false;
            search.searchBarHorizontalAlignment = Qt.AlignHCenter;
            search.searchBarWidth = M.SearchBarWidth.adaptive();
            search.width = 440; compare(entry.width,272);
            search.width = 620; compare(entry.width,312);
            search.width = 1000; compare(entry.width,416);
            search.width = 2000; compare(entry.width,916);
            search.searchBarWidth = M.SearchBarWidth.adaptive(510);
            compare(entry.width, 510);
            let invalid = false;
            try { M.SearchBarWidth.adaptive(0); } catch (e) { invalid = e instanceof RangeError; }
            verify(invalid);
            search.searchBarWidth = M.SearchBarWidth.Bounded;
            search.width = 440; mouseClick(entry); tryCompare(searchState,"progress",1);
            keyClick(Qt.Key_A); compare(query.text,"a");
            keyClick(Qt.Key_Escape); tryCompare(searchState,"progress",0);
            verify(scene.Window.window.activeFocusItem.textFieldState === query);
        }
    }
}
