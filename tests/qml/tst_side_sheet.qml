import QtQuick
import QtQuick.Controls
import QtTest
import MD3E.Theme
import MD3E.Icons
import MD3E.Components as M

Item {
    id: scene
    width: 800; height: 620
    property int dismissed: 0
    property int clicks: 0
    property bool rtl: false
    LayoutMirroring.enabled: rtl
    LayoutMirroring.childrenInherit: true
    M.Button { id: opener; x: 350; onClick: () => scene.clicks++; Text { text: "Filters" } }
    Component {
        id: header
        Text { text: "Places" }
    }
    Component {
        id: back
        M.IconButton {
            objectName: "goBack"
            Accessible.name: "Back"
            onClick: () => scene.clicks++
            MaterialSymbol { text: scene.rtl ? "arrow_forward" : "arrow_back" }
        }
    }
    Component {
        id: body
        Item {
            implicitHeight: width < 180 ? 1450 : 960
            M.Button { objectName: "first"; onClick: () => {}; Text { text: "First" } }
            M.Button { objectName: "last"; anchors.bottom: parent.bottom; onClick: () => {}; Text { text: "Last" } }
        }
    }
    Component {
        id: footer
        M.TextButton { objectName: "apply"; onClick: () => {}; Text { text: "Apply" } }
    }
    Component {
        id: standard
        M.SideSheet {
            x: scene.rtl ? 0 : parent.width - width
            height: parent.height
            headline: header; content: body; actions: footer
            onDismissRequest: scene.dismissed++
        }
    }
    Component {
        id: modal
        M.ModalSideSheet {
            headline: header; content: body; actions: footer
            onDismissRequest: scene.dismissed++
        }
    }
    Component { id: stateObject; M.SheetState {} }
    TestCase {
        name: "SideSheet"
        when: windowShown
        readonly property int hidden: M.SheetValue.Hidden
        readonly property int expanded: M.SheetValue.Expanded
        function make(template, args = {}) {
            const object = createTemporaryObject(template, scene, args);
            verify(!!object);
            return object;
        }
        function settled(state, value) {
            tryCompare(state, "currentValue", value);
            tryCompare(state, "isAnimationRunning", false);
            compare(state.targetValue, value);
            compare(state.isVisible, value === expanded);
        }
        function cleanup() {
            scene.rtl = false; scene.clicks = 0; scene.dismissed = 0;
            Theme.reset();
        }
        function test_geometry() {
            const sheet = make(standard), state = sheet.sheetState;
            const panel = findChild(sheet, "sideSheetPanel");
            compare(sheet.width, 0); compare(state.requireOffset(), 256);
            verify(!panel.visible && state.hasExpandedState && !state.hasPartiallyExpandedState);
            state.show(); compare(state.targetValue, expanded);
            tryVerify(() => sheet.width > 0 && sheet.width < 256);
            compare(panel.width, 256); settled(state, expanded);
            compare(state.requireOffset(), 0);
            compare(panel.mapToItem(scene,0,0).x, 544);
            compare(panel.width, 256); compare(panel.height, 620);
            compare(panel.topLeftRadius, 0); compare(panel.color, Theme.colors.surface);
            compare(panel.Accessible.role, Accessible.Dialog); compare(panel.Accessible.name, "Places");
            const title = findChild(panel,"sideSheetHeadline"), close = findChild(panel,"sideSheetClose");
            compare(title.x, 24); compare(title.height, 28); compare(title.item.font.pixelSize, 22);
            compare(title.item.Accessible.role, Accessible.Heading);
            compare(close.width, 48); compare(close.height, 48); compare(close._defaultIconSize, 24);
            compare(close.x + close.width / 2, panel.width - 36);
            compare(close.y + close.height / 2, 36); compare(title.x + title.width, close.x);
            const edge = findChild(panel, "sideSheetEdge");
            verify(edge.visible); compare(edge.color, Theme.colors.outlineVariant);
            sheet.navigationIcon = back;
            const nav = findChild(panel, "sideSheetNavigation");
            compare(nav.x + nav.width / 2, 28); compare(title.x, 52);
            mouseClick(nav); compare(scene.clicks, 1);
            sheet.sheetWidth = 510; compare(panel.width, 400); compare(sheet.width, 400);
            sheet.detached = true; compare(panel.topLeftRadius, 16); compare(panel.bottomRightRadius, 16);
            compare(sheet.width, 432); compare(panel.x, 16); compare(panel.y, 16); compare(panel.height, 588);
            verify(!edge.visible);
            sheet.sheetWidth = 320; compare(sheet.width, 352);
            sheet.showDivider = false; verify(!findChild(sheet,"sideSheetActionDivider").visible);
            mouseClick(opener); compare(scene.clicks, 2); settled(state, expanded);
            mouseClick(close); settled(state, hidden); compare(scene.dismissed, 1);
        }
        function test_narrowAndRtl() {
            scene.rtl = true;
            const sheet = make(standard, {navigationIcon: back});
            sheet.sheetState.show(); settled(sheet.sheetState, expanded);
            const panel = findChild(sheet, "sideSheetPanel"), title = findChild(panel, "sideSheetHeadline");
            compare(panel.mapToItem(scene,0,0).x, 0);
            compare(findChild(panel, "sideSheetClose").x, 12);
            compare(title.x, 60); compare(title.item.effectiveHorizontalAlignment, Text.AlignRight);
            compare(findChild(panel, "sideSheetEdge").x, 255);
            sheet.sheetWidth = 110; title.item.text = "A very long title for a narrow layout";
            verify(!findChild(panel, "sideSheetNavigation").item);
            compare(title.item.elide, Text.ElideRight); verify(title.width > 0);
            sheet.sheetWidth = 256; verify(!!findChild(panel, "goBack"));
            sheet.navigationIcon = null; sheet.actions = null;
            compare(findChild(panel, "sideSheetScroll").height, 548);
            sheet.headline = null; sheet.content = null;
            verify(findChild(panel, "sideSheetClose").visible);
            mouseClick(findChild(panel, "sideSheetClose")); settled(sheet.sheetState, hidden);
        }
        function test_interrupt() {
            const state = make(stateObject), sheet = make(standard, {sheetState: state});
            verify(!state.hasPartiallyExpandedState);
            let rejected = false;
            try { state.partialExpand(); } catch (e) { rejected = true; }
            verify(rejected);
            state.show(); tryVerify(() => sheet.width > 10 && state.isAnimationRunning);
            state.hide(); state.expand(); sheet.sheetWidth = 320; settled(state, expanded);
            compare(sheet.width,320); compare(scene.dismissed,0);
            const close = findChild(sheet, "sideSheetClose");
            state.confirmValueChange = value => value !== hidden;
            mouseClick(close); keyClick(Qt.Key_Escape); settled(state, expanded);
            state.confirmValueChange = value => true;
            sheet.enabled = false; mouseClick(close); keyClick(Qt.Key_Escape); settled(state, expanded);
            sheet.enabled = true; sheet.backHandlerEnabled = false; keyClick(Qt.Key_Escape);
            compare(state.targetValue, expanded);
            mouseClick(close); compare(state.targetValue,hidden);
            state.show(); settled(state,expanded); compare(scene.dismissed,0);
            state.hide(); settled(state,hidden); compare(scene.dismissed,0);
        }
        function test_scroll() {
            const sheet = make(standard); sheet.sheetState.show(); settled(sheet.sheetState, expanded);
            const scroll = findChild(sheet,"sideSheetScroll"), close = findChild(sheet,"sideSheetClose");
            const actions = findChild(sheet, "sideSheetActions");
            const bottom = actions.y;
            compare(findChild(sheet, "first").parent.width, 208); compare(scroll.y, 72);
            compare(scroll.height, 476); compare(scroll.contentHeight, 960);
            verify(findChild(sheet,"sideSheetActionDivider").visible);
            mouseWheel(scroll, 95, 130, 0, -120); tryVerify(() => scroll.contentY > 0);
            mouseDrag(scroll, 10, 90, 155, 0); compare(scroll.contentX, 0);
            compare(sheet.width, 256); compare(close.y, 12); compare(actions.y, bottom);
            opener.forceActiveFocus(); keyClick(Qt.Key_Tab); verify(close.visualFocus);
            keyClick(Qt.Key_Tab); verify(findChild(sheet,"first").activeFocus); compare(scroll.contentY, 0);
            keyClick(Qt.Key_Tab); const last = findChild(sheet,"last");
            verify(last.activeFocus && last.mapToItem(scroll,0,last.height).y <= scroll.height);
            keyClick(Qt.Key_Tab); verify(findChild(sheet,"apply").activeFocus);
            keyClick(Qt.Key_Escape); settled(sheet.sheetState,hidden); compare(scene.dismissed,1);
        }
        function test_reflow() {
            const sheet = make(standard);
            sheet.sheetState.show(); settled(sheet.sheetState, expanded);
            const scroll = findChild(sheet, "sideSheetScroll"), last = findChild(sheet, "last");
            last.forceActiveFocus(Qt.TabFocusReason);
            sheet.sheetWidth = 180;
            tryVerify(() => last.mapToItem(scroll, 0, last.height).y <= scroll.height);
            verify(last.activeFocus);
            sheet.height = 130;
            compare(scroll.height, 0);
            verify(!last.activeFocus);
            sheet.height = 620;
            keyClick(Qt.Key_Tab);
            verify(findChild(sheet, "first").activeFocus);
        }
        function test_incompatibleState() {
            const state = make(stateObject, {initialValue: M.SheetValue.PartiallyExpanded});
            ignoreWarning(/Side sheets do not support PartiallyExpanded/);
            const sheet = make(modal, {sheetState: state});
            mouseClick(opener);
            compare(scene.clicks, 1);
            state.expand(); settled(state, expanded);
            const panel = findChild(scene.Overlay.overlay, "sideSheetPanel");
            tryVerify(() => panel.visible);
            compare(state.requireOffset(), 0);
            state.hide(); settled(state, hidden);
        }
        function test_modalExternalState() {
            const state = make(stateObject), sheet = make(modal, {sheetState: state, navigationIcon: back});
            tryVerify(() => state.isAnimationRunning && state.requireOffset() < 200);
            settled(state, expanded);
            verify(!state.hasPartiallyExpandedState);
            const panel = findChild(scene.Overlay.overlay, "sideSheetPanel");
            verify(findChild(panel, "goBack").activeFocus);
            keyClick(Qt.Key_Tab);
            verify(findChild(panel, "sideSheetClose").activeFocus);
            state.hide(); settled(state, hidden);
            compare(scene.dismissed, 0);
        }
        function test_modal_data() { return [{tag:"light",rtl:false},{tag:"dark",rtl:true}]; }
        function test_modal(data) {
            scene.rtl = data.rtl; Theme.setDark(data.rtl);
            opener.forceActiveFocus(Qt.TabFocusReason);
            const sheet = make(modal), state = sheet.sheetState, overlay = scene.Overlay.overlay;
            settled(state, expanded); verify(!state.hasPartiallyExpandedState);
            const panel = findChild(overlay,"sideSheetPanel"), close = findChild(panel,"sideSheetClose");
            const scrim = findChild(overlay,"sheetScrim");
            compare(panel.x, data.rtl ? 0 : 544); compare(panel.y, 0);
            compare(panel.topLeftRadius, data.rtl ? 0 : 16); compare(panel.topRightRadius, data.rtl ? 16 : 0);
            compare(panel.color, Theme.colors.surfaceContainerLow);
            compare(close.colors.contentColor, Theme.colors.onSurfaceVariant);
            verify(close.activeFocus); verify(!findChild(panel,"sideSheetEdge").visible);
            compare(scrim.width,scene.width); fuzzyCompare(scrim.color.a,0.32,0.01);
            keyClick(Qt.Key_Backtab,Qt.ShiftModifier); verify(findChild(panel,"apply").activeFocus);
            keyClick(Qt.Key_Tab); verify(close.activeFocus);
            sheet.properties.shouldDismissOnClickOutside = false;
            sheet.properties.shouldDismissOnBackPress = false;
            mouseClick(opener); keyClick(Qt.Key_Escape); compare(scene.clicks,0); compare(state.targetValue,expanded);
            sheet.detached = true; compare(panel.x,data.rtl ? 16 : 528); compare(panel.y,16);
            compare(panel.bottomRightRadius,16); compare(panel.bottomLeftRadius,16);
            sheet.properties.shouldDismissOnClickOutside = true;
            mouseClick(opener); settled(state, hidden); compare(scene.clicks,0); compare(scene.dismissed,1);
            verify(opener.activeFocus && !scrim.visible);
            state.show(); settled(state,expanded); verify(close.activeFocus);
            keyClick(Qt.Key_Return); settled(state,hidden); compare(scene.dismissed,2);
        }
    }
}
