pragma Singleton
import QtQuick
import MD3E.Theme

QtObject {
    id: root

    readonly property real inputFieldHeight: Appearance.search.barHeight
    readonly property real tonalElevation: 0
    readonly property real shadowElevation: 0
    readonly property real inputFieldShape: Appearance.search.barHeight / 2
    readonly property real dockedShape: Appearance.search.dockedShape
    readonly property real fullScreenShape: 0
    readonly property rect windowInsets: Qt.rect(0, 0, 0, 0)

    readonly property Component _colorsFactory: Component { SearchBarColors {} }
    readonly property Component _containedColorsFactory: Component {
        SearchBarColors { containerColor: Appearance.search.fullScreenColor }
    }
    readonly property Component _topBarColorsFactory: Component { SearchTopAppBarColors {} }
    readonly property Component _inputColorsFactory: Component {
        TextFieldColors {
            _outlined: false
            focusedContainerColor: "transparent"
            unfocusedContainerColor: "transparent"
            disabledContainerColor: "transparent"
            errorContainerColor: "transparent"
            focusedIndicatorColor: "transparent"
            unfocusedIndicatorColor: "transparent"
            disabledIndicatorColor: "transparent"
            errorIndicatorColor: "transparent"
        }
    }

    function colors(overrides = {}) {
        return _colorsFactory.createObject(null, overrides);
    }
    function containedColors(overrides = {}) {
        return _containedColorsFactory.createObject(null, overrides);
    }
    function searchTopAppBarColors(overrides = {}) {
        return _topBarColorsFactory.createObject(null, overrides);
    }
    function inputFieldColors(overrides = {}) {
        return _inputColorsFactory.createObject(null, overrides);
    }

    component Colors: SearchBarColors {}
    component InputField: SearchInput {}
    component EnterAlwaysSearchBarScrollBehavior: AppBarScrollBehavior {
        property SearchBarScrollState scrollState: SearchBarScrollState {}
        _barState: scrollState
    }
}
