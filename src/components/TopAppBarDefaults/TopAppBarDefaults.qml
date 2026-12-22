import QtQuick

QtObject {
    component PinnedScrollBehavior: TopAppBarScrollBehavior {
        _mode: AppBarScrollBehavior.Pinned
        snapAnimationSpec: null
    }
    component EnterAlwaysScrollBehavior: TopAppBarScrollBehavior {}
    component ExitUntilCollapsedScrollBehavior: TopAppBarScrollBehavior {
        _mode: AppBarScrollBehavior.ExitUntilCollapsed
    }
}
