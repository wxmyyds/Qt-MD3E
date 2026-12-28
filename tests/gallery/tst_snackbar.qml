import QtQuick
import QtTest
import MD3E.Theme
import MD3E.Components as M
import QtMD3E.Gallery

Item {
    width: 1280
    height: 800

    Gallery {
        id: gallery
        anchors.fill: parent
        currentId: "Snackbar"
    }

    TestCase {
        name: "GallerySnackbar"
        when: windowShown

        function get(name, parent = gallery) {
            const item = findChild(parent, name);
            verify(!!item, name);
            return item;
        }

        function choose(option) { get("snackbar-" + option).click(); }
        function archive(index) { mouseClick(get("snackbarArchive-" + index)); }
        function feedback(index) { return get("snackbarFeedback-" + index); }

        function shown(text) {
            const host = get("snackbarHost");
            tryVerify(() => {
                const message = findChild(host, "snackbarMessage");
                const surface = findChild(host, "snackbarSurface");
                if (!message?.visible || message.text !== text || !surface?.visible)
                    return false;
                const bottom = surface.mapToItem(host, 0, surface.height).y;
                return surface.width > 0 && Math.abs(host.height - bottom - 12) < 1;
            });
            return get("snackbarMessage", host);
        }

        function init() {
            gallery.currentId = "Snackbar";
            tryVerify(() => get("snackbarPreview").width > 624);
            waitForRendering(gallery);
        }

        function cleanup() {
            gallery.currentId = "Button";
            const settings = get("componentPage").snackbar;
            settings.action = "undo";
            settings.twoLines = settings.rtl = false;
            settings.withDismissAction = true;
            Theme.reset();
        }

        function test_queueAndUndo() {
            compare(get("pageHeading").text, "Snackbars 消息条");
            const host = get("snackbarHost"), preview = get("snackbarPreview");
            verify(host instanceof M.SnackbarHost);
            const body = get("snackbarMailbox");
            const initialHeight = preview.height;
            const initialRect = body.mapToItem(preview, 0, 0, body.width, body.height);
            archive(0);
            compare(shown("会议纪要已归档").lineCount, 1);
            compare(host.width, preview.width);
            compare(host.y + host.height, preview.height);
            const surface = get("snackbarSurface", host);
            verify(surface.width <= 600);
            fuzzyCompare(surface.mapToItem(host, surface.width / 2, 0).x, host.width / 2, 1);
            compare(preview.height, initialHeight);
            compare(body.mapToItem(preview, 0, 0, body.width, body.height), initialRect);
            verify(!get("snackbarArchive-0").enabled);
            archive(1);
            tryCompare(get("snackbarQueue"), "text", "邮件 · 排队中 1");
            compare(get("snackbarMessage", host).text, "会议纪要已归档");
            verify(!get("snackbar-action-long").enabled);
            mouseClick(get("snackbarAction", host));
            tryCompare(feedback(0), "text", "已撤销 · 收件箱");
            compare(get("snackbarArchive-0").Accessible.name, "归档会议纪要");
            shown("旅行清单已归档");
            mouseClick(get("snackbarDismiss", host));
            tryCompare(feedback(1), "text", "已归档");
            tryCompare(get("snackbar-action-long"), "enabled", true);
            archive(1);
            compare(feedback(1).text, "已移回 · 收件箱");
            archive(1);
            shown("旅行清单已归档");
            mouseClick(get("snackbarDismissCurrent"));
            tryCompare(feedback(1), "text", "已归档");
        }

        function test_twoLinesLongActionRtl() {
            Theme.setDark(true);
            choose("action-long");
            choose("twoLines");
            choose("rtl");
            archive(2);
            const message = shown("活动邀请已归档\n可在归档中查看");
            compare(message.lineCount, 2);
            const host = get("snackbarHost"), action = get("snackbarAction", host);
            verify(host.LayoutMirroring.enabled);
            compare(action.Accessible.name, "撤销并移回收件箱");
            verify(action.mapToItem(host, 0, 0).y >= message.mapToItem(host, 0, message.height).y);
            verify(action.mapToItem(host, action.width / 2, 0).x < host.width / 2);
            mouseClick(action);
            tryCompare(feedback(2), "text", "已撤销 · 收件箱");
        }

        function test_noActionTimeout() {
            choose("action-none");
            choose("withDismissAction");
            archive(0);
            shown("会议纪要已归档");
            const host = get("snackbarHost");
            verify(!findChild(host, "snackbarAction")?.visible);
            verify(!findChild(host, "snackbarDismiss")?.visible);
            tryCompare(feedback(0), "text", "已归档", 10000);
            verify(!host.hostState.currentSnackbarData);
            verify(get("snackbarArchive-0").enabled);
        }
    }
}
