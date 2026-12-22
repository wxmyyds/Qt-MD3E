import QtQuick
import QtTest
import MD3E.Theme
import MD3E.Components as M

Rectangle {
    id: scene
    width: 800; height: 600; color: Theme.colors.surface
    M.Button { id: trigger; text: "Open"; onClicked: suite.dialog.open() }
    Component {
        id: factory
        M.Dialog {
            id: example
            title: "Save changes?"
            supportingText: "The current version will be replaced."
            property int commits: 0
            property int cancels: 0
            property int closes: 0
            property int rows: 0
            onAccepted: ++commits
            onRejected: ++cancels
            onClosed: ++closes
            Column {
                Repeater {
                    model: example.rows
                    M.CheckBox {
                        required property int index
                        objectName: "choice" + index
                        text: "Item " + index
                        width: parent.width
                    }
                }
            }
        }
    }
    TestCase {
        id: suite
        name: "Dialog"
        when: windowShown
        property var dialog
        readonly property var win: scene.Window.window
        function get(name) {
            const item = findChild(win.contentItem, "dialog" + name);
            verify(!!item, name);
            return item;
        }
        function init() {
            dialog = createTemporaryObject(factory, scene);
            verify(dialog.valid);
        }
        function cleanup() {
            dialog.enabled = false;
            tryVerify(() => !findChild(win.contentItem, "dialogPanel")?.visible);
            win.width = 800; win.height = 600;
            Theme.reset();
        }
        function show() {
            dialog.open(); tryCompare(dialog, "opened", true);
        }
        function test_valid() {
            dialog.variant = "other"; verify(!dialog.valid);
            dialog.variant = "fullScreen"; dialog.alert = true; verify(!dialog.valid);
            dialog.alert = false; dialog.title = ""; dialog.supportingText = ""; verify(!dialog.valid);
            dialog.Accessible.name = "Settings"; verify(dialog.valid);
            dialog.confirmText = ""; verify(!dialog.valid);
            dialog.open(); verify(!dialog.opened);
        }
        function test_requiredAction() {
            dialog.alert = true; dialog.cancelText = ""; dialog.confirmEnabled = false;
            verify(!dialog.valid); dialog.open(); verify(!dialog.opened);
            dialog.confirmEnabled = true; verify(dialog.valid);
            dialog.alert = false; dialog.variant = "fullScreen"; dialog.cancelText = "Cancel";
            dialog.keepEditingText = ""; verify(!dialog.valid);
        }
        function test_longAction() {
            win.width = 320;
            dialog.confirmText = "Remove all notifications from the current activity list";
            dialog.cancelText = "Return to the activity list without changing anything";
            show();
            const actions = get("Actions"), ok = get("Confirm"), cancel = get("Cancel");
            verify(actions.stacked);
            for (const button of [ok, cancel]) {
                verify(button.width <= actions.width);
                verify(button.contentItem.contentHeight <= button.height);
                compare(button.Accessible.name, button.text);
            }
            verify(ok.y + ok.height <= cancel.y);
            mouseClick(cancel); tryCompare(dialog, "closes", 1);
        }
        function test_confirm() {
            dialog.confirmEnabled = false;
            show(); const button = get("Confirm");
            verify(!button.enabled && get("Cancel").enabled);
            dialog.accept(); verify(dialog.opened);
            dialog.confirmEnabled = true;
            let allow = false;
            dialog.validate = () => allow;
            mouseClick(button); verify(dialog.opened); compare(dialog.commits, 0);
            allow = true; mouseClick(button); dialog.accept(); dialog.reject();
            tryCompare(dialog, "closes", 1); compare(dialog.commits, 1); compare(dialog.cancels, 0);
        }
        function test_fullScreenValidation() {
            dialog.variant = "fullScreen";
            dialog.confirmEnabled = false;
            let valid = false;
            dialog.validate = () => valid;
            show();
            verify(get("Confirm").enabled);
            mouseClick(get("Confirm"));
            verify(dialog.opened && !dialog.commits);
            valid = true;
            dialog.accept();
            tryCompare(dialog, "commits", 1);
        }
        function test_alert() {
            dialog.alert = true; dialog.dismissOnClickOutside = true; dialog.cancelText = "";
            show(); verify(!get("Cancel").visible);
            mouseClick(scene, 8, 8); keyClick(Qt.Key_Escape); verify(dialog.opened);
            verify(get("Confirm").activeFocus); keyClick(Qt.Key_Return);
            tryCompare(dialog, "closes", 1); compare(dialog.commits, 1);
        }
        function test_scrim() {
            mouseClick(trigger); tryCompare(dialog, "opened", true);
            verify(get("Cancel").activeFocus && !get("Cancel").visualFocus);
            mouseClick(scene, 6, 6); verify(dialog.opened);
            dialog.dismissOnClickOutside = true;
            mouseClick(get("Title")); verify(dialog.opened);
            mouseClick(scene, 6, 6); tryCompare(dialog, "closes", 1); compare(dialog.cancels, 1);
        }
        function test_keys() {
            dialog.rows = 1;
            trigger.forceActiveFocus(Qt.TabFocusReason); keyClick(Qt.Key_Return);
            tryCompare(dialog, "opened", true);
            const check = findChild(dialog.content, "choice0");
            verify(check.visualFocus); keyClick(Qt.Key_Space); verify(check.checked);
            keyClick(Qt.Key_Tab); verify(get("Cancel").activeFocus);
            keyClick(Qt.Key_Tab); verify(get("Confirm").activeFocus);
            keyClick(Qt.Key_Tab); verify(check.activeFocus);
            keyClick(Qt.Key_Backtab, Qt.ShiftModifier); verify(get("Confirm").activeFocus);
            keyClick(Qt.Key_Escape); tryCompare(dialog, "closes", 1);
            verify(trigger.activeFocus); compare(dialog.cancels, 1);
        }
        function test_scroll() {
            dialog.rows = 25; show();
            const scroll = get("Scroll"), title = get("Title"), actions = get("Actions");
            const top = title.y, bottom = actions.y;
            verify(scroll.interactive);
            mouseWheel(scroll, 40, 50, 0, -120); tryVerify(() => scroll.contentY > 0);
            compare(title.y, top); compare(actions.y, bottom);
            const last = findChild(dialog.content, "choice24");
            last.forceActiveFocus(Qt.TabFocusReason);
            tryVerify(() => last.activeFocus && !scroll.moving);
            verify(last.mapToItem(scroll, 0, 0).y >= 0);
            // Fractional wheel offsets can introduce round-off in the mapped bottom edge.
            fuzzyCompare(last.mapToItem(scroll, 0, last.height).y, scroll.height, 0.000001);
            keyClick(Qt.Key_Tab); verify(get("Cancel").activeFocus);
        }
        function test_reading() {
            dialog.supportingText = "Long description.\n".repeat(90); show();
            const scroll = get("Scroll");
            keyClick(Qt.Key_PageDown); compare(scroll.contentY, scroll.height);
            keyClick(Qt.Key_PageUp); compare(scroll.contentY, 0);
        }
        function test_fullScreenScroll_data() { return test_style_data(); }
        function test_fullScreenScroll(data) {
            Theme.setThemeMode(data.tag);
            win.width = 400; dialog.variant = "fullScreen"; dialog.rows = 25;
            dialog.LayoutMirroring.enabled = data.rtl;
            show();
            const scroll = get("Scroll"), title = get("Title"), description = get("Description");
            const top = title.y;
            compare(scroll.y, Appearance.dialog.headerHeight);
            compare(scroll.y + scroll.height, win.height);
            compare(description.mapToItem(scroll, 0, 0).y, Appearance.dialog.padding);
            const header = get("Header");
            compare(header.height, scroll.y);
            compare(header.color, Theme.colors.surface);
            scroll.contentY = Appearance.dialog.padding;
            tryCompare(header, "color", Theme.colors.surfaceContainer);
            compare(title.color, Theme.colors.onSurface); compare(title.y, top);
            compare(description.mapToItem(scroll, 0, 0).y, 0);
            scroll.contentY = 0;
            tryCompare(header, "color", Theme.colors.surface);
        }
        function test_explicitFullScreen() {
            dialog.variant = "fullScreen"; dialog.rows = 1; show();
            const panel = get("Panel"), check = findChild(dialog.content, "choice0");
            verify(dialog.fullScreen && get("Close").activeFocus);
            mouseClick(check); verify(check.checked);
            for (const width of [400, 599, 600, 1280, 800]) {
                win.width = width;
                tryCompare(panel, "width", width);
                compare(panel.height, win.height); compare(panel.radius, 0);
                compare(panel.color, Theme.colors.surface);
                verify(dialog.fullScreen && !get("Scrim").visible && !get("Cancel").visible);
                verify(get("Close").visible && check.checked);
            }
            mouseClick(get("Close")); tryCompare(dialog, "closes", 1);
        }
        function test_dirty() {
            dialog.variant = "fullScreen"; dialog.dirty = true; show();
            keyClick(Qt.Key_Escape); tryVerify(() => win.activeFocusItem?.text === dialog.keepEditingText);
            dialog.accept(); compare(dialog.commits, 0);
            keyClick(Qt.Key_Escape); tryVerify(() => get("Close").activeFocus);
            verify(dialog.opened); compare(dialog.cancels, 0);
            dialog.reject(); tryVerify(() => win.activeFocusItem?.text === dialog.keepEditingText);
            keyClick(Qt.Key_Tab); compare(win.activeFocusItem.text, dialog.discardText);
            keyClick(Qt.Key_Return); tryCompare(dialog, "closes", 1); compare(dialog.cancels, 1);
        }
        function test_style_data() { return [{tag: "light", rtl: false}, {tag: "dark", rtl: true}]; }
        function test_style(data) {
            Theme.setThemeMode(data.tag); dialog.LayoutMirroring.enabled = data.rtl;
            dialog.iconName = "delete"; dialog.preferredWidth = 200;
            show(); const p = get("Panel"), ok = get("Confirm"), cancel = get("Cancel");
            compare(p.width, 280); compare(p.radius, 28); compare(p.color, Theme.colors.surfaceContainerHigh);
            compare(p.Accessible.role, Accessible.Dialog); compare(p.Accessible.name, dialog.title);
            compare(get("Title").horizontalAlignment, Text.AlignHCenter);
            compare(ok.x < cancel.x, data.rtl); verify(ok.height >= 48);
            dialog.confirmText = "Permanently remove"; dialog.cancelText = "Keep editing";
            verify(ok.y < cancel.y); dialog.preferredWidth = 720; compare(p.width, 560);
            dialog.enabled = false; tryCompare(dialog, "closes", 1);
        }
        function test_motion() {
            dialog.open(); const panel = get("Panel");
            tryVerify(() => panel.scale > 0.9 && panel.scale < 1);
            tryCompare(dialog, "opened", true); compare(panel.scale, 1);
            dialog.reject(); tryVerify(() => panel.parent.opacity < 1 || !panel.visible);
            tryCompare(dialog, "closes", 1);
        }
    }
}
