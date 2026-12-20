import QtQuick
import QtTest
import MD3E.Components
import MD3E.Theme

Item {
    id: scene
    width: 520
    height: 420

    Component {
        id: example
        Button {
            id: trigger
            x: 215
            y: 150
            text: "Details"
            property bool expanded: false
            property alias tip: tip
            onClicked: expanded = !expanded
            Tooltip {
                id: tip
                target: trigger
                variant: "rich"
                persistent: true
                requested: trigger.expanded
                onClosed: trigger.expanded = false
                headline: "Editing tools"
                supportingText: "Choose an action to learn how formatting works."
                action1Text: "Learn more"
                action2Text: "Dismiss"
            }
        }
    }
    Component {
        id: label
        Item {
            id: anchor
            x: 240
            y: 80
            width: 40
            height: 40
            property bool active: false
            property alias tip: tip
            Tooltip {
                id: tip
                target: anchor
                text: "Format"
                showDelay: 30
                dismissDelay: 100
                requested: anchor.active
            }
        }
    }

    TestCase {
        name: "Tooltip"
        when: windowShown

        function init() {
            mouseMove(scene, 510, 410);
            scene.forceActiveFocus();
        }

        function cleanup() { Theme.reset(); }

        function test_plain() {
            const anchor = createTemporaryObject(label, scene);
            const tip = anchor.tip;
            verify(tip.valid);
            compare(tip.contentItem.Accessible.role, Accessible.ToolTip);
            compare(tip.contentItem.Accessible.name, "Format");
            anchor.active = true;
            verify(!tip.visible);
            tryCompare(tip, "visible", true);
            compare(tip.height, 24);
            compare(tip.background.radius, 4);
            verify(!findChild(tip.background, "tooltipShadow").visible);
            tip.text = "I";
            tryCompare(tip, "width", 40);
            compare(tip.y, -tip.height - 4);
            fuzzyCompare(tip.x + tip.width / 2, anchor.width / 2, 0.5);
            for (const dark of [false, true]) {
                Theme.setDark(dark);
                compare(tip.background.color, Theme.colors.inverseSurface);
                compare(tip.contentItem.item.color, Theme.colors.inverseOnSurface);
            }
            anchor.active = false;
            verify(tip.visible);
            anchor.active = true;
            wait(140);
            verify(tip.visible);
            anchor.active = false;
            tryCompare(tip, "visible", false);
        }

        function test_windowEdges() {
            const anchor = createTemporaryObject(label, scene, {x: 0, y: 0});
            const tip = anchor.tip;
            tip.text = "A long tooltip label ".repeat(6);
            anchor.active = true;
            tryCompare(tip, "visible", true);
            compare(tip.width, Appearance.tooltip.maximumWidth);
            compare(tip.y, anchor.height + 4);
            tryVerify(() => tip.background.mapToItem(scene, 0, 0).x >= 8);
            anchor.visible = false;
            verify(!tip.visible);
            anchor.x = scene.width - anchor.width;
            anchor.y = scene.height - anchor.height;
            tip.placement = "below";
            anchor.visible = true;
            tryCompare(tip, "visible", true);
            compare(tip.y, -tip.height - 4);
            tryVerify(() => tip.background.mapToItem(scene, tip.width, 0).x <= scene.width - 8);
        }

        function test_richActions() {
            const trigger = createTemporaryObject(example, scene);
            const tip = trigger.tip;
            mouseClick(trigger);
            tryCompare(tip, "visible", true);
            compare(tip.contentItem.Accessible.role, Accessible.ToolTip);
            compare(tip.contentItem.Accessible.name, tip.headline);
            compare(tip.contentItem.Accessible.description, tip.supportingText);
            compare(tip.background.color, Theme.colors.surfaceContainer);
            compare(tip.y, trigger.height + tip.gap);
            const first = findChild(tip.contentItem, "tooltipAction1");
            const last = findChild(tip.contentItem, "tooltipAction2");
            const headline = findChild(tip.contentItem, "tooltipHeadline");
            const support = findChild(tip.contentItem, "tooltipSupportingText");
            tryCompare(findChild(tip.background, "tooltipShadow"), "elevation", 3);
            tryVerify(() => support.y - headline.y - headline.height === 4);
            compare(first.parent.y - support.y - support.height, 12);
            compare(first.mapToItem(support, first.leftPadding, 0).x, 0);
            verify(first.height >= 48);
            compare(first.Accessible.name, tip.action1Text);
            compare(last.Accessible.name, tip.action2Text);
            let count = 0;
            tip.action1Triggered.connect(() => ++count);
            tip.action2Triggered.connect(() => ++count);
            mouseClick(first);
            compare(count, 1);
            verify(!tip.visible && !trigger.expanded);
            mouseClick(trigger);
            tryCompare(tip, "visible", true);
            mouseClick(last);
            compare(count, 2);
            verify(!tip.visible && !trigger.expanded);
            tip.headline = "";
            tip.action1Text = "";
            tip.action2Text = "";
            mouseClick(trigger);
            verify(tip.visible && !first.visible && !last.visible);
            compare(tip.contentItem.Accessible.name, tip.supportingText);
            mouseClick(scene, 510, 410);
            verify(!tip.visible);
        }

        function test_keyboard() {
            const trigger = createTemporaryObject(example, scene);
            const next = createTemporaryObject(example, scene, {x: 360});
            const tip = trigger.tip;
            const first = findChild(tip.contentItem, "tooltipAction1");
            const last = findChild(tip.contentItem, "tooltipAction2");
            trigger.forceActiveFocus(Qt.TabFocusReason);
            keyClick(Qt.Key_Return);
            verify(tip.visible && trigger.activeFocus);
            keyClick(Qt.Key_Tab);
            tryCompare(first, "activeFocus", true);
            keyClick(Qt.Key_Tab);
            verify(last.activeFocus);
            keyClick(Qt.Key_Backtab);
            verify(first.activeFocus);
            keyClick(Qt.Key_Tab);
            keyClick(Qt.Key_Tab);
            verify(!tip.visible && next.activeFocus);
            trigger.forceActiveFocus(Qt.TabFocusReason);
            keyClick(Qt.Key_Space);
            keyClick(Qt.Key_Tab);
            keyClick(Qt.Key_Enter);
            verify(!tip.visible && trigger.activeFocus);
            keyClick(Qt.Key_Space);
            verify(tip.visible);
            keyClick(Qt.Key_Escape);
            verify(!tip.visible);
        }

        function test_onlyOnePerWindow() {
            const a = createTemporaryObject(label, scene);
            const b = createTemporaryObject(label, scene, {x: 380});
            a.active = true;
            tryCompare(a.tip, "visible", true);
            b.active = true;
            tryCompare(b.tip, "visible", true);
            verify(!a.tip.visible);
            keyClick(Qt.Key_Escape);
            verify(!b.tip.visible);
            wait(100);
            verify(!a.tip.visible && !b.tip.visible);
        }

        function test_invalidConfiguration() {
            const anchor = createTemporaryObject(label, scene);
            const tip = anchor.tip;
            anchor.active = true;
            anchor.enabled = false;
            wait(100);
            verify(!tip.visible);
            tip.text = " ";
            anchor.enabled = true;
            verify(!tip.valid);
            tip.text = "Valid";
            tryCompare(tip, "visible", true);
            tip.variant = "unknown";
            verify(!tip.valid && !tip.visible);
            tip.variant = "rich";
            verify(!tip.valid);
            tip.supportingText = "Valid";
            tryCompare(tip, "visible", true);
            anchor.enabled = false;
            verify(!tip.visible);
        }
    }
}
