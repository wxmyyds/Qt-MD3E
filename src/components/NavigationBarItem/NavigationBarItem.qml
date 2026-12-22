import QtQuick
import MD3E.Theme

NavigationDestination {
    id: root
    spec: Appearance.navigationBar
    _bar: _hostBar ? _hostBar : (parent && parent.isNavigationBar ? parent : null)
    readonly property var slot: _bar ? _bar.slots[_bar.navItems.indexOf(root)] : null
    x: slot ? slot.x : 0
    width: slot ? slot.width : implicitWidth
    height: _bar ? _bar.height : implicitHeight
}
