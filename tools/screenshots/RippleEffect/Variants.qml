import QtQuick
import QtQuick.Layouts
import MD3E.Components as M
import MD3E.Theme

Item {
    width: 620
    height: 240
    property int settleMs: 120

    function prepare() {
        boundedRipple.startAt(boundedRipple.width * 0.25, boundedRipple.height * 0.5)
        unboundedRipple.startAt(unboundedRipple.width * 0.75, unboundedRipple.height * 0.5)
    }

    Row {
        anchors.centerIn: parent
        spacing: 32

        Column {
            spacing: 12
            Rectangle {
                width: 240
                height: 96
                radius: 28
                color: Theme.colors.primaryContainer
                clip: true
                M.RippleEffect {
                    id: boundedRipple
                    anchors.fill: parent
                    color: Theme.colors.onPrimaryContainer
                    shapeRadius: parent.radius
                    bounded: true
                }
                Text {
                    anchors.centerIn: parent
                    text: qsTr("Bounded ripple")
                    color: Theme.colors.onPrimaryContainer
                }
            }
            Text { text: qsTr("有界"); color: Theme.colors.onSurfaceVariant }
        }

        Column {
            spacing: 12
            Rectangle {
                width: 240
                height: 96
                radius: 28
                color: Theme.colors.secondaryContainer
                M.RippleEffect {
                    id: unboundedRipple
                    anchors.fill: parent
                    color: Theme.colors.onSecondaryContainer
                    shapeRadius: parent.radius
                    bounded: false
                }
                Text {
                    anchors.centerIn: parent
                    text: qsTr("Unbounded ripple")
                    color: Theme.colors.onSecondaryContainer
                }
            }
            Text { text: qsTr("无界"); color: Theme.colors.onSurfaceVariant }
        }
    }
}
