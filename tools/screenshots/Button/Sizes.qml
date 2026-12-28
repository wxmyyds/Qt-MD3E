pragma ComponentBehavior: Bound
import QtQuick
import MD3E.Components as M
import MD3E.Icons
import MD3E.Theme

Item {
    width: 480
    height: 440
    Column {
        anchors.centerIn: parent
        spacing: 8
        Repeater {
            model: [32, 40, 56, 96, 136]
            delegate: Row {
                id: pair
                required property int modelData
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 16
                M.Button {
                    onClick: () => {}
                    minContainerHeight: pair.modelData
                    shapes: M.ButtonDefaults.shapesFor(minContainerHeight)
                    Text { text: pair.modelData + " dp" }
                }
                M.FilledTonalButton {
                    onClick: () => {}
                    minContainerHeight: pair.modelData
                    shapes: M.ButtonDefaults.squareShapesFor(minContainerHeight)
                    MaterialSymbol { text: "add" }
                    Text { text: "Add" }
                }
            }
        }
    }
}
