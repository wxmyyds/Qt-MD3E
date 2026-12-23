pragma ComponentBehavior: Bound
import QtQuick
import QtTest
import MD3E.Components as M
import MD3E.Theme

Rectangle {
    id: scene
    width: 640; height: 420
    color: Theme.colors.surface
    Component {
        id: filled
        M.TextField {
            id: field
            x: 16; y: 16
            property bool rtl: false
            LayoutMirroring.enabled: rtl
            state: QtObject { property string text: "" }
            label: Text { text: "Name" }
            placeholder: Text { text: "Enter name" }
            supportingText: Text { text: field.isError ? "Required" : "Optional" }
            property int submissions: 0
            onKeyboardAction: ++submissions
            interactionSource: QtObject {
                property bool focused
                property bool hovered
                property bool pressed
            }
        }
    }
    Component {
        id: outlined
        M.OutlinedTextField {
            x: 320; y: 16
            state: QtObject { property string text: "" }
            label: Text { text: "Cost" }
            prefix: Text { text: "$" }
            suffix: Text { text: "USD" }
            lineLimits: M.TextFieldLineLimits.SingleLine
        }
    }
    Component { id: mark; Text { objectName: "fieldMark"; text: "!" } }
    Component { id: action; M.IconButton { text: "Action"; iconName: "close"; variant: "standard" } }
    Component { id: note; Text { text: "Details about this field. ".repeat(12) } }
    TestCase {
        name: "TextFields"
        when: windowShown
        function make(factory, props = {}) {
            const item = createTemporaryObject(factory, scene, props);
            verify(!!item);
            return item;
        }
        function get(field, name) {
            const item = findChild(field, "field" + name);
            verify(!!item, name);
            return item;
        }
        function init() { mouseMove(scene, 4, 4); }
        function cleanup() { Theme.reset(); }
        function test_appearance_data() { return [{tag: "light"}, {tag: "dark"}]; }
        function test_appearance(data) {
            Theme.setThemeMode(data.tag);
            const a = make(filled), b = make(outlined);
            compare(a.width, 280);
            compare(a.height, 74);
            compare(b.height, 56);
            compare(a.shape, 12);
            compare(get(a, "Helper").y, 58);
            compare(get(a, "Helper").item.font.pixelSize, 11);
            compare(get(a, "Editor").font.pixelSize, 16);
            compare(get(a, "Label").x, 16);
            compare(get(b, "Outline").border.width, 1);
            compare(get(b, "Outline").border.color.toString(), Theme.colors.outlineVariant.toString());
            compare(get(b, "Container").color.a, 0);
            wait(200);
            const image = grabImage(scene);
            compare(image.pixel(a.x + 150, a.y + 52).toString(), Theme.colors.surfaceContainer.toString());
            compare(image.pixel(b.x + 150, b.y + 52).toString(), Theme.colors.surface.toString());
            for (const f of [a, b]) {
                mouseMove(f, 80, 28);
                tryCompare(get(f, "State"), "activeState", "hovered");
                wait(220);
                const x = f.x + 150, y = f.y + 44;
                verify(grabImage(scene).pixel(x, y).toString() !== image.pixel(x, y).toString());
                mouseClick(f, 80, 28);
                compare(get(f, "State").activeState, "none");
                compare(get(f, "Caret").width, 1);
                tryCompare(get(f, "Label"), "progress", 1);
                compare(get(f, "Label").item.font.pixelSize, 11);
                compare(get(f, "Label").scale, 1);
                compare(grabImage(scene).pixel(x, y).toString(), image.pixel(x, y).toString());
            }
            a.trailingIcon = b.trailingIcon = mark;
            a.isError = b.isError = true;
            tryCompare(get(a, "Container"), "color", Theme.colors.errorContainer);
            tryCompare(get(b, "Outline").border, "color", Theme.colors.error);
            compare(get(a, "Editor").Accessible.name, "Name");
            compare(get(a, "Editor").Accessible.description, "Required");
            compare(get(a, "Helper").Accessible.role, Accessible.AlertMessage);
            for (const [field, expected] of [[a, Theme.colors.onErrorContainer], [b, Theme.colors.error]]) {
                tryCompare(get(field, "Label").item, "color", expected);
                tryCompare(get(field, "Mark"), "color", expected);
            }
            compare(get(a, "Helper").item.color.toString(), Theme.colors.error.toString());
            compare(get(a, "Editor").color.toString(), Theme.colors.onSurface.toString());
            a.enabled = false;
            tryVerify(() => Math.abs(get(a, "Container").color.a - 0.1) < 0.005);
            fuzzyCompare(get(a, "Editor").color.a, 0.38, 0.005);
            a.isError = false;
            a.enabled = true;
            tryCompare(get(a, "Container"), "color", Theme.colors.surfaceContainer);
        }
        function test_edit_data() { return [{tag: "single", single: true}, {tag: "multi", single: false}]; }
        function test_edit(data) {
            const f = make(filled, {lineLimits: data.single ? M.TextFieldLineLimits.SingleLine : M.TextFieldLineLimits.Default});
            const e = get(f, "Editor");
            mouseClick(f, 80, 14);
            verify(e.activeFocus);
            keyClick(Qt.Key_A); keyClick(Qt.Key_B);
            compare(f.state.text, "ab");
            e.selectAll(); keyClick(Qt.Key_X);
            compare(f.state.text, "x");
            e.undo(); compare(f.state.text, "ab");
            f.state.text = "测试";
            compare(e.text, "测试");
            e.cursorPosition = e.length;
            keyClick(Qt.Key_Return);
            compare(f.submissions, data.single ? 1 : 0);
            compare(f.state.text, data.single ? "测试" : "测试\n");
            f.readOnly = true;
            keyClick(Qt.Key_B);
            e.selectAll(); compare(e.selectedText, f.state.text);
            f.readOnly = false;
            f.enabled = false;
            mouseClick(f, 20, 20); keyClick(Qt.Key_C);
            verify(!f.interactionSource.focused && !f.interactionSource.pressed);
            f.enabled = true;
            mouseClick(e); e.selectAll(); keyClick(Qt.Key_D);
            compare(f.state.text, "d");
            f.state.text = "";
            compare(e.text, "");
        }
        function test_focus_data() { return test_edit_data(); }
        function test_focus(data) {
            const f = make(filled, {lineLimits: data.single ? M.TextFieldLineLimits.SingleLine : M.TextFieldLineLimits.Default});
            const editor = get(f, "Editor"), ring = get(f, "Focus"), source = f.interactionSource;
            mouseMove(f, 20, 20);
            tryVerify(() => source.hovered);
            compare(get(f, "State").activeState, "hovered");
            editor.forceActiveFocus(Qt.TabFocusReason);
            verify(ring.visible && source.focused);
            compare(ring.x, 3); compare(ring.border.width, 3);
            mousePress(f, 42, 34);
            verify(source.pressed && !ring.visible);
            mouseRelease(f, 42, 34);
            verify(!source.pressed && !ring.visible && source.focused);
            editor.forceActiveFocus(Qt.BacktabFocusReason);
            const touch = touchEvent(f);
            touch.press(0, f, 50, 36).commit();
            touch.release(0, f, 50, 36).commit();
            tryVerify(() => !ring.visible && source.focused);
        }
        function test_order() {
            const f = make(filled, {leadingIcon: action, trailingIcon: action});
            const editor = get(f, "Editor");
            const first = editor.nextItemInFocusChain(false), last = editor.nextItemInFocusChain(true);
            verify(first instanceof M.IconButton && last instanceof M.IconButton && first !== last);
            first.forceActiveFocus(Qt.TabFocusReason);
            keyClick(Qt.Key_Tab); verify(editor.activeFocus);
            keyClick(Qt.Key_Tab); verify(last.activeFocus && !get(f, "Focus").visible);
        }
        function test_motion() {
            const f = make(filled), other = make(outlined), label = get(f, "Label"), hint = get(f, "Hint");
            compare(label.progress, 0); compare(hint.opacity, 0);
            compare(label.item.font.pixelSize, 16);
            compare(label.y + label.height / 2, 28);
            mouseClick(f, 30, 25);
            compare(f._rowOpacity, 0);
            compare(hint.opacity, 0);
            wait(32);
            verify(label.progress > 0 && label.progress < 1);
            verify(hint.reveal > 0 && hint.reveal < 1);
            verify(hint.opacity <= f._rowOpacity);
            mouseClick(other); wait(25); mouseClick(f, 30, 30);
            tryCompare(label, "progress", 1);
            tryCompare(hint, "opacity", 1);
            compare(label.y + label.height / 2, 16);
            compare(f._rowOpacity, 1);
            compare(label.item.font.pixelSize, 11);
            keyClick(Qt.Key_A); compare(hint.opacity, 0);
            mouseClick(other); compare(label.progress, 1);
            f.state.text = "";
            tryCompare(label, "progress", 0);
            f.labelPosition = M.TextFieldLabelPosition.inside(true);
            tryCompare(label, "progress", 1);
            f.labelPosition = M.TextFieldLabelPosition.above(Qt.AlignHCenter);
            compare(get(f, "Box").y, 18);
            fuzzyCompare(label.x + label.width * label.scale / 2, f.width / 2, 0.01);
            f.supportingText = note;
            tryVerify(() => get(f, "Helper").height > 16);
        }
        function test_switchEditor() {
            const f = make(filled);
            f.state.text = "ab";
            const editor = get(f, "Editor");
            editor.forceActiveFocus(Qt.TabFocusReason);
            editor.cursorPosition = 1;
            f.lineLimits = M.TextFieldLineLimits.SingleLine;
            verify(f._focused && get(f, "Focus").visible);
            keyClick(Qt.Key_X);
            compare(f.state.text, "axb");
            f.lineLimits = M.TextFieldLineLimits.Default;
            verify(f._focused && get(f, "Focus").visible);
            keyClick(Qt.Key_Y);
            compare(f.state.text, "axyb");
            mouseClick(f, 80, 36);
            f.lineLimits = M.TextFieldLineLimits.SingleLine;
            verify(f._focused && !get(f, "Focus").visible);
        }
        function test_reduceVisibleLines() {
            const f = make(filled);
            const e = get(f, "Editor"), view = get(f, "Viewport");
            f.state.text = "One\nTwo\nThree\nFour\nFive";
            e.forceActiveFocus(Qt.TabFocusReason);
            e.cursorPosition = e.length;
            tryCompare(view, "height", e.contentHeight);
            f.lineLimits = M.TextFieldLineLimits.multiLine(1, 2);
            tryVerify(() => view.contentY > 0 && e.cursorRectangle.y + e.cursorRectangle.height <= view.contentY + view.height + 0.01, 500);
            f.lineLimits = M.TextFieldLineLimits.Default;
            tryCompare(view, "contentY", 0);
        }
        function test_scroll() {
            const f = make(filled, {lineLimits: M.TextFieldLineLimits.multiLine(2, 4)});
            const e = get(f, "Editor"), view = get(f, "Viewport");
            const initial = view.height;
            mouseClick(e);
            for (const word of ["Line", "中文"]) {
                f.state.text = Array(4).fill(word).join("\n");
                tryCompare(e, "lineCount", 4);
                tryCompare(view, "height", e.implicitHeight);
                const four = view.height;
                const step = e.positionToRectangle(word.length + 1).y - e.positionToRectangle(0).y;
                fuzzyCompare(four, step * 4, 1);
                fuzzyCompare(get(f, "Box").height, 32 + Math.max(24, step) + step * 3, 1);
                f.state.text += "\n" + word + "\n" + word;
                e.cursorPosition = e.length;
                tryCompare(view, "height", four);
                tryVerify(() => view.contentY > 0 && e.cursorRectangle.y + e.cursorRectangle.height <= view.contentY + view.height);
                e.cursorPosition = 0;
                tryCompare(view, "contentY", 0);
            }
            f.state.text = "";
            tryCompare(view, "height", initial);
            f.state.text = "More text ".repeat(30);
            tryVerify(() => e.lineCount > 4 && view.height < e.implicitHeight);
            f.lineLimits = M.TextFieldLineLimits.Default;
            tryCompare(view, "height", e.implicitHeight);
        }
        function test_rtl_data() { return test_edit_data(); }
        function test_rtl(data) {
            const f = make(filled, {lineLimits: data.single ? M.TextFieldLineLimits.SingleLine : M.TextFieldLineLimits.Default});
            const e = get(f, "Editor");
            f.state.text = "123";
            e.cursorPosition = e.length;
            verify(e.cursorRectangle.x < e.width / 2);
            f.rtl = true;
            tryVerify(() => e.cursorRectangle.x > e.width / 2 && e.cursorRectangle.x < e.width);
            f.rtl = false;
            tryVerify(() => e.cursorRectangle.x < e.width / 2);
        }
        function test_defaults() {
            const f = make(outlined);
            const colors = M.OutlinedTextFieldDefaults.tonalColors({errorTextColor: "red"});
            const copy = colors.copy({unfocusedTextColor: "blue"});
            compare(copy.errorTextColor.toString(), "#ff0000");
            compare(copy.unfocusedIndicatorColor, Theme.colors.outlineVariant);
            f.colors = copy;
            tryCompare(get(f, "Editor"), "color", Qt.color("blue"));
            f.contentPadding = M.OutlinedTextFieldDefaults.contentPaddingWithLabel(20, 12, 20, 12);
            compare(f.height, 64);
            compare(get(f, "Label").x, 20);
            let caught = false;
            try { M.TextFieldLineLimits.multiLine(4, 1); } catch (e) { caught = e instanceof RangeError; }
            verify(caught);
        }
    }
}
