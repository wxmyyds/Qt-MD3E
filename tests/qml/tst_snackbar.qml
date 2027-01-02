import QtQuick
import QtTest
import MD3E.Components as M
import MD3E.Icons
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
            M.Button { id: opener; onClick: () => parent.clicks++; Text { text: "Archive" } }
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
            action: M.TextButton { objectName: "undo"; onClick: () => {}; Text { text: "Undo" } }
            dismissAction: M.IconButton { objectName: "close"; Accessible.name: "Dismiss"; onClick: () => {}; MaterialSymbol { text: "close" } }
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
        Component {
            id: dismissOnCreation
            M.Snackbar {
                Component.onCompleted: if (snackbarData.visuals.message === "Skip") snackbarData.dismiss()
            }
        }
        function test_dismissOnCreation() {
            const f = createTemporaryObject(fixture, scene);
            f.host.snackbar = dismissOnCreation;
            f.host.visible = false;
            const results = [];
            f.messages.showSnackbar("Skip", "Undo").then(r => results.push(r));
            f.messages.showSnackbar("Next", "Undo").then(r => results.push(r));
            f.host.visible = true;
            tryVerify(() => findChild(f, "snackbarMessage")?.text === "Next");
            tryCompare(results, "length", 1);
            compare(results[0], M.SnackbarResult.Dismissed);
            tryCompare(get(f, "snackbarFrame"), "scale", 1);
            mouseClick(get(f, "snackbarAction"));
            tryCompare(results, "length", 2);
            compare(results[1], M.SnackbarResult.ActionPerformed);
            compare(f.messages.currentSnackbarData, null);
        }
        Component { id: temporaryLabel; QtObject {} }
        function test_temporaryObjectLabel() {
            const data = createTemporaryObject(visuals, scene);
            const label = createTemporaryObject(temporaryLabel, scene);
            data.actionLabel = label;
            compare(data.actionLabel, label);
            label.destroy();
            tryCompare(data, "duration", M.SnackbarDuration.Short);
            compare(data.actionLabel, null);
            const replacement = createTemporaryObject(temporaryLabel, scene);
            data.actionLabel = replacement;
            data.actionLabel = "Retry";
            replacement.destroy();
            wait(0);
            compare(data.actionLabel, "Retry");
            compare(data.duration, M.SnackbarDuration.Indefinite);
        }
        function test_invalidLabel() {
            const f = createTemporaryObject(fixture, scene);
            const data = createTemporaryObject(visuals, scene);
            for (const label of ["", "  ", "Line\nBreak", "a\u2028b"]) {
                let rejected = false;
                try {
                    data.actionLabel = label;
                    f.messages.showSnackbar(data);
                } catch (error) {
                    rejected = error instanceof RangeError;
                }
                verify(rejected);
                compare(f.messages.currentSnackbarData, null);
            }
            f.messages.showSnackbar("Next");
            tryVerify(() => get(f, "snackbarTimeout").running);
        }
        function test_slots() {
            const bar = createTemporaryObject(standalone, scene);
            compare(bar.height, 48);
            compare(get(bar, "body").color, M.SnackbarDefaults.contentColor);
            compare(get(bar, "undo")._resolvedContentColor, M.SnackbarDefaults.actionContentColor);
            compare(get(bar, "close")._resolvedContentColor, M.SnackbarDefaults.dismissActionContentColor);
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
            tryCompare(get(f, "snackbarFrame"), "scale", 1);
            const action = get(f, "snackbarAction"), close = get(f, "snackbarDismiss");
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
            tryVerify(() => !!findChild(f, "snackbarSurface"));
            const panel = get(f, "snackbarSurface"), message = get(f, "snackbarMessage");
            compare(panel.width, 600);
            compare(panel.height, 48);
            compare(panel.radius, 4);
            compare(panel.shadowElevation, 6);
            compare(panel.color, Theme.colors.inverseSurface);
            compare(message.color, Theme.colors.inverseOnSurface);
            compare(get(f, "snackbarAction")._resolvedContentColor, Theme.colors.inversePrimary);
            f.width = 320;
            compare(panel.width, 296);
            f.messages.currentSnackbarData.visuals.message = "One\nTwo";
            tryCompare(panel, "height", 68);
            f.width = 168;
            verify(panel.height >= 116);
            f.width = 320;
            compare(panel.height, 68);
        }
        Component {
            id: alternateBar
            M.Snackbar { objectName: "alternateBar" }
        }
        function test_replaceActiveDelegate() {
            const f = createTemporaryObject(fixture, scene);
            f.messages.showSnackbar("Keep", "Undo");
            const request = f.messages.currentSnackbarData;
            tryVerify(() => !!findChild(f, "snackbarMessage"));
            f.host.snackbar = alternateBar;
            tryVerify(() => !!findChild(f, "alternateBar"));
            compare(get(f, "alternateBar").snackbarData, request);
            compare(f.messages.currentSnackbarData, request);
            request.dismiss();
            tryCompare(f.host, "height", 0);
        }
        Component {
            id: standaloneHost
            M.SnackbarHost { objectName: "activeHost"; hostState: M.SnackbarHostState {} }
        }
        function test_destroyActiveDelegateComponent() {
            const host = createTemporaryObject(standaloneHost, scene);
            const original = host.snackbar;
            const custom = Qt.createComponent("MD3E.Components", "Snackbar");
            compare(custom.status, Component.Ready);
            host.snackbar = custom;
            host.hostState.showSnackbar("Keep");
            const request = host.hostState.currentSnackbarData;
            const timer = get(host, "snackbarTimeout");
            tryVerify(() => timer.running);
            custom.destroy();
            tryCompare(host, "snackbar", null);
            verify(!timer.running);
            tryCompare(host, "height", 0);
            compare(host.hostState.currentSnackbarData, request);
            host.snackbar = original;
            tryVerify(() => timer.running);
            request.dismiss();
            tryCompare(host, "height", 0);
        }
        function test_destroyActiveHost() {
            const host = createTemporaryObject(standaloneHost, scene);
            host.hostState.showSnackbar("Active");
            tryVerify(() => get(host, "snackbarTimeout").running);
            host.destroy();
            tryVerify(() => !findChild(scene, "activeHost"));
        }
        function test_rapid() {
            const f = createTemporaryObject(fixture, scene);
            const state = f.messages;
            f.host.visible = false;
            state.showSnackbar("First");
            compare(state.currentSnackbarData.visuals.duration, M.SnackbarDuration.Short);
            verify(!get(f, "snackbarTimeout").running);
            f.host.visible = true;
            tryCompare(get(f, "snackbarTimeout"), "interval", 4000);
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
