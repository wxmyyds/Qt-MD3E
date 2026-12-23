import QtQuick
import MD3E.Theme

AppBarScrollBehavior {
    property BottomAppBarState state: BottomAppBarState {}
    readonly property bool isPinned: false
    _barState: state
    snapAnimationSpec: BottomAppBarDefaults.snapAnimationSpec
}
