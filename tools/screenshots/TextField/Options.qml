pragma ComponentBehavior: Bound
import QtQuick
import MD3E.Components as M
import MD3E.Theme
import MD3E.Icons

Item {
    width: 400
    height: 368
    Column {
        x: 20
        y: 20
        width: parent.width - 40
        spacing: 18
        M.TextField {
            width: parent.width
            state: QtObject { property string text: "海滨公园" }
            label: Text { text: "集合地点" }
            colors: M.TextFieldDefaults.tonalColors()
            shape: M.TextFieldDefaults.roundedShape
        }
        M.OutlinedTextField {
            width: parent.width
            state: QtObject { property string text: "东门入口" }
            label: Text { text: "地标" }
            labelPosition: M.TextFieldLabelPosition.inside()
            colors: M.OutlinedTextFieldDefaults.tonalColors()
            shape: M.OutlinedTextFieldDefaults.roundedShape
        }
        M.TextField {
            width: parent.width
            state: QtObject { property string text: "携带遮阳帽和饮用水。\n遇雨改在室内集合。" }
            label: Text { text: "活动备注" }
            labelPosition: M.TextFieldLabelPosition.above()
            lineLimits: M.TextFieldLineLimits.multiLine(2, 4)
        }
        M.OutlinedTextField {
            width: parent.width
            state: QtObject { property string text: "" }
            label: Text { text: "联系人" }
            labelPosition: M.TextFieldLabelPosition.cutout(true)
            placeholder: Text { text: "请输入姓名" }
        }
    }
}
