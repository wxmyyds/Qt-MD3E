pragma Singleton
import QtQuick
import MD3E.Theme

QtObject {
    readonly property var containerShape: 0
    readonly property var modalContainerShape: ({
        topStart: 0,
        topEnd: Appearance.shapes.large,
        bottomEnd: Appearance.shapes.large,
        bottomStart: 0
    })
    readonly property var contentPadding: ({ start: 0, top: 44, end: 0, bottom: 0 })
    readonly property int arrangement: Qt.AlignTop
    readonly property rect windowInsets: Qt.rect(0, 0, 0, 0)
    readonly property ModalWideNavigationRailProperties modalExpandedNavigationRailProperties: ModalWideNavigationRailProperties {}

    readonly property Component _colorsFactory: Component { WideNavigationRailColors {} }
    function colors(overrides = {}) {
        return _colorsFactory.createObject(null, overrides);
    }
}
