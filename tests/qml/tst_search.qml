import QtQuick
import QtTest
import MD3E.Components as M
import MD3E.Theme

Rectangle {
    id: scene
    width: 680; height: 520
    color: Theme.colors.surface
    property bool full: false
    property bool rtl: false
    property bool locked: false
    property string submitted
    LayoutMirroring.enabled: rtl
    LayoutMirroring.childrenInherit: true
    M.SearchBarState { id: stateObject }
    QtObject { id: query; property string text: "" }
    QtObject { id: interactions; property bool hovered; property bool focused; property bool pressed }
    Component { id: stateFactory; M.SearchBarState {} }
    Component { id: entryFactory; M.SearchBar { inputField: Item {} } }
    Component {
        id: field
        M.SearchBarInputField {
            objectName: "editor"
            textFieldState: query
            searchBarState: stateObject
            interactionSource: interactions
            readOnly: scene.locked
            placeholder: Text { text: "Search files" }
            leadingIcon: Text { objectName: "leading"; text: "L"; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
            trailingIcon: Text { objectName: "trailing"; text: "R"; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
            onSearch: text => scene.submitted = text
        }
    }
    M.SearchBar {
        id: bar
        x: 24; y: 48; width: 410
        state: stateObject
        inputField: field
    }
    Component {
        id: matches
        Item {
            implicitHeight: 600
            M.Button { objectName: "first"; x: 16; y: 12; onClick: () => {}; Text { text: "First result" } }
        }
    }
    Loader {
        id: layout
        sourceComponent: scene.full ? fullScreen : docked
    }
    Component {
        id: fullScreen
        M.ExpandedFullScreenContainedSearchBar { state: stateObject; inputField: field; content: matches }
    }
    Component {
        id: docked
        M.ExpandedDockedSearchBarWithGap { state: stateObject; inputField: field; content: matches }
    }
    TestCase {
        name: "Search"
        when: windowShown
        function get(name) {
            const item = findChild(scene.Window.window.contentItem, name);
            verify(!!item, name);
            return item;
        }
        function finish(value) {
            tryCompare(stateObject, "isAnimating", false);
            compare(stateObject.currentValue, value);
            compare(stateObject.targetValue, value);
        }
        function cleanup() {
            stateObject.snapTo(0);
            scene.full = false; scene.rtl = false; scene.locked = false;
            bar.enabled = true; bar.width = 410; query.text = "";
            scene.submitted = ""; Theme.reset();
            mouseMove(scene, 1, 1); wait(0);
        }
        function test_motion() {
            let middle = false;
            const observe = () => { if (stateObject.progress > 0 && stateObject.progress < 1) middle = true; };
            stateObject.progressChanged.connect(observe);
            stateObject.animateToExpanded();
            verify(stateObject.isAnimating);
            compare(stateObject.targetValue, M.SearchBarState.Expanded);
            tryVerify(() => middle);
            stateObject.progressChanged.disconnect(observe);
            stateObject.animateToCollapsed(); stateObject.animateToExpanded();
            finish(M.SearchBarState.Expanded);
            stateObject.snapTo(0.5); compare(stateObject.progress, 0.5);
            verify(!stateObject.isAnimating);
            stateObject.animateToCollapsed(); finish(M.SearchBarState.Collapsed);
            verify(findChild(bar, "editor").visible);
        }
        function test_parentlessState() {
            const entry = createTemporaryObject(entryFactory, scene, {state: null});
            function replace() { entry.state = stateFactory.createObject(null); }
            replace();
            gc(); wait(0);
            verify(!!entry.state);
            compare(entry.state._bar, entry);
        }
        function test_snapDuringTargetChange() {
            const cancel = () => {
                if (stateObject.targetValue === M.SearchBarState.Expanded)
                    stateObject.snapTo(0);
            };
            stateObject.targetValueChanged.connect(cancel);
            stateObject.animateToExpanded();
            stateObject.targetValueChanged.disconnect(cancel);
            verify(!stateObject.isAnimating);
            compare(stateObject.progress, 0);
            compare(stateObject.targetValue, M.SearchBarState.Collapsed);
            verify(findChild(bar, "editor").visible);
        }
        function test_resultFocusDuringOpen() {
            stateObject.snapTo(1);
            const result = get("first");
            result.forceActiveFocus(Qt.TabFocusReason);
            verify(result.activeFocus);
            wait(10);
            verify(result.activeFocus);
        }
        function test_docked() {
            compare(bar.height, 56); compare(bar.shape, 28);
            const editor = findChild(bar, "editor");
            compare(editor.Accessible.name, "Search files");
            compare(editor.Accessible.role, Accessible.EditableText);
            compare(editor.font.pixelSize, 16);
            compare(editor.leftPadding, 56); compare(editor.rightPadding, 56);
            mouseClick(bar); finish(M.SearchBarState.Expanded);
            const header = get("searchHeader"), panel = get("searchResultsPanel");
            compare(header.x, 12); compare(header.width, 434);
            compare(header.y, bar.y); compare(header.radius, 28);
            compare(panel.y, header.y + 58); compare(panel.radius, 12);
            compare(panel.width, header.width);
            fuzzyCompare(panel.height, scene.Window.height * 1 / 2, 0.1);
            mouseClick(scene, 4, 4); finish(M.SearchBarState.Collapsed);
            tryVerify(() => editor.activeFocus);
            verify(!findChild(editor, "searchFocus").visible);
        }
        function test_keyboard() {
            const editor = findChild(bar, "editor");
            scene.forceActiveFocus();
            keyClick(Qt.Key_Tab);
            tryVerify(() => editor.activeFocus);
            verify(findChild(editor, "searchFocus").visible);
            compare(findChild(editor, "searchCursor").opacity, 0);
            keyClick(Qt.Key_Space); finish(M.SearchBarState.Expanded);
            const input = findChild(get("searchHeader"), "editor");
            tryVerify(() => input.activeFocus && interactions.focused);
            const cursor = findChild(input, "searchCursor");
            compare(cursor.color, Theme.colors.primary);
            compare(cursor.opacity, 1);
            scene.locked = true; compare(cursor.opacity, 0);
            scene.locked = false; compare(cursor.opacity, 1);
            keyClick(Qt.Key_A); keyClick(Qt.Key_B); compare(query.text, "ab");
            keyClick(Qt.Key_Return); compare(scene.submitted, "ab");
            tryVerify(() => get("first").activeFocus);
            keyClick(Qt.Key_Escape); finish(M.SearchBarState.Collapsed);
            compare(editor.text, "ab");
            keyClick(Qt.Key_Return); finish(M.SearchBarState.Expanded);
            keyClick(Qt.Key_Down); tryVerify(() => get("first").activeFocus);
        }
        function test_hiddenEntryReleasesFocus() {
            const input = findChild(bar, "editor");
            input.forceActiveFocus();
            verify(input.activeFocus);
            bar.visible = false;
            keyClick(Qt.Key_A);
            bar.visible = true;
            compare(query.text, "");
            verify(!input.activeFocus);
            compare(stateObject.targetValue, M.SearchBarState.Collapsed);
        }
        function test_adaptive() {
            bar.width = 242; scene.rtl = true;
            const editor = findChild(bar, "editor");
            const l = findChild(editor,"leading"), r = findChild(editor,"trailing");
            verify(l.mapToItem(editor,0,0).x > r.mapToItem(editor,0,0).x);
            query.text = "abcdefghij".repeat(12);
            stateObject.snapTo(1); scene.full = true;
            tryVerify(() => scene.Window.window.activeFocusItem?.visible && scene.Window.window.activeFocusItem.objectName === "editor");
            const header = get("searchHeader"), panel = get("searchResultsPanel");
            compare(header.width, scene.Window.width - 24);
            compare(panel.width, scene.Window.width); compare(panel.radius, 0);
            compare(panel.color, Theme.colors.surfaceContainerLow);
            compare(panel.height + panel.y, scene.Window.height);
            compare(findChild(header,"editor").text, query.text);
            scene.full = false;
            tryVerify(() => findChild(scene.Window.window.contentItem, "searchResultsPanel")?.radius === 12);
            compare(stateObject.progress, 1);
        }
        function test_feedback_data() { return [{tag: "light"}, {tag: "dark"}]; }
        function test_feedback(data) {
            Theme.setThemeMode(data.tag);
            const editor = findChild(bar,"editor");
            compare(bar.colors.containerColor, Theme.colors.surfaceContainerHigh);
            compare(editor.color, Theme.colors.onSurface);
            mouseMove(bar, 120, 25); tryVerify(() => interactions.hovered);
            mousePress(bar, 120, 25); verify(interactions.pressed);
            mouseRelease(bar, 120, 25); verify(!interactions.pressed);
            bar.enabled = false; finish(M.SearchBarState.Collapsed);
            verify(!editor.enabled); fuzzyCompare(editor.color.a, 0.38, 0.005);
            mouseClick(bar); compare(stateObject.progress, 0);
            bar.enabled = true; scene.locked = true;
            editor.Accessible.pressAction(); finish(M.SearchBarState.Expanded);
            keyClick(Qt.Key_T); compare(query.text, "");
            bar.visible = false; finish(M.SearchBarState.Collapsed);
            bar.visible = true;
        }
    }
}
