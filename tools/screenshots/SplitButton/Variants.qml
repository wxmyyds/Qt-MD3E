pragma ComponentBehavior: Bound
import QtQuick
import MD3E.Components as M
import MD3E.Icons
import MD3E.Theme

Item {
    width: 448
    height: 184
    Grid {
        anchors.centerIn: parent
        columns: 2
        spacing: 28
        M.SplitButtonLayout {
            leadingButton: M.SplitButtonLeadingButton {
                onClick: () => {}
                MaterialSymbol { text: "send" }
                Text { text: "Send" }
            }
            trailingButton: M.SplitButtonTrailingButton {
                checked: false
                onCheckedChange: value => checked = value
                Accessible.name: "More options"
                MaterialSymbol { text: "keyboard_arrow_down" }
            }
        }
        M.SplitButtonLayout {
            leadingButton: M.SplitButtonTonalLeadingButton {
                onClick: () => {}
                MaterialSymbol { text: "send" }
                Text { text: "Send" }
            }
            trailingButton: M.SplitButtonTonalTrailingButton {
                checked: false
                onCheckedChange: value => checked = value
                Accessible.name: "More options"
                MaterialSymbol { text: "keyboard_arrow_down" }
            }
        }
        M.SplitButtonLayout {
            leadingButton: M.SplitButtonElevatedLeadingButton {
                onClick: () => {}
                MaterialSymbol { text: "send" }
                Text { text: "Send" }
            }
            trailingButton: M.SplitButtonElevatedTrailingButton {
                checked: false
                onCheckedChange: value => checked = value
                Accessible.name: "More options"
                MaterialSymbol { text: "keyboard_arrow_down" }
            }
        }
        M.SplitButtonLayout {
            leadingButton: M.SplitButtonOutlinedLeadingButton {
                onClick: () => {}
                MaterialSymbol { text: "send" }
                Text { text: "Send" }
            }
            trailingButton: M.SplitButtonOutlinedTrailingButton {
                checked: true
                onCheckedChange: value => checked = value
                Accessible.name: "More options"
                MaterialSymbol { text: "keyboard_arrow_up" }
            }
        }
    }
}
