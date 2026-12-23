pragma ComponentBehavior: Bound
import QtQuick
import MD3E.Theme
import MD3E.Icons
import MD3E.Components as M

Column {
    id: example
    required property QtObject settings
    spacing: 16
    padding: 16
    readonly property real innerWidth: Math.max(0, width - 2 * padding)
    LayoutMirroring.enabled: settings.rtl
    LayoutMirroring.childrenInherit: true

    component Heading: Text {
        width: example.innerWidth
        horizontalAlignment: Text.AlignLeft
        color: Theme.colors.onSurface
        font.family: Typography.titleMedium.family
        font.pixelSize: Typography.titleMedium.pixelSize
        font.weight: Typography.titleMedium.weight
    }

    Component {
        id: warning
        MaterialSymbol { objectName: "textfield-error"; text: "error"; fill: 0 }
    }
    Component { id: search; MaterialSymbol { text: "search"; fill: 0 } }
    component ClearAction: M.IconButton {
        required property Item field
        text: "清空输入"
        objectName: "textfield-cancel"
        iconName: "cancel"
        iconFill: 0
        variant: "standard"
        contentColor: parent.contentColor
        onClicked: {
            nextItemInFocusChain(false).forceActiveFocus(Qt.OtherFocusReason);
            field.state.text = "";
        }
    }

    Heading { text: "填充式与描边式 · 单行" }
    Grid {
        id: pairs
        width: Math.min(example.innerWidth, 580)
        columns: width >= 420 ? 2 : 1
        spacing: 20
        readonly property real fieldWidth: (width - spacing * (columns - 1)) / columns
        Repeater {
            model: 4
            delegate: Loader {
                id: cell
                required property int index
                width: pairs.fieldWidth
                readonly property bool isOutline: index % 2 === 1
                readonly property string name: "textfield-" + (isOutline ? "outlined" : "filled") + (index < 2 ? "-empty" : "-input")
                property QtObject input: QtObject { property string text: cell.index < 2 ? "" : "Input" }
                sourceComponent: cell.isOutline ? outlineField : filledField
                Component { id: clearInput; ClearAction { field: cell.item } }
                Component { id: invalid; Text { text: "请检查输入内容" } }
                readonly property Component tail: example.settings.isError ? warning
                    : !example.settings.readOnly && (cell.item?.activeFocus || input.text.length) ? clearInput : null
                Component {
                    id: filledField
                    M.TextField {
                        objectName: cell.name
                        state: cell.input
                        lineLimits: M.TextFieldLineLimits.SingleLine
                        enabled: example.settings.enabled
                        readOnly: example.settings.readOnly
                        isError: example.settings.isError
                        label: Text { text: "Label" }
                        leadingIcon: isError ? null : search
                        trailingIcon: cell.tail
                        supportingText: isError ? invalid : null
                    }
                }
                Component {
                    id: outlineField
                    M.OutlinedTextField {
                        objectName: cell.name
                        state: cell.input
                        lineLimits: M.TextFieldLineLimits.SingleLine
                        enabled: example.settings.enabled
                        readOnly: example.settings.readOnly
                        isError: example.settings.isError
                        label: Text { text: "Label" }
                        leadingIcon: isError ? null : search
                        trailingIcon: cell.tail
                        supportingText: isError ? invalid : null
                    }
                }
            }
        }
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

    Heading { text: "前后缀与校验" }
    M.TextField {
        id: filled
        objectName: "textfield-filled"
        width: Math.min(example.innerWidth, 480)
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
        trailingIcon: isError ? warning : budget.text.length && !readOnly ? clearButton : null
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
        ClearAction { objectName: "textfield-clear"; field: filled; text: "清空人均预算" }
    }

    Heading { text: "描边式 · 多行" }
    M.OutlinedTextField {
        id: outlined
        objectName: "textfield-outlined"
        width: filled.width
        state: notes
        enabled: example.settings.enabled
        readOnly: example.settings.readOnly
        isError: example.settings.isError || notes.count > notes.limit
        trailingIcon: isError ? warning : null
        lineLimits: M.TextFieldLineLimits.multiLine(2, 4)
        labelPosition: M.TextFieldLabelPosition.above()
        label: Text { text: "活动备注" }
        placeholder: Text { text: "例如：集合时间、地点和注意事项" }
        supportingText: Text {
            objectName: "textfield-counter"
            text: (notes.count > notes.limit ? "请缩短备注" : outlined.isError ? "请检查备注" : "选填") + " · " + notes.count + " / " + notes.limit
        }
    }
}
