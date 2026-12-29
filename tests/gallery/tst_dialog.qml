import QtQuick
import QtTest
import MD3E.Theme
import MD3E.Components as M
import QtMD3E.Gallery

Item {
    width: 900; height: 720
    Gallery { id: gallery; anchors.fill: parent; currentId: "Dialog" }

    TestCase {
        name: "GalleryDialog"
        when: windowShown
        readonly property var win: gallery.Window.window

        function get(name) {
            const item = findChild(win.contentItem, name);
            verify(!!item, name);
            return item;
        }
        function choose(name) { get("dialog-" + name).click(); }
        function show(name) {
            const dialog = get(name);
            mouseClick(get("openDialog"));
            tryCompare(dialog, "opened", true);
            return dialog;
        }
        function cleanup() {
            get("dialogPanel").close();
            get("currentDialog").alertOpen = false;
            get("discardDialog").close();
            tryVerify(() => !findChild(win.contentItem, "alertDialogSurface")?.visible
                && !findChild(win.contentItem, "dialogKeepEditing")?.visible);
            const settings = get("componentPage").dialog;
            settings.variant = "basic";
            settings.alert = settings.withIcon = settings.confirmOnly = false;
            settings.longContent = settings.longActions = settings.rtl = false;
            settings.dismissOnClickOutside = settings.confirmEnabled = true;
            Theme.reset();
        }

        function test_alertDialog() {
            compare(get("pageHeading").text, "Dialogs 对话框");
            compare(get("dialog-basic").text, "基本对话框");
            compare(get("dialog-fullScreen").text, "全屏对话框");
            choose("withIcon");
            choose("confirmOnly");
            const dialog = show("alertDialog");
            verify(dialog instanceof M.AlertDialog);
            const surface = get("alertDialogSurface");
            verify(surface.width >= 280 && surface.width <= 560);
            verify(get("dialogIcon").visible && get("dialogTitle").visible && get("dialogText").visible);
            verify(!dialog.dismissButton);
            mouseClick(get("dialogConfirm"));
            tryVerify(() => !surface.visible);
            compare(get("dialogResult").text, "已确认");
            choose("confirmEnabled");
            verify(!get("dialog-confirmOnly").checked && !get("dialog-confirmOnly").enabled);
            choose("dismissOnClickOutside");
            show("alertDialog");
            mouseClick(gallery, 10, 10);
            verify(dialog.opened);
            keyClick(Qt.Key_Escape);
            tryCompare(get("dialogResult"), "text", "已取消");
        }

        function test_reopenAfterDismissal() {
            const example = get("currentDialog");
            const dialog = show("alertDialog");
            keyClick(Qt.Key_Escape);
            tryCompare(example, "alertOpen", false);
            verify(!dialog.visibleInOverlay);
            show("alertDialog");
            mouseClick(gallery, 8, 8);
            tryCompare(example, "alertOpen", false);
            compare(example.result, "已取消");
            show("alertDialog");
            mouseClick(get("dialogConfirm"));
            tryCompare(dialog, "visibleInOverlay", false);
            verify(!example.alertOpen);
            compare(example.result, "已确认");
        }

        function test_longActionsAndPolicies() {
            Theme.setThemeMode("dark");
            for (const key of ["longActions", "longContent", "alert", "confirmEnabled", "rtl"])
                choose(key);
            const dialog = show("alertDialog");
            const surface = get("alertDialogSurface"), scroll = get("dialogNotifications");
            const confirm = get("dialogConfirm"), cancel = get("dialogCancel");
            verify(scroll.contentHeight > scroll.height);
            verify(!confirm.enabled && cancel.enabled);
            verify(cancel.mapToItem(surface, 0, 0).y >= confirm.mapToItem(surface, 0, confirm.height).y);
            keyClick(Qt.Key_Escape);
            mouseClick(gallery, 10, 10);
            verify(dialog.opened);
            mouseClick(cancel);
            tryVerify(() => !surface.visible);
            compare(get("dialogResult").text, "已取消");
            compare(get("dialogResult").color, Theme.colors.onSurface);
        }

        function test_fullScreenCompositionAndDiscard() {
            choose("fullScreen");
            choose("longContent");
            const panel = show("dialogPanel");
            compare(panel.width, win.width);
            compare(panel.height, win.height);
            const scroll = get("dialogScroll");
            tryVerify(() => scroll.height > 0 && scroll.contentHeight > scroll.height);
            const draft = get("dialogDraft"), result = get("dialogResult");
            const before = result.text;
            mouseClick(draft);
            verify(get("currentDialog").dirty);
            compare(result.text, before);
            mouseClick(get("dialogSave"));
            tryCompare(panel, "visible", false);
            verify(result.text !== before);
            const saved = result.text;
            show("dialogPanel");
            mouseClick(draft);
            mouseClick(get("dialogClose"));
            const discard = get("discardDialog");
            verify(discard instanceof M.BasicAlertDialog);
            tryCompare(discard, "opened", true);
            verify(get("dialogKeepEditing").activeFocus);
            mouseClick(get("dialogKeepEditing"));
            tryCompare(get("dialogClose"), "activeFocus", true);
            verify(panel.opened && get("currentDialog").dirty);
            keyClick(Qt.Key_Escape);
            tryCompare(discard, "opened", true);
            mouseClick(get("dialogDiscard"));
            tryCompare(panel, "visible", false);
            compare(result.text, saved);
            verify(!get("currentDialog").dirty);
        }
    }
}
