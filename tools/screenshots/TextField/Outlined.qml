pragma ComponentBehavior: Bound
import QtQuick
import MD3E.Components as M
import MD3E.Theme
import MD3E.Icons

Item {
    width: 400
    height: 452

    function prepare() {
        Window.window.requestActivate();
        active.forceActiveFocus(Qt.TabFocusReason);
    }

    component Field: M.OutlinedTextField {
        width: parent.width
        lineLimits: M.TextFieldLineLimits.SingleLine
    }
    Column {
        x: 20
        y: 20
        width: parent.width - 40
        spacing: 18
        Field {
            state: QtObject { property string text: "" }
            label: Text { text: "姓名" }
            leadingIcon: MaterialSymbol { text: "person"; fill: 0 }
        }
        Field {
            id: active
            state: QtObject { property string text: "" }
            label: Text { text: "电子邮箱" }
            placeholder: Text { text: "name@example.com" }
            leadingIcon: MaterialSymbol { text: "mail"; fill: 0 }
        }
        Field {
            state: QtObject { property string text: "530" }
            label: Text { text: "预算" }
            prefix: Text { text: "¥" }
            suffix: Text { text: "元" }
        }
        Field {
            state: QtObject { property string text: "3100" }
            label: Text { text: "邮政编码" }
            supportingText: Text { text: "请输入 6 位邮政编码" }
            isError: true
            trailingIcon: MaterialSymbol { text: "error" }
        }
        Field {
            state: QtObject { property string text: "个人账户" }
            label: Text { text: "账户类型" }
            enabled: false
        }
    }
}
