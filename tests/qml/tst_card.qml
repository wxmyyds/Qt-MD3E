import QtQuick
import QtTest
import MD3E.Components as M
import MD3E.Theme
import MD3E.Color

Item {
    id: scene
    width: 500
    height: 360
    M.Button { id: before; text: "Before" }
    Component {
        id: factory
        M.Card {
            id: sample
            x: 90; y: 90
            Accessible.name: "Travel"
            property int clicks: 0
            onClicked: ++clicks
            Item {
                implicitWidth: 180
                implicitHeight: 92
                M.Button {
                    objectName: "childButton"
                    text: "Save"
                    visible: !sample.clickable
                    checkable: true
                }
            }
        }
    }
    TestCase {
        name: "Card"
        when: windowShown
        property var card
        function part(name) { return findChild(card, name); }
        function init() {
            mouseMove(scene, 8, 280);
            card = createTemporaryObject(factory, scene);
            verify(card !== null);
        }
        function cleanup() { Theme.reset(); }
        function test_container() {
            compare(card.variant, "filled");
            compare(card.radius, 12);
            compare(card.padding, 16);
            compare(card.width, 212);
            compare(card.height, 124);
            compare(card.content.x, 16);
            card.width = 275;
            compare(card.content.width, 243);
            card.padding = 0;
            compare(card.content.width, 275);
            mouseMove(card, 150, 75);
            mouseClick(card, 150, 75);
            verify(!card.hovered && !part("cardRipple").active);
            compare(card.clicks, 0);
            const child = part("childButton");
            before.forceActiveFocus(Qt.TabFocusReason);
            keyClick(Qt.Key_Tab);
            tryVerify(() => child.visualFocus);
            keyClick(Qt.Key_Space);
            verify(child.checked);
            mouseClick(child);
            verify(!child.checked);
            compare(card.clicks, 0);
        }
        function test_action() {
            card.clickable = true;
            const action = part("cardAction");
            compare(action.Accessible.name, "Travel");
            compare(action.Accessible.role, Accessible.Button);
            before.forceActiveFocus(Qt.TabFocusReason);
            keyClick(Qt.Key_Tab);
            tryVerify(() => card.visualFocus);
            verify(part("cardFocus").visible);
            compare(part("cardFocus").x, -5);
            compare(part("cardState").activeOpacity, 0.10);
            keyClick(Qt.Key_Space);
            keyClick(Qt.Key_Enter);
            keyClick(Qt.Key_Return);
            compare(card.clicks, 3);
            mousePress(card, 42, 28);
            verify(card.pressed && part("cardRipple").active);
            mouseRelease(card, 42, 28);
            compare(card.clicks, 4);
            touchEvent(card).press(0, card, 35, 25).commit();
            touchEvent(card).release(0, card, 35, 25).commit();
            tryCompare(card, "clicks", 5);
            card.clickable = false;
            verify(!part("cardRipple").active && !card.visualFocus);
            before.forceActiveFocus(Qt.TabFocusReason);
            keyClick(Qt.Key_Tab);
            tryVerify(() => part("childButton").visualFocus);
        }
        function test_variants_data() {
            const data = [];
            for (const dark of [true, false]) {
                for (const variant of ["filled", "elevated", "outlined"])
                    data.push({tag: variant + dark, dark, variant});
            }
            return data;
        }
        function test_variants(data) {
            Theme.setDark(data.dark);
            card.variant = data.variant;
            card.clickable = true;
            const raised = data.variant === "elevated";
            const outlined = data.variant === "outlined";
            const surface = part("cardSurface");
            const state = part("cardState");
            const shadow = part("cardShadow");
            compare(surface.color, raised ? Theme.colors.surfaceContainerLow
                : outlined ? Theme.colors.surface : Theme.colors.surfaceContainerHighest);
            compare(surface.border.width, outlined ? 1 : 0);
            compare(surface.border.color, Theme.colors.outlineVariant);
            compare(shadow.targetElevation, raised ? 1 : 0);
            mouseMove(card, 50, 30);
            tryCompare(state, "activeOpacity", 0.08);
            compare(shadow.targetElevation, raised ? 3 : 1);
            verify(!part("cardFocus").visible);
            mousePress(card, 50, 30);
            compare(shadow.targetElevation, raised ? 1 : 0);
            card.dragged = true;
            compare(state.activeOpacity, 0.16);
            compare(shadow.targetElevation, raised ? 8 : 6);
            verify(!part("cardRipple").active);
            mouseRelease(card, 50, 30);
            card.dragged = false;
            compare(card.clicks, 0);
            card.enabled = false;
            mouseClick(card);
            compare(card.clicks, 0);
            compare(state.activeState, "none");
            compare(shadow.targetElevation, raised ? 1 : 0);
            compare(surface.color, card.disabledContainerColor);
            compare(surface.color, raised || outlined ? Theme.colors.surface
                : ColorScheme.mix(Theme.colors.surfaceContainerHighest, Theme.colors.surface, 0.38));
            if (outlined)
                fuzzyCompare(surface.border.color.a, 0.12, 0.001);
        }
        function test_disabledFilledOverrides() {
            card.enabled = false;
            card.containerColor = "#102030";
            const surface = part("cardSurface");
            compare(surface.color, ColorScheme.mix(card.containerColor, Theme.colors.surface, 0.38));
            card.disabledContainerColor = "#123abc";
            compare(surface.color, "#123abc");
            card.enabled = true;
            compare(surface.color, "#102030");
        }
        function test_parameters() {
            card.clickable = true;
            card.padding = 0;
            card.content.implicitWidth = 12;
            card.content.implicitHeight = 18;
            compare(card.width, 48);
            compare(card.height, 48);
            card.radius = 50;
            compare(part("cardSurface").radius, 24);
            card.containerColor = "#102030";
            compare(part("cardSurface").color, "#102030");
            card.variant = "unknown";
            verify(!card.valid && !card.visible);
            card.variant = "outlined";
            card.Accessible.name = " ";
            verify(!card.valid && !card.visible);
            card.clickable = false;
            verify(card.valid && card.visible);
        }
    }
}
