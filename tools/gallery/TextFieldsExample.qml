pragma ComponentBehavior: Bound
import QtQuick
import MD3E.Theme
import MD3E.Icons
import MD3E.Components as M

Column {
    id: example
    required property QtObject settings
    spacing: 16
    LayoutMirroring.enabled: settings.rtl
    LayoutMirroring.childrenInherit: true

    component Heading: Text {
        width: parent.width
        horizontalAlignment: Text.AlignLeft
        color: Theme.colors.onSurface
        font.family: Typography.titleMedium.family
        font.pixelSize: Typography.titleMedium.pixelSize
        font.weight: Typography.titleMedium.weight
    }

    QtObject {
        id: budget
        property string text: "120"
        property bool submitted: false
        onTextChanged: submitted = false
    }
    QtObject {
        id: notes
        property string text: ""
        readonly property int limit: 80
        readonly property int count: Array.from(text).length
    }

    Heading { text: "填充式 · 单行" }
    M.TextField {
        id: filled
        objectName: "textfield-filled"
        width: Math.min(example.width, 480)
        state: budget
        enabled: example.settings.enabled
        readOnly: example.settings.readOnly
        isError: example.settings.isError || (budget.submitted && !/^[1-9][0-9]*$/.test(budget.text))
        lineLimits: M.TextFieldLineLimits.SingleLine
        label: Text { text: "人均预算" }
        placeholder: Text { text: "输入金额" }
        leadingIcon: MaterialSymbol {
            objectName: "textfield-wallet"
            text: "account_balance_wallet"
            Accessible.ignored: true
        }
        prefix: example.settings.showAffixes ? currency : null
        suffix: example.settings.showAffixes ? perPerson : null
        trailingIcon: budget.text.length && !readOnly ? clearButton : null
        supportingText: Text {
            objectName: "textfield-budgetHelp"
            text: filled.isError ? "请输入大于 0 的整数" : budget.submitted ? "已确认人均预算" : "按回车键确认金额"
        }
        onKeyboardAction: budget.submitted = true
    }
    Component { id: currency; Text { text: "¥" } }
    Component { id: perPerson; Text { text: "/ 人" } }
    Component {
        id: clearButton
        M.IconButton {
            objectName: "textfield-clear"
            text: "清空人均预算"
            iconName: "close"
            variant: "standard"
            contentColor: filled.isError ? Theme.colors.error : Theme.colors.onSurfaceVariant
            onClicked: budget.text = ""
        }
    }

    Heading { text: "描边式 · 多行" }
    M.OutlinedTextField {
        id: outlined
        objectName: "textfield-outlined"
        width: filled.width
        state: notes
        enabled: example.settings.enabled
        readOnly: example.settings.readOnly
        isError: notes.count > notes.limit
        lineLimits: M.TextFieldLineLimits.multiLine(2, 4)
        labelPosition: M.TextFieldLabelPosition.above()
        label: Text { text: "活动备注" }
        placeholder: Text { text: "例如：集合时间、地点和注意事项" }
        supportingText: Text {
            objectName: "textfield-counter"
            text: (outlined.isError ? "请缩短备注" : "选填") + " · " + notes.count + " / " + notes.limit
        }
    }
}
