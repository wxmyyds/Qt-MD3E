import QtQuick
import MD3E.Theme

QtObject {
    component Colors: QtObject {
        property color containerColor: Appearance.search.containerColor
    }

    // Qt 6.8 crashes on focus when the cursor delegate is defined inside an inline type.
    component InputField: SearchInput {}

    component EnterAlwaysSearchBarScrollBehavior: AppBarScrollBehavior {
        property SearchBarScrollState scrollState: SearchBarScrollState {}
        _barState: scrollState
    }
}
