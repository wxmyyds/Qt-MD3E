pragma ComponentBehavior: Bound
import QtQuick
import QtTest
import "../support"
import MD3E.Components as M
import MD3E.Icons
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
            // Keep both fields in the captured region at high device pixel ratios.
            x: 16; y: 112
            state: QtObject { property string text: "" }
            label: Text { text: "Cost" }
            prefix: Text { text: "$" }
            suffix: Text { text: "USD" }
            lineLimits: M.TextFieldLineLimits.SingleLine
        }
    }
    Component {
        id: fieldSpec
        QtObject {
            property bool above: true
            property int topStart: 9
            property int start: 23
            property color backgroundColor: "red"
        }
    }
    Component { id: model; QtObject { property string text: "x" } }
    Component { id: mark; Text { objectName: "fieldMark"; text: "!" } }
    Component { id: action; M.IconButton { Accessible.name: "Action"; onClick: () => {}; MaterialSymbol { text: "close" } } }
    Component { id: note; Text { text: "Details about this field. ".repeat(12) } }
    WindowCapture { id: capture }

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
            compare(a.height, 76);
            compare(b.height, 64);
            compare(get(b, "Box").y, 8);
            compare(get(b, "Box").height, 56);
            compare(a.shape.topStart, 4);
            compare(a.shape.bottomStart, 0);
            compare(b.shape, 4);
            compare(get(a, "Helper").y, 60);
            compare(get(a, "Helper").item.font.pixelSize, 12);
            compare(get(a, "Editor").font.pixelSize, 16);
            compare(get(a, "Label").x, 16);
            compare(get(a, "Indicator").height, 1);
            compare(get(a, "Indicator").color.toString(), Theme.colors.onSurfaceVariant.toString());
            compare(get(b, "Outline").strokeColor.toString(), Theme.colors.outline.toString());
            compare(get(b, "Container").color.a, 0);
            wait(200);
            const image = grabImage(capture);
            compare(capture.pixel(image, a, 150, 40, Math.floor), Theme.colors.surfaceContainerHighest);
            compare(capture.pixel(image, b, 150, 40, Math.floor), Theme.colors.surface);

            // Filled hover uses StateLayer; Outlined hover changes strokeColor
            mouseMove(a, 80, 28);
            tryCompare(get(a, "State"), "activeState", "hovered");
            wait(220);
            verify(!Qt.colorEqual(capture.pixel(grabImage(capture), a, 150, 40, Math.floor), capture.pixel(image, a, 150, 40, Math.floor)));
            mouseClick(a, 80, 28);
            compare(get(a, "State").activeState, "none");
            compare(get(a, "Caret").width, 2);
            tryCompare(get(a, "Label"), "progress", 1);
            tryCompare(get(a, "Indicator"), "height", 2);
            tryCompare(get(a, "Indicator"), "color", Theme.colors.primary);
            tryCompare(get(a, "Label").item, "color", Theme.colors.primary);
            compare(get(a, "Label").item.font.pixelSize, 12);
            compare(get(a, "Label").scale, 1);

            mouseMove(b, 80, 28);
            tryCompare(get(b, "Outline"), "strokeColor", Theme.colors.onSurface);
            mouseClick(b, 80, 28);
            tryCompare(get(b, "Label"), "progress", 1);
            tryCompare(get(b, "Outline"), "strokeColor", Theme.colors.primary);
            tryCompare(b, "_strokeThickness", 2);
            verify(get(b, "Outline").cutEnd > get(b, "Outline").cutStart);

            // Error state (standard colors: container stays surfaceContainerHighest, error ink/indicator)
            a.trailingIcon = b.trailingIcon = mark;
            a.isError = b.isError = true;
            tryCompare(get(a, "Container"), "color", Theme.colors.surfaceContainerHighest);
            tryCompare(get(a, "Indicator"), "color", Theme.colors.error);
            tryCompare(get(b, "Outline"), "strokeColor", Theme.colors.error);
            compare(get(a, "Editor").Accessible.name, "Name");
            compare(get(a, "Editor").Accessible.description, "Required");
            compare(get(a, "Helper").Accessible.role, Accessible.AlertMessage);
            for (const field of [a, b]) {
                tryCompare(get(field, "Label").item, "color", Theme.colors.error);
                tryCompare(get(field, "Mark"), "color", Theme.colors.error);
            }
            compare(get(a, "Helper").item.color.toString(), Theme.colors.error.toString());
            compare(get(a, "Editor").color.toString(), Theme.colors.onSurface.toString());

            // Unfocused empty error keeps label expanded
            scene.forceActiveFocus();
            tryCompare(get(a, "Label"), "progress", 0);

            a.enabled = false;
            tryVerify(() => Math.abs(get(a, "Container").color.a - 0.04) < 0.005);
            fuzzyCompare(get(a, "Editor").color.a, 0.38, 0.005);
            a.isError = false;
            a.enabled = true;
            tryCompare(get(a, "Container"), "color", Theme.colors.surfaceContainerHighest);
        }
        function test_variantDecoration_data() { return test_appearance_data(); }
        function test_variantDecoration(data) {
            Theme.setThemeMode(data.tag);
            const a = make(filled), b = make(outlined);
            const line = get(a, "Indicator"), border = get(b, "Outline");
            tryVerify(() => !!border.context);
            verify(!findChild(a, "fieldOutline"));
            verify(!findChild(b, "fieldState"));
            verify(!findChild(b, "fieldIndicator"));

            mouseClick(a, 80, 28);
            tryVerify(() => line.height === 2 && Qt.colorEqual(line.color, Theme.colors.primary));
            compare(capture.pixel(grabImage(capture), line, line.width / 2, 1, Math.floor), Theme.colors.primary);

            mouseClick(b, 80, 28);
            b.width = 240;
            tryVerify(() => border.cutProgress === 1 && b._strokeThickness === 2
                && Qt.colorEqual(border.strokeColor, Theme.colors.primary));
            compare(border.width, b.width);
            // The gap beside the floating label must expose the underlying surface.
            const gap = border.cutStart + Appearance.textField.cutoutPadding / 2;
            const image = grabImage(capture);
            compare(capture.pixel(image, border, gap, 0.5, Math.floor), Theme.colors.surface);
            compare(capture.pixel(image, border, border.width - 20, 0.5, Math.floor), Theme.colors.primary);
            verify(!findChild(a, "fieldOutline"));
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
        function test_replaceEqualState() {
            const f = make(filled), editor = get(f, "Editor");
            f.state.text = "previous";
            editor.forceActiveFocus();
            editor.selectAll();
            keyClick(Qt.Key_X);
            compare(f.state.text, "x");
            const next = make(model);
            f.state = next;
            editor.undo();
            compare(next.text, "x");
            compare(editor.text, "x");
        }
        function test_destroyedFieldSpecs() {
            const f = make(filled), spec = make(fieldSpec);
            const box = get(f, "Box"), editor = get(f, "Editor");
            f.labelPosition = spec;
            f.lineLimits = spec;
            f.shape = spec;
            f.contentPadding = spec;
            f.colors.textSelectionColors = spec;
            compare(f.lineLimits, spec);
            compare(box.y, 20);
            compare(get(f, "State").topLeftRadius, 9);
            compare(get(f, "Viewport").x, 23);
            compare(editor.selectionColor, Qt.color("red"));
            spec.destroy();
            tryCompare(f, "labelPosition", null);
            compare(f.lineLimits, null);
            compare(f.shape, null);
            compare(f.contentPadding, null);
            compare(f.colors.textSelectionColors, null);
            compare(box.y, 0);
            compare(get(f, "State").topLeftRadius, 0);
            compare(get(f, "Viewport").x, 0);
            f.width = 277;
            f.enabled = false;
            f.colors.textSelectionColors = { backgroundColor: Qt.color("blue") };
            tryCompare(editor, "selectionColor", Qt.color("blue"));
            f.lineLimits = M.TextFieldLineLimits.SingleLine;
            verify(f._single);
        }
        function test_parentlessState() {
            const f = make(filled);
            function replace() { f.state = model.createObject(null); }
            replace();
            gc(); wait(0);
            verify(!!f.state);
            compare(get(f, "Editor").text, "x");
        }
        function test_hiddenFieldReleasesFocus() {
            const f = make(filled), editor = get(f, "Editor");
            editor.forceActiveFocus();
            verify(f.interactionSource.focused);
            f.visible = false;
            keyClick(Qt.Key_A);
            compare(f.state.text, "");
            verify(!f.interactionSource.focused && !editor.activeFocus);
            f.visible = true;
            editor.forceActiveFocus();
            keyClick(Qt.Key_B);
            compare(f.state.text, "b");
        }
        function test_focus_data() { return test_edit_data(); }
        function test_focus(data) {
            const f = make(filled, {lineLimits: data.single ? M.TextFieldLineLimits.SingleLine : M.TextFieldLineLimits.Default});
            const editor = get(f, "Editor"), ind = get(f, "Indicator"), source = f.interactionSource;
            mouseMove(f, 20, 20);
            tryVerify(() => source.hovered);
            compare(get(f, "State").activeState, "hovered");
            editor.forceActiveFocus(Qt.TabFocusReason);
            verify(source.focused);
            tryCompare(ind, "height", 2);
            tryCompare(ind, "color", Theme.colors.primary);
            mousePress(f, 42, 34);
            verify(source.pressed);
            mouseRelease(f, 42, 34);
            verify(!source.pressed && source.focused);
            editor.forceActiveFocus(Qt.BacktabFocusReason);
            const touch = touchEvent(f);
            touch.press(0, f, 50, 36).commit();
            touch.release(0, f, 50, 36).commit();
            tryVerify(() => source.focused);
        }
        function test_order() {
            const f = make(filled, {leadingIcon: action, trailingIcon: action});
            const editor = get(f, "Editor");
            compare(f._start, 52);
            const first = editor.nextItemInFocusChain(false), last = editor.nextItemInFocusChain(true);
            verify(first instanceof M.IconButton && last instanceof M.IconButton && first !== last);
            first.forceActiveFocus(Qt.TabFocusReason);
            keyClick(Qt.Key_Tab); verify(editor.activeFocus);
            keyClick(Qt.Key_Tab); verify(last.activeFocus && !f._focused);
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
            mouseClick(other, 30, 25); wait(25); mouseClick(f, 30, 30);
            // tryCompare uses a numeric tolerance and can accept the penultimate frame.
            tryVerify(() => label.progress === 1 && hint.opacity === 1);
            compare(label.y + label.height / 2, 16);
            compare(f._rowOpacity, 1);
            compare(label.item.font.pixelSize, 12);
            keyClick(Qt.Key_A); compare(hint.opacity, 0);
            mouseClick(other, 30, 25); compare(label.progress, 1);
            f.state.text = "";
            tryCompare(label, "progress", 0);
            f.labelPosition = M.TextFieldLabelPosition.inside(true);
            tryCompare(label, "progress", 1);
            f.labelPosition = M.TextFieldLabelPosition.above(Qt.AlignHCenter);
            compare(get(f, "Box").y, 20);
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
            verify(f._focused);
            keyClick(Qt.Key_X);
            compare(f.state.text, "axb");
            f.lineLimits = M.TextFieldLineLimits.Default;
            verify(f._focused);
            keyClick(Qt.Key_Y);
            compare(f.state.text, "axyb");
            mouseClick(f, 80, 36);
            f.lineLimits = M.TextFieldLineLimits.SingleLine;
            verify(f._focused);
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
        function test_manualScrollSurvivesStyleChange() {
            const f = make(filled, {lineLimits: M.TextFieldLineLimits.multiLine(2, 3)});
            const e = get(f, "Editor"), view = get(f, "Viewport");
            f.state.text = "One\nTwo\nThree\nFour\nFive";
            e.forceActiveFocus();
            e.cursorPosition = e.length;
            verify(view.contentY > 0);
            view.contentY = 0;
            f.isError = true;
            compare(view.contentY, 0);
            keyClick(Qt.Key_A);
            verify(view.contentY > 0);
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
        function test_factoryColorsSurviveGc() {
            const a = make(filled), b = make(outlined);
            // Let the factory results leave the JS stack before forcing collection.
            function assignColors() {
                a.colors = M.TextFieldDefaults.tonalColors({errorTextColor: "red"});
                b.colors = M.OutlinedTextFieldDefaults.tonalColors({errorBorderColor: "blue"});
            }
            assignColors();
            gc();
            wait(0);
            verify(!!a.colors);
            verify(!!b.colors);
            a.isError = b.isError = true;
            tryCompare(get(a, "Editor"), "color", Qt.color("red"));
            tryCompare(get(b, "Outline"), "strokeColor", Qt.color("blue"));
        }
        function test_tonalSameValueOverride() {
            Theme.setThemeMode("light");
            const a = M.TextFieldDefaults.tonalColors();
            const b = M.OutlinedTextFieldDefaults.tonalColors();
            const container = a.focusedContainerColor;
            const outline = b.focusedIndicatorColor;
            a.focusedContainerColor = container;
            b.focusedIndicatorColor = outline;

            Theme.setThemeMode("dark");
            verify(!Qt.colorEqual(container, Theme.colors.surfaceContainer));
            verify(!Qt.colorEqual(outline, Theme.colors.outlineVariant));
            compare(a.focusedContainerColor, container);
            compare(b.focusedIndicatorColor, outline);
            compare(a.unfocusedContainerColor, Theme.colors.surfaceContainer);
            compare(b.unfocusedIndicatorColor, Theme.colors.outlineVariant);
        }
        function test_defaults() {
            const f = make(outlined, { labelPosition: M.TextFieldLabelPosition.inside() });
            const colors = M.OutlinedTextFieldDefaults.tonalColors({errorTextColor: "red"});
            const copy = colors.copy({unfocusedTextColor: "blue"});
            compare(copy.errorTextColor.toString(), "#ff0000");
            compare(copy.unfocusedIndicatorColor, Theme.colors.outlineVariant);
            f.colors = copy;
            tryCompare(get(f, "Editor"), "color", Qt.color("blue"));
            f.contentPadding = M.OutlinedTextFieldDefaults.contentPaddingWithLabel(20, 12, 20, 12);
            compare(f.height, 64);
            compare(get(f, "Label").x, 20);
            const std = M.OutlinedTextFieldDefaults.colors({focusedBorderColor: "green"});
            compare(std.focusedIndicatorColor.toString(), "#008000");
            let caught = false;
            try { M.TextFieldLineLimits.multiLine(4, 1); } catch (e) { caught = e instanceof RangeError; }
            verify(caught);
        }
    }
}
