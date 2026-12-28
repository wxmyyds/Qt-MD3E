pragma ComponentBehavior: Bound
import QtQuick
import MD3E.Components as M
import MD3E.Icons
import MD3E.Theme

Item {
    width: 500
    height: 476
    Column {
        anchors.centerIn: parent
        spacing: 12
        Repeater {
            model: ["extraSmall", "small", "medium", "large", "extraLarge"]
            delegate: Row {
                id: group
                required property string modelData
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 12
                Repeater {
                    model: [M.IconButtonDefaults.Narrow, M.IconButtonDefaults.Uniform, M.IconButtonDefaults.Wide]
                    delegate: M.FilledTonalIconButton {
                        required property int modelData
                        containerSize: M.IconButtonDefaults[group.modelData + "ContainerSize"](modelData)
                        shapes: M.IconButtonDefaults.shapesFor(containerSize.height, true)
                        Accessible.name: "Play"
                        onClick: () => {}
                        MaterialSymbol { text: "play_arrow" }
                    }
                }
            }
        }
    }
}
