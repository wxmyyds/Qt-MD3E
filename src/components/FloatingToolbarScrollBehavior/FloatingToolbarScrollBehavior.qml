import QtQuick
import MD3E.Theme

AppBarScrollBehavior {
    required property int exitDirection
    property FloatingToolbarState state: FloatingToolbarState {}
    _barState: state

    // Unlike the top and bottom app bars, the floating toolbar always settles.
    onSnapAnimationSpecChanged: {
        if (snapAnimationSpec !== null) return;
        snapAnimationSpec = Appearance.animation.expressiveEffects;
        throw new TypeError("FloatingToolbarScrollBehavior.snapAnimationSpec must not be null");
    }
}
