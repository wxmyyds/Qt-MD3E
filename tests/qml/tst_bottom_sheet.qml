import QtQuick
import QtQuick.Controls
import QtTest
import MD3E.Theme
import MD3E.Components as M

Item {
    id: scene
    width: 840; height: 640
    property int dismissals: 0
    property int clicks: 0
    M.Button { id: opener; onClick: () => scene.clicks++; Text { text: "Open" } }
    Component {
        id: standard
        M.BottomSheet {
            width: 420; height: 640
            property real bodyHeight: 960
            content: Text { objectName: "body"; text: "Example"; height: bodyHeight }
            onDismissRequest: scene.dismissals++
        }
    }
    Component {
        id: modal
        M.ModalBottomSheet {
            content: Item {
                implicitHeight: 960
                M.Button { objectName: "first"; onClick: () => {}; Text { text: "First" } }
                M.Button { objectName: "last"; anchors.bottom: parent.bottom; onClick: () => {}; Text { text: "Last" } }
            }
            onDismissRequest: scene.dismissals++
        }
    }
    Component { id: controller; M.SheetState {} }
    Component {
        id: immediate
        M.BottomSheet {
            anchors.fill: parent
            content: Text { text: "Example" }
            Component.onCompleted: sheetState.show()
        }
    }
    TestCase {
        name: "BottomSheet"
        when: windowShown
        readonly property int hidden: M.SheetValue.Hidden
        readonly property int partial: M.SheetValue.PartiallyExpanded
        readonly property int expanded: M.SheetValue.Expanded
        function create(template, args = {}) {
            const obj = createTemporaryObject(template, scene, args);
            verify(!!obj);
            return obj;
        }
        function settled(state, value) {
            tryCompare(state, "currentValue", value);
            tryCompare(state, "isAnimationRunning", false);
            compare(state.targetValue, value);
            compare(state.isVisible, value !== hidden);
        }
        function cleanup() {
            Theme.reset();
            scene.dismissals = 0;
            scene.clicks = 0;
        }
        function test_initialShow() {
            opener.forceActiveFocus();
            const sheet = create(immediate);
            settled(sheet.sheetState, partial);
            keyClick(Qt.Key_Tab);
            verify(findChild(sheet, "sheetHandle").activeFocus);
            keyClick(Qt.Key_Space);
            settled(sheet.sheetState, hidden);
            verify(opener.activeFocus);
        }
        function test_layout() {
            const sheet = create(standard);
            const panel = findChild(sheet, "sheetPanel"), state = sheet.sheetState;
            verify(!panel.visible && state.hasExpandedState && state.hasPartiallyExpandedState);
            compare(state.requireOffset(), 640);
            state.show();
            compare(state.targetValue, partial);
            compare(state.currentValue, hidden);
            tryVerify(() => state.isAnimationRunning && panel.y < 640);
            verify(!state.isVisible);
            settled(state, partial);
            compare(panel.y, 320); compare(panel.width, 420);
            compare(panel.topLeftRadius, 28); compare(panel.bottomRightRadius, 0);
            compare(panel.color, Theme.colors.surfaceContainerLow);
            const handle = findChild(panel, "sheetHandle"), marker = findChild(handle, "sheetMarker");
            compare(handle.height, 48); compare(marker.y, 22);
            compare(marker.width, 32); compare(marker.height, 4);
            fuzzyCompare(marker.item.color.a, 0.4, 0.01);
            compare(findChild(panel, "body").color.toString(), Theme.colors.onSurface.toString());
            Theme.setDark(true);
            tryCompare(panel, "color", Theme.colors.surfaceContainerLow);
            state.expand(); settled(state, expanded);
            compare(panel.y, 72);
            sheet.width = 640; compare(panel.width, 640);
            sheet.width = 700; compare(panel.width, 588); compare(panel.x, 56); compare(panel.y, 56);
            sheet.width = 840; compare(panel.width, 640); compare(panel.x, 100);
            sheet.maxWidth = 500; compare(panel.width, 500);
            sheet.bodyHeight = 80; compare(panel.y, 512);
            sheet.contentWindowInsets = Qt.rect(12, 8, 24, 16);
            compare(panel.y, 488); compare(findChild(panel, "sheetScroll").width, 464);
            sheet.dragHandle = null; compare(panel.y, 536);
            state.partialExpand(); settled(state, partial); compare(panel.y, 536);
            state.hide(); settled(state, hidden); compare(scene.dismissals, 0);
        }
        function test_keyboard() {
            const sheet = create(standard), state = sheet.sheetState;
            state.show(); settled(state, partial);
            const handle = findChild(sheet, "sheetHandle");
            opener.forceActiveFocus(); keyClick(Qt.Key_Tab);
            verify(handle.activeFocus && findChild(handle, "sheetFocus").visible);
            compare(handle.Accessible.role, Accessible.Button);
            keyClick(Qt.Key_Space); settled(state, expanded);
            keyClick(Qt.Key_PageDown); verify(findChild(sheet, "sheetScroll").contentY > 0);
            keyClick(Qt.Key_Escape); settled(state, partial);
            keyClick(Qt.Key_Return); settled(state, expanded);
            mouseClick(handle); settled(state, hidden); compare(scene.dismissals, 1);
        }
        function test_background() {
            const sheet = create(standard), state = sheet.sheetState;
            state.show(); settled(state, partial);
            mouseClick(opener); compare(scene.clicks, 1);
            sheet.backHandlerEnabled = false; keyClick(Qt.Key_Escape); compare(state.targetValue, partial);
            sheet.backHandlerEnabled = true; keyClick(Qt.Key_Escape); settled(state, hidden);
            compare(scene.dismissals, 1);
        }
        function test_allowedValues() {
            const state = create(controller, { initialValue: expanded, enabledValues: [partial, expanded] });
            const next = create(controller, { enabledValues: [hidden, expanded] });
            const sheet = create(standard, { sheetState: state });
            compare(state.requireOffset(), 72);
            mouseClick(findChild(sheet, "sheetHandle")); settled(state, partial);
            let rejected = false;
            try { state.hide(); } catch (e) { rejected = true; }
            verify(rejected); compare(scene.dismissals, 0);
            sheet.sheetState = next;
            verify(!state.hasExpandedState && !next.hasPartiallyExpandedState);
            next.show(); settled(next, expanded);
            next.confirmValueChange = value => value !== hidden;
            next.hide(); settled(next, expanded);
        }
        function test_interrupt() {
            const sheet = create(standard), state = sheet.sheetState;
            state.show(); tryVerify(() => state.requireOffset() < 600);
            state.hide(); compare(state.targetValue, hidden);
            state.expand(); sheet.height = 570; settled(state, expanded);
            compare(state.requireOffset(), 72);
            mouseClick(findChild(sheet, "sheetHandle")); compare(state.targetValue, hidden);
            state.show(); settled(state, partial); compare(scene.dismissals, 0);
            sheet.height = 520; compare(state.requireOffset(), 260);
            sheet.bodyHeight = 50; compare(state.requireOffset(), 422);
            mouseClick(findChild(sheet, "sheetHandle")); settled(state, hidden); compare(scene.dismissals, 1);
        }
        function test_drag() {
            const sheet = create(standard), state = sheet.sheetState;
            const scroll = findChild(sheet, "sheetScroll");
            state.show(); settled(state, partial);
            findChild(sheet, "sheetHandle").forceActiveFocus(Qt.TabFocusReason);
            keyClick(Qt.Key_PageDown); compare(scroll.contentY, scroll.height);
            mouseDrag(sheet, 150, 413, 0, 145); settled(state, partial);
            verify(scroll.contentY > 0 && scroll.contentY < scroll.height);
            keyClick(Qt.Key_PageUp); compare(scroll.contentY, 0);
            sheet.gesturesEnabled = false;
            mouseDrag(sheet, 150, 342, 0, -180); settled(state, partial);
            sheet.gesturesEnabled = true;
            mousePress(sheet, 150, 342);
            mouseMove(sheet, 150, 285, 20); mouseMove(sheet, 150, 185, 20);
            verify(state.requireOffset() < 240);
            sheet.enabled = false;
            mouseRelease(sheet, 150, 185);
            settled(state, partial); compare(state.requireOffset(), 320);
            sheet.enabled = true;
            state.confirmValueChange = value => value !== expanded;
            mouseDrag(sheet, 150, 342, 0, -180); settled(state, partial);
            compare(state.requireOffset(), 320);
            state.confirmValueChange = value => true;
            mouseDrag(sheet, 150, 342, 0, -180); settled(state, expanded);
            mouseDrag(sheet, 150, 490, 0, -160); verify(scroll.contentY > 100);
            mouseDrag(sheet, 150, 200, 0, 290); settled(state, partial); compare(scroll.contentY, 0);
            mouseDrag(sheet, 150, 342, 0, 180); settled(state, hidden); compare(scene.dismissals, 1);
        }
        function test_rejectDismissDuringShow() {
            const sheet = create(standard), state = sheet.sheetState;
            let dismissChecks = 0;
            state.confirmValueChange = value => {
                if (value !== hidden) return true;
                ++dismissChecks;
                return false;
            };
            state.show();
            tryVerify(() => state.isAnimationRunning && state.requireOffset() < 370);
            const start = state.requireOffset() + 22;
            mousePress(sheet, 150, start);
            mouseMove(sheet, 150, start + 30, 10);
            mouseMove(sheet, 150, start + 150, 10);
            // The candidate must already be Hidden before velocity is used on release.
            compare(state.currentValue, hidden);
            compare(state.targetValue, hidden);
            mouseRelease(sheet, 150, start + 150);
            compare(dismissChecks, 1);
            settled(state, partial);
            compare(state.requireOffset(), 320);
            compare(scene.dismissals, 0);
        }
        function test_changeStateDuringDrag() {
            const first = create(controller), second = create(controller);
            const sheet = create(standard, { sheetState: first });
            first.show(); settled(first, partial);
            mousePress(sheet, 150, 342);
            mouseMove(sheet, 150, 280, 20); mouseMove(sheet, 150, 170, 20);
            verify(first.requireOffset() < 240);
            sheet.sheetState = second;
            mouseRelease(sheet, 150, 170);
            settled(second, hidden);
            sheet.sheetState = first;
            settled(first, partial);
            compare(first.requireOffset(), 320);
            compare(scene.dismissals, 0);
        }
        function test_quickTouch() {
            const sheet = create(standard), state = sheet.sheetState;
            state.show(); settled(state, partial);
            const touch = touchEvent(sheet);
            touch.press(0, sheet, 175, 342).commit();
            touch.move(0, sheet, 175, 122).commit();
            tryVerify(() => state.requireOffset() < 220);
            touch.release(0, sheet, 175, 122).commit();
            settled(state, expanded);
        }
        Component {
            id: passiveModal
            M.ModalBottomSheet {
                dragHandle: null
                content: Item { implicitHeight: 200 }
            }
        }
        function test_modalWithoutTabStops() {
            opener.forceActiveFocus();
            const sheet = create(passiveModal);
            settled(sheet.sheetState, partial);
            const panel = findChild(scene.Overlay.overlay, "sheetPanel");
            verify(panel.activeFocus);
            keyClick(Qt.Key_Tab);
            verify(panel.activeFocus);
            keyClick(Qt.Key_Backtab, Qt.ShiftModifier);
            verify(panel.activeFocus);
            sheet.sheetState.hide();
            settled(sheet.sheetState, hidden);
            verify(opener.activeFocus);
        }
        function test_unbindDuringMeasurement() {
            const sheet = create(standard);
            const original = sheet.sheetState;
            const state = create(controller, { initialValue: expanded });
            state.hasExpandedStateChanged.connect(() => {
                if (state.hasExpandedState) sheet.sheetState = null;
            });
            sheet.sheetState = state;
            compare(sheet.sheetState, null);
            verify(!state.hasExpandedState);
            verify(!findChild(sheet, "sheetPanel").visible);
            sheet.sheetState = original;
            verify(original.hasExpandedState);
            original.expand();
            settled(original, expanded);
            verify(findChild(sheet, "sheetPanel").visible);
        }
        function test_reentrantConfirmation() {
            const state = create(standard).sheetState;
            state.confirmValueChange = value => {
                if (value === partial) state.expand();
                return true;
            };
            state.show();
            settled(state, expanded);
            state.confirmValueChange = value => {
                state.enabledValues = [hidden, expanded];
                return true;
            };
            state.partialExpand();
            settled(state, expanded);
            verify(!state.hasPartiallyExpandedState);
        }
        function test_modal() {
            opener.forceActiveFocus(Qt.TabFocusReason);
            const sheet = create(modal), state = sheet.sheetState, overlay = scene.Overlay.overlay;
            settled(state, partial);
            const scrim = findChild(overlay, "sheetScrim"), handle = findChild(overlay, "sheetHandle");
            verify(handle.activeFocus); fuzzyCompare(scrim.color.a, 0.32, 0.01);
            keyClick(Qt.Key_Tab); verify(findChild(overlay, "first").activeFocus);
            keyClick(Qt.Key_Tab); verify(findChild(overlay, "last").activeFocus);
            verify(findChild(overlay, "sheetScroll").contentY > 0);
            keyClick(Qt.Key_Tab); verify(handle.activeFocus);
            keyClick(Qt.Key_Backtab, Qt.ShiftModifier); verify(findChild(overlay, "last").activeFocus);
            sheet.properties.shouldDismissOnClickOutside = false;
            mouseClick(opener); compare(scene.clicks, 0); compare(state.targetValue, partial);
            sheet.properties.shouldDismissOnBackPress = false;
            keyClick(Qt.Key_Escape); compare(state.targetValue, partial);
            sheet.properties.shouldDismissOnBackPress = true;
            state.expand(); settled(state, expanded);
            keyClick(Qt.Key_Escape); settled(state, partial);
            const last = findChild(overlay, "last"), scroll = findChild(overlay, "sheetScroll");
            verify(last.activeFocus);
            verify(last.mapToItem(scroll, 0, last.height).y <= scroll.height);
            sheet.properties.shouldDismissOnClickOutside = true;
            state.expand(); settled(state, expanded);
            mouseClick(opener); settled(state, hidden);
            compare(scene.dismissals, 1); verify(!scrim.visible && opener.activeFocus);
            state.show(); settled(state, partial); verify(handle.activeFocus);
            state.hide(); settled(state, hidden); compare(scene.dismissals, 1);
        }
        function test_backgroundModalCloses() {
            opener.forceActiveFocus(Qt.TabFocusReason);
            const lower = create(modal);
            settled(lower.sheetState, partial);
            const upper = create(modal);
            settled(upper.sheetState, partial);
            lower.sheetState.hide(); settled(lower.sheetState, hidden);
            verify(!opener.activeFocus);
            keyClick(Qt.Key_Space);
            compare(scene.clicks, 0);
            settled(upper.sheetState, expanded);
        }
        function test_modalInterrupt() {
            const sheet = create(modal, { dragHandle: null }), state = sheet.sheetState;
            tryVerify(() => state.isAnimationRunning && state.requireOffset() < 500);
            verify(findChild(scene.Overlay.overlay, "first").activeFocus);
            mouseClick(opener); settled(state, hidden);
            compare(scene.dismissals, 1); verify(!findChild(scene.Overlay.overlay, "sheetPanel")?.visible);
        }
    }
}
