pragma ComponentBehavior: Bound
import QtQuick
import QtTest
import "../support"
import MD3E.Components as M
import MD3E.Icons
import MD3E.Theme

Item {
    id: scene
    width: 520
    height: 420

    Component {
        id: plainBoxFactory
        M.TooltipBox {
            id: pBox
            x: 240; y: 120
            state: M.TooltipState { id: pState }
            tooltip: M.PlainTooltip {
                id: pTip
                objectName: "plainTip"
                Component.onCompleted: ++pBox.tipCreations
                caretEnabled: pBox.withCaret
                Text { objectName: "plainTipText"; text: pBox.tipText }
            }
            property int tipCreations: 0
            property string tipText: "Format"
            property bool withCaret: false
            M.IconButton {
                objectName: "plainAnchor"
                Accessible.name: "Format"
                onClick: () => {}
                MaterialSymbol { text: "format_bold" }
            }
        }
    }

    Component {
        id: richBoxFactory
        M.TooltipBox {
            id: rBox
            x: 180; y: 200
            hasAction: true
            state: M.TooltipState { isPersistent: true }
            tooltip: M.RichTooltip {
                objectName: "richTip"
                caretEnabled: true
                title: Text { objectName: "richTitle"; text: "Editing tools" }
                text: Text { objectName: "richBody"; text: "Choose an action to learn how formatting works." }
                action: M.TextButton {
                    objectName: "richActionBtn"
                    onClick: () => { ++rBox.actions; rBox.state.dismiss(); }
                    Text { text: "Learn more" }
                }
            }
            property int actions: 0
            M.Button {
                objectName: "richAnchor"
                onClick: () => rBox.state.show()
                Text { text: "Details" }
            }
        }
    }

    WindowCapture { id: capture }

    TestCase {
        name: "Tooltip"
        when: windowShown
        readonly property var win: scene.Window.window

        function init() {
            mouseMove(scene, 510, 410);
            scene.forceActiveFocus();
        }
        function cleanup() { Theme.reset(); }
        function get(name) {
            const o = findChild(win.contentItem, name);
            verify(!!o, name);
            return o;
        }

        function test_plainTooltip_data() { return [{ tag: "light" }, { tag: "dark" }]; }
        function test_plainTooltip(data) {
            Theme.setThemeMode(data.tag);
            const box = createTemporaryObject(plainBoxFactory, scene);
            verify(!box.state.isVisible);
            box.state.show();
            const tip = get("plainTip");
            const surf = get("plainTooltipSurface");
            const txt = get("plainTipText");
            compare(tip.Accessible.role, Accessible.ToolTip);
            verify(surf.height >= 24);
            compare(surf.radius, 4);
            compare(surf.color, Theme.colors.inverseSurface);
            compare(txt.color, Theme.colors.inverseOnSurface);

            box.tipText = "A long tooltip with multiple words that should wrap as the width changes.";
            tip.maxWidth = 160;
            tryVerify(() => txt.lineCount > 1 && surf.width <= 160);
            box.tipText = "I";
            tryVerify(() => txt.lineCount === 1 && surf.width === 40);

            // Positioned above anchor (y = 120 - height - 4)
            const popup = get("tooltipBoxPopup");
            compare(popup.width, tip.width);
            compare(popup.height, tip.height);
            tryVerify(() => tip.mapToItem(scene, 0, tip.height).y === box.y - 4);

            // Flip below when anchor is near top edge
            box.y = 8;
            box.withCaret = true;
            tryVerify(() => popup.placedBelow);
            compare(tip._caretAtTop, true);
            tryVerify(() => tip.mapToItem(scene, 0, 0).y === box.y + box.height + 4);
            box.state.dismiss();
            verify(!popup.visible);
        }

        function test_firstShow_data() { return test_plainTooltip_data(); }
        function test_firstShow(data) {
            Theme.setThemeMode(data.tag);
            const box = createTemporaryObject(plainBoxFactory, scene, { x: 96, y: 8, withCaret: true, visible: false });
            compare(box.tipCreations, 0);
            box.state.show();
            compare(box.tipCreations, 0);
            const before = grabImage(capture);
            box.visible = true;
            compare(box.tipCreations, 1);
            const tip = get("plainTip"), surface = get("plainTooltipSurface");
            verify(tip._caretAtTop);
            compare(tip.mapToItem(scene, 0, 0).y, box.y + box.height + box.spacingBetweenTooltipAndAnchor);
            const p = capture.point(before, surface, 4, surface.height / 2, Math.floor);
            compare(grabImage(capture).pixel(p.x, p.y), Theme.colors.inverseSurface);

            tip.maxWidth = 128;
            box.state.dismiss();
            compare(grabImage(capture).pixel(p.x, p.y), before.pixel(p.x, p.y));
            box.tipText = "Updated while closed";
            box.state.show();
            compare(box.tipCreations, 1);
            verify(get("plainTip") === tip);
            compare(tip.maxWidth, 128);
            compare(get("plainTipText").text, box.tipText);
        }

        Component { id: replacementState; M.TooltipState {} }
        function test_replaceStateDuringHoverDelay() {
            const box = createTemporaryObject(plainBoxFactory, scene);
            mouseMove(findChild(box, "plainAnchor"), 16, 16);
            const next = createTemporaryObject(replacementState, scene);
            box.state = next;
            wait(Appearance.tooltip.showDelay + 100);
            verify(!next.isVisible);
        }

        function test_pendingHoverCancelled() {
            const box = createTemporaryObject(plainBoxFactory, scene);
            const anchor = findChild(box, "plainAnchor");
            mouseMove(anchor, 16, 16);
            box.enabled = false;
            wait(Appearance.tooltip.showDelay + 100);
            verify(!box.state.isVisible);
            mouseMove(scene, 4, 4);
            box.enabled = true;
            box.state.show();
            mouseMove(anchor, 16, 16);
            keyClick(Qt.Key_Escape);
            verify(!box.state.isVisible);
            wait(Appearance.tooltip.showDelay + 100);
            verify(!box.state.isVisible);
        }

        function test_keyboardAndHoverTrigger() {
            const box = createTemporaryObject(plainBoxFactory, scene);
            const anchor = findChild(box, "plainAnchor");
            compare(box.tipCreations, 0);
            mouseMove(anchor, 16, 16);
            tryVerify(() => box.state.isVisible);
            compare(box.tipCreations, 1);
            mouseMove(scene, 4, 4);
            tryVerify(() => !box.state.isVisible);
            anchor.forceActiveFocus(Qt.TabFocusReason);
            anchor.focusReason = Qt.TabFocusReason;
            tryVerify(() => box.state.isVisible);
            compare(box.tipCreations, 1);
            scene.forceActiveFocus();
            tryVerify(() => !box.state.isVisible);
        }

        function test_richTooltipPersistentAndAction() {
            const box = createTemporaryObject(richBoxFactory, scene);
            mouseClick(findChild(box, "richAnchor"));
            tryVerify(() => box.state.isVisible);
            const surf = get("richTooltipSurface");
            compare(surf.radius, 12);
            compare(surf.color, Theme.colors.surfaceContainer);
            compare(get("richTitle").color, Theme.colors.onSurfaceVariant);
            compare(get("richBody").color, Theme.colors.onSurfaceVariant);
            const act = get("richActionBtn");
            compare(act._resolvedContentColor, Theme.colors.primary);
            mouseClick(act);
            compare(box.actions, 1);
            tryVerify(() => !box.state.isVisible);
        }
    }
}
