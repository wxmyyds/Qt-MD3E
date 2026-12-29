import QtQuick
import QtTest
import MD3E.Theme
import MD3E.Components as M
import QtMD3E.Gallery

Item {
    width: 900
    height: 640
    Gallery { id: gallery; anchors.fill: parent; currentId: "TextField" }

    TestCase {
        name: "GalleryTextFields"
        when: windowShown

        function get(name, parentItem = gallery) {
            const item = findChild(parentItem, name);
            verify(!!item, name);
            return item;
        }

        function toggle(option) { get("textfield-" + option).click(); }

        function reveal(field) {
            const page = get("componentPage");
            const view = page.contentItem;
            const y = field.mapToItem(page, 0, 0).y + view.contentY;
            view.contentY = Math.max(0, Math.min(y - 16, page.contentHeight - page.availableHeight));
            tryVerify(() => {
                const top = field.mapToItem(page, 0, 0).y;
                return top >= 0 && top + field.height <= page.availableHeight;
            });
        }

        function cleanup() {
            get("componentPage").contentItem.contentY = 0;
            const settings = get("componentPage").textField;
            settings.enabled = true;
            settings.readOnly = false;
            settings.isError = false;
            settings.showAffixes = true;
            settings.rtl = false;
            get("textfield-filled").state.text = "120";
            get("textfield-outlined").state.text = "";
            Theme.reset();
        }

        function test_standard() {
            for (const variant of ["filled", "outlined"]) {
                const empty = get("textfield-" + variant + "-empty");
                const input = get("textfield-" + variant + "-input");
                for (const f of [empty, input]) {
                    verify(variant === "filled" ? f instanceof M.TextField : f instanceof M.OutlinedTextField);
                    compare(f.lineLimits, M.TextFieldLineLimits.SingleLine);
                    compare(f.height, variant === "outlined" ? 64 : 56);
                    compare(get("fieldBox", f).height, 56);
                    const label = get("fieldLabel", f);
                    tryCompare(label, "x", variant === "outlined" && f.state.text ? 16 : 52);
                }
                compare(empty.state.text, "");
                compare(input.state.text, "Input");
                reveal(empty);
                mouseClick(empty, 80, 28);
                const clear = get("textfield-cancel", empty);
                verify(clear instanceof M.IconButton);
                compare(clear.Accessible.name, "清空输入");
                compare(get("textfield-cancel-icon", clear).text, "cancel");
                keyClick(Qt.Key_A);
                compare(empty.state.text, "a");
                mouseClick(clear);
                compare(empty.state.text, "");
                verify(get("fieldEditor", empty).activeFocus);
                tryCompare(get("fieldLabel", empty), "labelMinimizedProgress", 1);
                keyClick(Qt.Key_B);
                compare(empty.state.text, "b");
                empty.state.text = "";
                toggle("isError");
                verify(input.isError && empty.isError);
                compare(get("textfield-error", input).text, "error");
                tryVerify(() => !findChild(input, "textfield-cancel"));
                toggle("isError");
            }
        }

        function test_singleLine() {
            Theme.setDark(false);
            compare(get("pageHeading").text, "Text fields 文本框");
            const field = get("textfield-filled");
            verify(field instanceof M.TextField);
            reveal(field);
            const editor = get("fieldEditor", field);
            const help = get("textfield-budgetHelp");
            tryVerify(() => field.width > 0 && field.width <= get("componentPage").availableWidth);
            verify(!!field.prefix && !!field.suffix);
            toggle("showAffixes");
            verify(!field.prefix && !field.suffix);
            toggle("showAffixes");
            const clear = get("textfield-clear");
            verify(clear instanceof M.IconButton && clear.visible);
            mouseClick(clear);
            tryCompare(editor, "text", "");
            compare(field.state.text, "");
            mouseClick(editor);
            tryVerify(() => editor.activeFocus);
            keyClick(Qt.Key_Return);
            tryVerify(() => field.isError);
            compare(help.text, "请输入大于 0 的整数");
            mouseClick(editor);
            keyClick(Qt.Key_8);
            tryCompare(field.state, "text", "8");
            compare(help.text, "按回车键确认金额");
            keyClick(Qt.Key_Return);
            tryCompare(help, "text", "已确认人均预算");
            compare(field.state.text, "8");
            toggle("isError");
            verify(field.isError);
            compare(help.text, "请输入大于 0 的整数");
            toggle("isError");
            verify(!field.isError);
        }

        function test_multiLine() {
            Theme.setDark(true);
            const field = get("textfield-outlined");
            verify(field instanceof M.OutlinedTextField);
            reveal(field);
            const editor = get("fieldEditor", field);
            const counter = get("textfield-counter");
            compare(counter.text, "选填 · 0 / 80");
            mouseClick(editor);
            tryVerify(() => editor.activeFocus);
            keyClick(Qt.Key_A);
            keyClick(Qt.Key_Return);
            keyClick(Qt.Key_B);
            tryCompare(field.state, "text", "a\nb");
            compare(counter.text, "选填 · 3 / 80");
            field.state.text = "字".repeat(81);
            tryCompare(editor, "text", field.state.text);
            verify(field.isError);
            compare(counter.text, "请缩短备注 · 81 / 80");
            field.state.text = "字".repeat(80);
            verify(!field.isError);
            compare(counter.text, "选填 · 80 / 80");
        }

        function test_statesAndDirection() {
            const filled = get("textfield-filled");
            const outlined = get("textfield-outlined");
            const wallet = get("textfield-wallet");
            const clear = get("textfield-clear");
            tryVerify(() => wallet.mapToItem(filled, 0, 0).x < clear.mapToItem(filled, 0, 0).x);
            toggle("rtl");
            tryVerify(() => wallet.mapToItem(filled, 0, 0).x > clear.mapToItem(filled, 0, 0).x);
            toggle("readOnly");
            verify(!filled.trailingIcon);
            for (const field of [filled, outlined]) {
                reveal(field);
                verify(field.readOnly);
                const editor = get("fieldEditor", field);
                const before = field.state.text;
                mouseClick(editor);
                tryVerify(() => editor.activeFocus);
                keyClick(Qt.Key_X);
                compare(field.state.text, before);
            }
            toggle("readOnly");
            toggle("enabled");
            verify(!filled.enabled && !outlined.enabled && !get("textfield-clear").enabled);
            reveal(filled);
            mouseClick(get("textfield-clear"));
            compare(filled.state.text, "120");
            toggle("enabled");
            tryVerify(() => filled.enabled && outlined.enabled && get("textfield-clear").enabled);
        }
    }
}
