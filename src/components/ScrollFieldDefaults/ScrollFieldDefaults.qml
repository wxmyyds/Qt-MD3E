pragma Singleton
import QtQuick
import MD3E.Theme

QtObject {
    id: root
    readonly property real scrollFieldHeight: Appearance.scrollField.containerHeight
    readonly property real shape: Appearance.scrollField.radius

    readonly property Component _colorsFactory: Component { ScrollFieldColors {} }
    function colors(overrides = {}) {
        return _colorsFactory.createObject(null, overrides);
    }

    component Item: Text {
        id: label
        required property int index
        required property bool selected
        property bool itemEnabled: true
        property ScrollFieldColors colors: ScrollFieldDefaults.colors()
        property int minDigits: 2

        function formatDigits(value, minimum) {
            const local = Qt.locale();
            local.numberOptions = Locale.OmitGroupSeparator;
            return value.toLocaleString(local, 'f', 0).padStart(minimum, local.zeroDigit);
        }

        text: formatDigits(index, minDigits)
        readonly property QtObject spec: Appearance.scrollField
        property real emphasis: selected ? 1 : 0
        readonly property real fraction: Math.min(1, Math.max(0, emphasis))
        font.family: spec.selectedStyle.family
        font.pixelSize: Math.round(spec.unselectedStyle.pixelSize + fraction * (spec.selectedStyle.pixelSize - spec.unselectedStyle.pixelSize))
        font.weight: Math.round(spec.unselectedStyle.weight + fraction * (spec.selectedWeight - spec.unselectedStyle.weight))
        property color activeColor: selected ? colors.selectedContentColor : colors.contentColor
        color: itemEnabled ? activeColor
            : selected ? colors.disabledSelectedContentColor : colors.disabledContentColor
        Behavior on emphasis {
            enabled: label.visible && label.itemEnabled
            NumberAnimation {
                duration: label.spec.selectionMotion.duration
                easing.type: label.spec.selectionMotion.type
                easing.bezierCurve: label.spec.selectionMotion.bezierCurve
            }
        }
        Behavior on activeColor {
            enabled: label.visible && label.itemEnabled
            ColorAnimation {
                duration: label.spec.selectionMotion.duration
                easing.type: label.spec.selectionMotion.type
                easing.bezierCurve: label.spec.selectionMotion.bezierCurve
            }
        }
    }
}
