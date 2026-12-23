import QtQuick
import QtTest
import MD3E.Components as M
import MD3E.Theme

Rectangle {
    id: scene
    width: 800; height: 360
    color: Theme.colors.surface

    Component {
        id: fixture
        Item {
            width: parent.width; height: parent.height
            property alias messages: queue
            property alias host: host
            property alias opener: opener
            property int clicks: 0
            M.SnackbarHostState { id: queue }
            M.Button { id: opener; text: "Archive"; onClicked: parent.clicks++ }
            M.SnackbarHost { id: host; hostState: queue; width: parent.width; anchors.bottom: parent.bottom }
        }
    }
    Component {
        id: visuals
        M.SnackbarVisuals { message: "Archived"; actionLabel: "Undo"; withDismissAction: true }
    }
    Component {
        id: standalone
        M.Snackbar {
            width: 340
            content: Text { objectName: "body"; text: "Saved" }
            action: M.Button { objectName: "undo"; variant: "text"; text: "Undo" }
            dismissAction: M.IconButton { objectName: "close"; iconName: "close"; text: "Dismiss" }
        }
    }
    TestCase {
        name: "Snackbar"
        when: windowShown
        function cleanup() { Theme.reset(); }
        function get(root, name) {
            const item = findChild(root, name);
            verify(!!item, name);
            return item;
        }
        function test_slots() {
            const bar = createTemporaryObject(standalone, scene);
            compare(bar.height, 48);
            compare(get(bar, "body").color, M.SnackbarDefaults.contentColor);
            compare(get(bar, "undo").contentColor, M.SnackbarDefaults.actionContentColor);
            compare(get(bar, "close").contentColor, M.SnackbarDefaults.dismissActionContentColor);
            bar.actionOnNewLine = true;
            verify(bar.height >= 96);
            bar.action = null;
            compare(bar.height, 48);
        }
        function test_queue() {
            const f = createTemporaryObject(fixture, scene);
            const state = f.messages, data = createTemporaryObject(visuals, scene);
            const results = [];
            state.showSnackbar(data).then(r => results.push(r));
            const first = state.currentSnackbarData;
            data.message = "Changed";
            compare(first.visuals.message, "Archived");
            compare(first.visuals.duration, M.SnackbarDuration.Indefinite);
            state.showSnackbar("Next", null, false, M.SnackbarDuration.Long).then(r => results.push(r));
            compare(state.currentSnackbarData, first);
            const frame = get(f, "snackbarFrame");
            tryVerify(() => frame.opacity > 0 && frame.scale !== 1);
            tryCompare(frame, "scale", 1);
            verify(!get(f, "snackbarTimeout").running);
            mouseClick(f.opener);
            compare(f.clicks, 1);
            mouseClick(get(f, "snackbarAction"));
            first.dismiss();
            tryCompare(results, "length", 1);
            compare(results[0], M.SnackbarResult.ActionPerformed);
            compare(state.currentSnackbarData.visuals.message, "Next");
            verify(!get(f, "snackbarAction").enabled);
            tryVerify(() => findChild(f, "snackbarMessage")?.text === "Next");
            const timer = get(f, "snackbarTimeout");
            compare(timer.interval, 10000);
            verify(timer.running);
            state.currentSnackbarData.dismiss();
            tryCompare(results, "length", 2);
            compare(results[1], M.SnackbarResult.Dismissed);
            tryCompare(f.host, "height", 0);
        }
        function test_focus() {
            const f = createTemporaryObject(fixture, scene);
            f.opener.forceActiveFocus(Qt.TabFocusReason);
            f.messages.showSnackbar("Saved", "Undo", true);
            const action = get(f, "snackbarAction"), close = get(f, "snackbarDismiss");
            tryCompare(get(f, "snackbarFrame"), "scale", 1);
            verify(f.opener.visualFocus);
            keyClick(Qt.Key_Escape);
            verify(!!f.messages.currentSnackbarData);
            keyClick(Qt.Key_Tab);
            verify(action.visualFocus);
            keyClick(Qt.Key_Tab);
            verify(close.visualFocus);
            keyClick(Qt.Key_Backtab);
            verify(action.visualFocus);
            keyClick(Qt.Key_Escape);
            compare(f.messages.currentSnackbarData, null);
            verify(f.opener.visualFocus);
        }
        function test_geometry_data() { return [{tag:"light"}, {tag:"dark"}]; }
        function test_geometry(data) {
            Theme.setThemeMode(data.tag);
            const f = createTemporaryObject(fixture, scene);
            f.messages.showSnackbar("One", "Undo", true);
            const panel = get(f, "snackbarSurface"), message = get(f, "snackbarMessage");
            compare(panel.width, 600);
            compare(panel.height, 48);
            compare(panel.radius, 4);
            compare(panel.shadowElevation, 6);
            compare(panel.color, Theme.colors.inverseSurface);
            compare(message.color, Theme.colors.inverseOnSurface);
            compare(get(f, "snackbarAction").contentColor, Theme.colors.inversePrimary);
            f.width = 320;
            compare(panel.width, 296);
            f.messages.currentSnackbarData.visuals.message = "One\nTwo";
            tryCompare(panel, "height", 68);
            f.width = 168;
            verify(panel.height >= 116);
            f.width = 320;
            compare(panel.height, 68);
        }
        function test_rapid() {
            const f = createTemporaryObject(fixture, scene);
            const state = f.messages;
            f.host.visible = false;
            state.showSnackbar("First");
            compare(state.currentSnackbarData.visuals.duration, M.SnackbarDuration.Short);
            verify(!get(f, "snackbarTimeout").running);
            f.host.visible = true;
            compare(get(f, "snackbarTimeout").interval, 4000);
            state.showSnackbar("Second");
            state.showSnackbar("Third");
            state.currentSnackbarData.dismiss();
            state.currentSnackbarData.dismiss();
            tryVerify(() => findChild(f, "snackbarMessage")?.text === "Third");
            verify(get(f, "snackbarTimeout").running);
            state.currentSnackbarData.dismiss();
            tryCompare(f.host, "height", 0);
        }
    }
}
