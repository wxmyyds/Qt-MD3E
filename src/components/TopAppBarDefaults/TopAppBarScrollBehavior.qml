import QtQuick

AppBarScrollBehavior {
    property TopAppBarState state: TopAppBarState {}
    readonly property bool isPinned: _mode === AppBarScrollBehavior.Pinned
    _barState: state
}
