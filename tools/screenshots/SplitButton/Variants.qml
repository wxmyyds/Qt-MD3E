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
            leadingButton: M.SplitButtonDefaults.LeadingButton {
                onClick: () => {}
                MaterialSymbol { text: "send" }
                Text { text: "Send" }
            }
            trailingButton: M.SplitButtonDefaults.TrailingButton {
                checked: false
                onCheckedChange: value => checked = value
                Accessible.name: "More options"
                MaterialSymbol { text: "keyboard_arrow_down" }
            }
        }
        M.SplitButtonLayout {
            leadingButton: M.SplitButtonDefaults.TonalLeadingButton {
                onClick: () => {}
                MaterialSymbol { text: "send" }
                Text { text: "Send" }
            }
            trailingButton: M.SplitButtonDefaults.TonalTrailingButton {
                checked: false
                onCheckedChange: value => checked = value
                Accessible.name: "More options"
                MaterialSymbol { text: "keyboard_arrow_down" }
            }
        }
        M.SplitButtonLayout {
            leadingButton: M.SplitButtonDefaults.ElevatedLeadingButton {
                onClick: () => {}
                MaterialSymbol { text: "send" }
                Text { text: "Send" }
            }
            trailingButton: M.SplitButtonDefaults.ElevatedTrailingButton {
                checked: false
                onCheckedChange: value => checked = value
                Accessible.name: "More options"
                MaterialSymbol { text: "keyboard_arrow_down" }
            }
        }
        M.SplitButtonLayout {
            leadingButton: M.SplitButtonDefaults.OutlinedLeadingButton {
                onClick: () => {}
                MaterialSymbol { text: "send" }
                Text { text: "Send" }
            }
            trailingButton: M.SplitButtonDefaults.OutlinedTrailingButton {
                checked: true
                onCheckedChange: value => checked = value
                Accessible.name: "More options"
                MaterialSymbol { text: "keyboard_arrow_up" }
            }
        }
    }
}
