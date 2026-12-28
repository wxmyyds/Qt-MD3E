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
    Gallery { id: gallery; anchors.fill: parent; currentId: "BottomSheet" }

    TestCase {
        name: "GalleryBottomSheet"
        when: windowShown

        function get(name, parent = gallery) {
            const item = findChild(parent, name);
            verify(!!item, name);
            return item;
        }

        function choose(option) { get("bottomsheet-" + option).click(); }

        function waitForState(controller, value) {
            tryCompare(controller, "currentValue", value);
            tryCompare(controller, "isAnimationRunning", false);
            compare(controller.targetValue, value);
        }

        function selectAnotherCity(panel) {
            const destination = get("bottomSheetDestination");
            const first = get("bottomSheetCity-0", panel);
            const city = destination.text.includes(first.modelData) ? get("bottomSheetCity-1", panel) : first;
            mouseClick(city);
            verify(destination.text.includes(city.modelData));
        }

        function cleanup() {
            gallery.currentId = "BottomSheet";
            const settings = get("componentPage").bottomSheet;
            settings.variant = "standard";
            const controller = get("standardBottomSheet").sheetState;
            controller.hide();
            waitForState(controller, M.SheetValue.Hidden);
            settings.longContent = false;
            settings.withHandle = true;
            settings.gesturesEnabled = true;
            settings.rtl = false;
            Theme.reset();
        }

        function test_standard() {
            compare(get("pageHeading").text, "Bottom sheets 底部面板");
            const preview = get("bottomSheetPreview");
            const sheet = get("standardBottomSheet");
            verify(sheet instanceof M.BottomSheet);
            compare(sheet.height, 420);
            compare(sheet.width, preview.width);
            compare(sheet.sheetState.currentValue, M.SheetValue.Hidden);
            verify(sheet.gesturesEnabled);
            mouseClick(get("openBottomSheet"));
            waitForState(sheet.sheetState, M.SheetValue.PartiallyExpanded);
            const panel = get("sheetPanel", sheet);
            verify(panel.visible && panel.width <= preview.width);
            verify(panel.mapToItem(preview, 0, 0).y > 0);
            verify(get("sheetHandle", sheet).visible);
            const destination = get("bottomSheetDestination");
            const previous = destination.text;
            mouseClick(get("bottomSheetNext"));
            verify(destination.text !== previous);
            verify(panel.visible);
            selectAnotherCity(panel);
            mouseClick(get("bottomSheetClose", sheet));
            waitForState(sheet.sheetState, M.SheetValue.Hidden);
        }

        function test_buttonsWithoutGestures_data() {
            return [{ tag: "standard" }, { tag: "modal" }];
        }

        function test_buttonsWithoutGestures(data) {
            Theme.setDark(true);
            choose(data.tag);
            for (const key of ["longContent", "withHandle", "gesturesEnabled", "rtl"])
                choose(key);
            const modal = data.tag === "modal";
            const loader = get("modalBottomSheetLoader");
            verify(!loader.active);
            mouseClick(get("openBottomSheet"));
            const sheet = modal ? loader.item : get("standardBottomSheet");
            verify(sheet instanceof (modal ? M.ModalBottomSheet : M.BottomSheet));
            verify(!sheet.dragHandle);
            verify(!(modal ? sheet.sheetGesturesEnabled : sheet.gesturesEnabled));
            const controller = sheet.sheetState;
            waitForState(controller, M.SheetValue.PartiallyExpanded);
            const panel = get("sheetPanel", modal ? scene.Overlay.overlay : sheet);
            const title = get("bottomSheetTitle", panel);
            compare(title.effectiveHorizontalAlignment, Text.AlignRight);
            compare(title.color, Theme.colors.onSurface);
            const expand = get("bottomSheetExpand", panel);
            const close = get("bottomSheetClose", panel);
            verify(expand.x > close.x);
            mouseClick(expand);
            waitForState(controller, M.SheetValue.Expanded);
            const scroll = get("sheetScroll", panel);
            verify(scroll.contentHeight > scroll.height);
            mouseClick(expand);
            waitForState(controller, M.SheetValue.PartiallyExpanded);
            mouseClick(close);
            if (modal)
                tryCompare(loader, "active", false);
            else
                waitForState(controller, M.SheetValue.Hidden);
        }

        function test_keyboardDismiss() {
            choose("modal");
            const opener = get("openBottomSheet"), loader = get("modalBottomSheetLoader");
            opener.forceActiveFocus(Qt.TabFocusReason);
            keyClick(Qt.Key_Space);
            waitForState(loader.item.sheetState, M.SheetValue.PartiallyExpanded);
            verify(get("sheetHandle", scene.Overlay.overlay).visualFocus);
            keyClick(Qt.Key_Escape);
            tryCompare(loader, "active", false);
            verify(opener.activeFocus && opener.visualFocus);
        }
        function test_modalDismissAndReopen() {
            choose("modal");
            const loader = get("modalBottomSheetLoader");
            const destination = get("bottomSheetDestination");
            const previous = destination.text;
            mouseClick(get("openBottomSheet"));
            const overlay = scene.Overlay.overlay;
            waitForState(loader.item.sheetState, M.SheetValue.PartiallyExpanded);
            const scrim = get("sheetScrim", overlay);
            verify(scrim.visible);
            compare(scrim.width, scene.width);
            compare(scrim.height, scene.height);
            mouseClick(get("bottomSheetNext"));
            tryCompare(loader, "active", false);
            compare(destination.text, previous);
            verify(get("openBottomSheet").activeFocus && !get("openBottomSheet").visualFocus);
            mouseClick(get("openBottomSheet"));
            waitForState(loader.item.sheetState, M.SheetValue.PartiallyExpanded);
            const panel = get("sheetPanel", overlay);
            selectAnotherCity(panel);
            mouseClick(get("bottomSheetClose", panel));
            tryCompare(loader, "active", false);
            tryVerify(() => !findChild(overlay, "sheetScrim")?.visible);
        }
    }
}
