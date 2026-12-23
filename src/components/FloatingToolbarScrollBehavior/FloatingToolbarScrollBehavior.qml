import QtQuick

AppBarScrollBehavior {
    required property int exitDirection
    property FloatingToolbarState state: FloatingToolbarState {}
    _barState: state
}
