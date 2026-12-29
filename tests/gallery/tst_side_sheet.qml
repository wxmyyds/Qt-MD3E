import QtQuick
import QtQuick.Controls
import QtTest
import MD3E.Theme
import MD3E.Components as M
import QtMD3E.Gallery

Item {
    id: scene
    width: 1180
    height: 800
    Gallery { id: gallery; width: scene.width; height: scene.height; currentId: "SideSheet" }

    TestCase {
        name: "GallerySideSheet"
        when: windowShown

        function get(name, parent = gallery) {
            const item = findChild(parent, name);
            verify(!!item, name);
            return item;
        }

        function choose(option) { get("sidesheet-" + option).click(); }

        function settled(state, value) {
            tryCompare(state, "currentValue", value);
            tryCompare(state, "isAnimationRunning", false);
            compare(state.targetValue, value);
        }

        function selectCity(panel, index) {
            mouseClick(get("sideSheetChooseCity", panel));
            const city = get("sideSheetCity-" + index, panel);
            const scroll = get("sideSheetScroll", panel);
            tryVerify(() => city.visible && city.width > 0 && scroll.contentHeight >= 3 * city.height);
            mouseClick(city);
            verify(city.Accessible.selected);
        }

        function modalPanel() {
            const loader = get("modalSideSheetLoader");
            tryVerify(() => loader.item instanceof M.ModalSideSheet);
            settled(loader.item.sheetState, M.SheetValue.Expanded);
            const panel = get("sideSheetPanel", scene.Overlay.overlay);
            verify(get("sideSheetHeadline", panel).item.contentWidth > 0);
            return panel;
        }

        function cleanup() {
            gallery.currentId = "SideSheet";
            const settings = get("componentPage").sideSheet;
            settings.variant = "standard";
            const sheet = get("standardSideSheet");
            sheet.sheetState.hide();
            settled(sheet.sheetState, M.SheetValue.Hidden);
            tryCompare(get("modalSideSheetLoader"), "active", false);
            gallery.width = scene.width;
            settings.sheetWidth = 256;
            settings.detached = settings.longContent = settings.rtl = false;
            settings.showDivider = settings.withBack = true;
            settings.variant = "auto";
            Theme.reset();
            tryVerify(() => get("sideSheetPreview").width > 500);
        }

        function test_standardFilter() {
            compare(get("pageHeading").text, "Side sheets 侧边面板");
            choose("standard");
            const preview = get("sideSheetPreview"), body = get("sideSheetBody");
            const sheet = get("standardSideSheet");
            verify(sheet instanceof M.SideSheet);
            compare(sheet.sheetState.currentValue, M.SheetValue.Hidden);
            compare(body.width, preview.width);
            mouseClick(get("openSideSheet"));
            settled(sheet.sheetState, M.SheetValue.Expanded);
            const panel = get("sideSheetPanel", sheet);
            compare(panel.width, 256);
            verify(get("sideSheetHeadline", panel).item.contentWidth > 0);
            verify(get("sideSheetEdge", panel).visible && get("sideSheetActionDivider", panel).visible);
            compare(body.width + panel.width, preview.width);
            compare(panel.mapToItem(preview, 0, 0).x, body.width);
            const place = get("sideSheetPlace"), previous = place.text;
            mouseClick(get("sideSheetNext"));
            verify(place.text !== previous);
            selectCity(panel, 1);
            const back = get("sideSheetBack", panel);
            compare(back.Accessible.name, "返回筛选");
            mouseClick(back);
            const summary = get("sideSheetChooseCity", panel);
            tryVerify(() => summary.visible && summary.Accessible.name.includes("苏州"));
            mouseClick(get("sideSheetApply", panel));
            settled(sheet.sheetState, M.SheetValue.Hidden);
            compare(body.width, preview.width);
            compare(get("sideSheetFilter").text, "苏州");
            compare(place.text, "拙政园");
            mouseClick(get("openSideSheet"));
            settled(sheet.sheetState, M.SheetValue.Expanded);
            mouseClick(get("sideSheetReset", panel));
            mouseClick(get("sideSheetApply", panel));
            settled(sheet.sheetState, M.SheetValue.Hidden);
            compare(get("sideSheetFilter").text, "全部城市");
        }

        function test_detachedRtl() {
            Theme.setDark(true);
            for (const key of ["standard", "width-320", "detached", "rtl", "withBack", "longContent", "showDivider"])
                choose(key);
            const sheet = get("standardSideSheet"), preview = get("sideSheetPreview");
            mouseClick(get("openSideSheet"));
            settled(sheet.sheetState, M.SheetValue.Expanded);
            verify(sheet.detached && !sheet.showDivider);
            const panel = get("sideSheetPanel", sheet), body = get("sideSheetBody");
            compare(panel.width, 320);
            verify(!get("sideSheetEdge", panel).visible && !get("sideSheetActionDivider", panel).visible);
            verify(sheet.width > panel.width);
            compare(body.x, sheet.width);
            compare(body.x + body.width, preview.width);
            const origin = panel.mapToItem(preview, 0, 0);
            verify(origin.x > 0 && origin.y > 0 && origin.x + panel.width <= body.x);
            const scroll = get("sideSheetScroll", panel);
            tryVerify(() => scroll.contentHeight > scroll.height);
            verify(get("sideSheetReset", panel).x > get("sideSheetApply", panel).x);
            mouseClick(get("sideSheetClose", panel));
            settled(sheet.sheetState, M.SheetValue.Hidden);
            compare(body.x, 0);
        }

        function test_modalDismissAndApply() {
            choose("modal");
            choose("width-400");
            const loader = get("modalSideSheetLoader");
            const place = get("sideSheetPlace"), previous = place.text;
            mouseClick(get("openSideSheet"));
            const panel = modalPanel();
            compare(panel.width, 400);
            verify(!get("sideSheetEdge", panel).visible && get("sideSheetActionDivider", panel).visible);
            compare(get("sideSheetBody").width, get("sideSheetPreview").width);
            const scrim = get("sheetScrim", scene.Overlay.overlay);
            compare(scrim.width, scene.width);
            compare(scrim.height, scene.height);
            mouseClick(get("sideSheetNext"));
            tryCompare(loader, "active", false);
            compare(place.text, previous);
            mouseClick(get("openSideSheet"));
            const reopened = modalPanel();
            selectCity(reopened, 2);
            mouseClick(get("sideSheetApply", reopened));
            tryCompare(loader, "active", false);
            compare(get("sideSheetFilter").text, "南京");
            mouseClick(get("openSideSheet"));
            modalPanel();
            keyClick(Qt.Key_Escape);
            tryCompare(loader, "active", false);
        }

        function test_cancelDuringExit() {
            choose("modal");
            const loader = get("modalSideSheetLoader"), filter = get("sideSheetFilter");
            const previous = filter.text;
            mouseClick(get("openSideSheet"));
            const panel = modalPanel();
            selectCity(panel, previous === "苏州" ? 0 : 1);
            const apply = get("sideSheetApply", panel);
            apply.forceActiveFocus(Qt.TabFocusReason);
            keyClick(Qt.Key_Escape);
            compare(loader.item.sheetState.targetValue, M.SheetValue.Hidden);
            verify(loader.item.sheetState.isAnimationRunning);
            keyClick(Qt.Key_Space);
            mouseClick(apply);
            tryCompare(loader, "active", false);
            compare(filter.text, previous);
        }
        function test_keyboardHandoff() {
            const sheet = get("standardSideSheet"), open = get("openSideSheet");
            const close = get("sideSheetClose", sheet);
            open.forceActiveFocus(Qt.TabFocusReason);
            keyClick(Qt.Key_Space);
            settled(sheet.sheetState, M.SheetValue.Expanded);
            verify(close.visualFocus);
            gallery.width = 920;
            const panel = modalPanel();
            get("sideSheetClose", panel).forceActiveFocus(Qt.TabFocusReason);
            gallery.width = scene.width;
            tryCompare(get("modalSideSheetLoader"), "active", false);
            settled(sheet.sheetState, M.SheetValue.Expanded);
            verify(close.visualFocus);
            keyClick(Qt.Key_Return);
            settled(sheet.sheetState, M.SheetValue.Hidden);
            verify(open.visualFocus);
        }
        function test_focusMovedDuringExit() {
            choose("standard");
            const sheet = get("standardSideSheet"), open = get("openSideSheet");
            open.forceActiveFocus(Qt.TabFocusReason);
            keyClick(Qt.Key_Space);
            settled(sheet.sheetState, M.SheetValue.Expanded);
            keyClick(Qt.Key_Return);
            compare(sheet.sheetState.targetValue, M.SheetValue.Hidden);
            const next = get("sideSheetNext");
            next.forceActiveFocus(Qt.TabFocusReason);
            settled(sheet.sheetState, M.SheetValue.Hidden);
            verify(next.visualFocus);
        }
        function test_autoKeepsDraft() {
            const sheet = get("standardSideSheet"), loader = get("modalSideSheetLoader");
            const preview = get("sideSheetPreview");
            compare(get("componentPage").sideSheet.variant, "auto");
            mouseClick(get("openSideSheet"));
            settled(sheet.sheetState, M.SheetValue.Expanded);
            selectCity(sheet, 0);
            gallery.width = 920;
            const panel = modalPanel();
            verify(preview.width < 476);
            verify(get("sideSheetCity-0", panel).Accessible.selected);
            mouseClick(get("sideSheetBack", panel));
            gallery.width = scene.width;
            tryCompare(loader, "active", false);
            settled(sheet.sheetState, M.SheetValue.Expanded);
            tryVerify(() => get("sideSheetChooseCity", sheet).Accessible.name.includes("杭州"));
            mouseClick(get("sideSheetClose", sheet));
            settled(sheet.sheetState, M.SheetValue.Hidden);
        }
    }
}
