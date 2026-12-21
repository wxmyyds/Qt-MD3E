import QtQuick
import QtTest
import MD3E.Theme
import QtMD3E.Gallery

Item {
    width: 900; height: 560
    Gallery { id: gallery; anchors.fill: parent; currentId: "Dialog" }
    TestCase {
        name: "GalleryDialog"
        when: windowShown

        function get(name) {
            const obj = findChild(gallery.Window.window.contentItem, name);
            verify(!!obj, name);
            return obj;
        }
        function openDialog() {
            const dialog = get("currentDialog");
            verify(dialog.valid);
            mouseClick(get("openDialog"));
            tryCompare(dialog, "opened", true);
            const panel = get("dialogPanel"), win = gallery.Window.window;
            compare(dialog.Window.window, win);
            compare(dialog.fullScreen, dialog.variant === "fullScreen");
            if (dialog.fullScreen) {
                compare(panel.width, win.width); compare(panel.height, win.height);
                compare(panel.mapToItem(win.contentItem, 0, 0), Qt.point(0, 0));
                verify(!get("dialogScrim").visible && get("dialogClose").visible);
                compare(get("dialogScroll").y, Appearance.dialog.headerHeight);
            } else {
                verify(panel.width > 0 && panel.width < win.width && panel.height <= win.height);
                verify(get("dialogScrim").visible);
            }
        }
        function waitClosed() {
            tryVerify(() => !findChild(gallery.Window.window.contentItem, "dialogPanel")?.visible);
            verify(!get("currentDialog").opened);
        }
        function cleanup() {
            Theme.reset();
        }
        function test_preview() {
            verify(gallery.pages.some(page => page.id === "Dialog"));
            const dialog = get("currentDialog"), result = get("dialogResult");
            compare(dialog.variant, "basic");
            compare(get("dialog-basic").text, "基本对话框");
            compare(get("dialog-fullScreen").text, "全屏对话框");
            compare(get("dialog-alert").text, "必须选择操作才能关闭");
            verify(!dialog.alert);
            compare(get("openDialog").text, "打开基本对话框");
            openDialog();
            mouseClick(get("dialogConfirm"));
            waitClosed();
            compare(result.text, "已确认");

            Theme.setThemeMode("dark");
            compare(result.color, Theme.colors.onSurface);
            get("dialog-dismissOnClickOutside").click();
            verify(!dialog.dismissOnClickOutside);
            for (const key of ["alert", "withIcon", "longContent", "longActions", "rtl", "confirmEnabled"])
                get("dialog-" + key).click();
            verify(dialog.alert && dialog.LayoutMirroring.enabled);
            compare(dialog.iconName, "delete");
            verify(dialog.confirmText.length > 10 && dialog.cancelText.length > 10);
            verify(!dialog.dismissOnClickOutside && !dialog.confirmEnabled);
            openDialog();
            verify(!get("dialogConfirm").enabled);
            verify(get("dialogScroll").interactive);
            verify(get("dialogCancel").y > get("dialogConfirm").y);
            mouseClick(get("dialogCancel"));
            waitClosed();
            compare(result.text, "已取消");

            verify(!get("dialog-confirmOnly").enabled);
            get("dialog-confirmEnabled").click();
            get("dialog-confirmOnly").click();
            compare(dialog.cancelText, "");
            get("dialog-confirmEnabled").click();
            verify(!get("dialog-confirmOnly").checked && dialog.cancelText.length > 0);
            get("dialog-confirmEnabled").click();
            get("dialog-longContent").click();
            get("dialog-fullScreen").click();
            compare(dialog.variant, "fullScreen");
            verify(!dialog.alert && !dialog.iconName && !get("dialog-alert").visible);
            compare(get("openDialog").text, "打开全屏对话框");
            verify(!get("dialog-dismissOnClickOutside").visible);
            openDialog();
            const draft = get("dialogDraft");
            verify(!draft.checked && !dialog.dirty);
            mouseClick(draft);
            verify(dialog.dirty && result.text.includes("关闭"));
            mouseClick(get("dialogConfirm"));
            waitClosed();
            verify(result.text.includes("开启"));
            openDialog();
            verify(draft.checked && !dialog.dirty);
            mouseClick(get("dialogClose"));
            waitClosed();
            verify(result.text.includes("开启"));

            openDialog();
            const win = gallery.Window.window;
            mouseClick(draft);
            verify(dialog.dirty);
            mouseClick(get("dialogClose"));
            tryVerify(() => win.activeFocusItem?.text === "继续编辑");
            mouseClick(win.activeFocusItem);
            tryVerify(() => win.activeFocusItem?.objectName === "dialogClose");
            verify(dialog.dirty && dialog.opened);
            dialog.reject();
            tryVerify(() => win.activeFocusItem?.text === "继续编辑");
            const discard = findChild(win.activeFocusItem.parent, "dialogConfirm");
            compare(discard.text, "放弃更改");
            mouseClick(discard);
            waitClosed();
            verify(win.visible && result.text.includes("开启") && !dialog.dirty);
            get("dialog-basic").click();
            openDialog();
            mouseClick(get("dialogCancel"));
            waitClosed();
        }
    }
}
