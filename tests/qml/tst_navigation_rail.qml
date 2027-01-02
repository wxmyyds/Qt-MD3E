pragma ComponentBehavior: Bound
import QtQuick
import QtTest
import "../support"
import MD3E.Theme
import MD3E.Icons
import MD3E.Components as M

Rectangle {
    id: scene
    width: 720; height: 680
    color: Theme.colors.surface

    FocusScope {
        x: 290; y: 80; width: opener.width; height: opener.height
        M.Button { id: opener; onClick: () => {}; Text { text: "Open" } }
    }

    Component {
        id: standardRailFactory
        M.WideNavigationRail {
            id: rail
            height: scene.height
            property int current: 0
            property bool rtl: false
            LayoutMirroring.enabled: rtl
            state: M.WideNavigationRailState { id: rState }
            header: Column {
                spacing: 12
                M.IconButton {
                    objectName: "railMenu"
                    Accessible.name: "Toggle menu"
                    onClick: () => rState.toggle()
                    MaterialSymbol { text: rState.targetValue === M.WideNavigationRailValue.Expanded ? "menu_open" : "menu" }
                }
                M.FloatingActionButton {
                    objectName: "railFab"
                    elevation: M.FloatingActionButtonDefaults.bottomAppBarFabElevation()
                    onClick: () => {}
                    MaterialSymbol { text: "edit" }
                }
            }
            M.WideNavigationRailItem {
                objectName: "home"
                railExpanded: rState.targetValue === M.WideNavigationRailValue.Expanded
                selected: rail.current === 0
                onClick: () => rail.current = 0
                icon: MaterialSymbol { text: "home"; fill: rail.current === 0 ? 1 : 0 }
                label: Text { text: "Home" }
            }
            M.WideNavigationRailItem {
                objectName: "inbox"
                railExpanded: rState.targetValue === M.WideNavigationRailValue.Expanded
                selected: rail.current === 1
                onClick: () => rail.current = 1
                icon: M.BadgedBox {
                    badge: M.Badge { Text { text: "18" } }
                    MaterialSymbol { text: "mail"; fill: rail.current === 1 ? 1 : 0 }
                }
                label: Text { text: "Inbox" }
            }
            M.WideNavigationRailItem {
                objectName: "disabled"
                enabled: false
                railExpanded: rState.targetValue === M.WideNavigationRailValue.Expanded
                selected: false
                onClick: () => rail.current = 2
                icon: MaterialSymbol { text: "radio" }
                label: Text { text: "Radio" }
            }
        }
    }

    Component {
        id: modalRailFactory
        M.ModalWideNavigationRail {
            id: mRail
            height: scene.height
            property int current: 0
            state: M.WideNavigationRailState { id: mState }
            header: M.IconButton {
                objectName: "modalMenu"
                Accessible.name: "Menu"
                onClick: () => mState.toggle()
                MaterialSymbol { text: "menu" }
            }
            M.WideNavigationRailItem {
                objectName: "m0"
                railExpanded: mState.targetValue === M.WideNavigationRailValue.Expanded
                selected: mRail.current === 0
                onClick: () => { mRail.current = 0; mState.collapse(); }
                icon: MaterialSymbol { text: "home" }
                label: Text { text: "Home" }
            }
            M.WideNavigationRailItem {
                objectName: "m1"
                railExpanded: mState.targetValue === M.WideNavigationRailValue.Expanded
                selected: mRail.current === 1
                onClick: () => { mRail.current = 1; mState.collapse(); }
                icon: MaterialSymbol { text: "bookmark" }
                label: Text { text: "Saved" }
            }
        }
    }

    Component {
        id: liveSpec
        QtObject {
            property real top: 15
            property real topStart: 12
            property real vertical: 16
        }
    }

    WindowCapture { id: capture }

    TestCase {
        name: "WideNavigationRail"
        when: windowShown
        function cleanup() { Theme.reset(); }
        function part(item, name) {
            const o = findChild(item, name);
            verify(!!o, name);
            return o;
        }

        function test_geometryAndExpand() {
            const rail = createTemporaryObject(standardRailFactory, scene);
            compare(rail.width, 96);
            const home = part(rail, "home"), inbox = part(rail, "inbox");
            compare(home.height, 64);
            compare(inbox.y - home.y, 68);
            compare(part(home, "navIndicatorHost").width, 56);
            compare(part(home, "navIndicatorHost").height, 32);

            mousePress(inbox, 20, 32);
            verify(inbox.down && part(inbox, "navRipple").active);
            mouseRelease(inbox, 20, 32);
            compare(rail.current, 1);
            tryCompare(part(inbox, "navIndicator"), "opacity", 1);

            rail.state.expand();
            tryVerify(() => rail.width > 96);
            tryVerify(() => !rail.state.isAnimating);
            verify(rail.width >= 220 && rail.width <= 360);
            compare(inbox.iconPosition, M.NavigationItemIconPosition.Start);
            compare(inbox.height, 56);
            compare(part(inbox, "navIndicatorHost").height, 56);
            compare(inbox._textColor, Theme.colors.onSecondaryContainer);
            compare(part(inbox, "navLabel").item.font.pixelSize, 14);

            rail.state.collapse();
            tryCompare(rail, "width", 96);
            compare(inbox.iconPosition, M.NavigationItemIconPosition.Top);
            compare(inbox._textColor, Theme.colors.secondary);
        }

        function test_liveLayoutSpec() {
            const rail = createTemporaryObject(standardRailFactory, scene);
            const spec = createTemporaryObject(liveSpec, scene);
            const surface = part(rail, "wideRailSurface"), header = part(rail, "wideRailHeader");
            const home = part(rail, "home");
            rail.state.snapTo(M.WideNavigationRailValue.Expanded);
            rail.contentPadding = spec;
            rail.shape = spec;
            home.indicatorPadding = spec;
            compare(header.y, 15);
            spec.top = 88;
            compare(header.y, 88);
            rail.contentPadding = { top: 55 };
            spec.topStart = 24;
            compare(surface.topLeftRadius, 24);
            spec.vertical = 24;
            compare(home.height, 72);
            spec.destroy();
            tryCompare(surface, "topLeftRadius", 0);
            compare(home.height, 56);
            compare(header.y, 55);
        }

        function test_reverseInTargetHandler() {
            const rail = createTemporaryObject(standardRailFactory, scene);
            rail.state.targetValueChanged.connect(() => {
                if (rail.state.targetValue === M.WideNavigationRailValue.Expanded)
                    rail.state.collapse();
            });
            rail.state.expand();
            tryCompare(rail.state, "isAnimating", false);
            compare(rail.state.currentValue, M.WideNavigationRailValue.Collapsed);
            compare(rail.width, 96);
        }

        function test_hiddenInlineWidth() {
            const rail = createTemporaryObject(modalRailFactory, scene, { hideOnCollapse: true });
            let changes = 0;
            rail.implicitWidthChanged.connect(() => ++changes);
            rail.height -= 20;
            compare(changes, 0);
            compare(rail.implicitWidth, 0);
        }

        function test_hiddenModal() {
            const rail = createTemporaryObject(modalRailFactory, scene);
            const popup = part(rail, "modalWideRailPopup");
            rail.state.snapTo(M.WideNavigationRailValue.Expanded);
            verify(popup.visible);
            rail.visible = false;
            verify(!popup.visible && !popup.opened);
            verify(!part(rail, "modalWideRailScrim").visible);
            rail.visible = true;
            verify(popup.visible && popup.opened);
            rail.state.snapTo(M.WideNavigationRailValue.Collapsed);
        }

        function test_keyboardNavigation() {
            const rail = createTemporaryObject(standardRailFactory, scene);
            const home = part(rail, "home"), inbox = part(rail, "inbox"), dis = part(rail, "disabled");
            const homeIn = part(home, "navItemInput");
            homeIn.forceActiveFocus(Qt.TabFocusReason);
            homeIn.focusReason = Qt.TabFocusReason;
            keyClick(Qt.Key_Down);
            verify(inbox.activeFocus && part(inbox, "navFocusRing").visible);
            // Wraps skipping disabled item
            keyClick(Qt.Key_Down);
            verify(home.activeFocus && !dis.activeFocus);
            keyClick(Qt.Key_Return);
            compare(rail.current, 0);
        }

        function test_modalFocus_data() { return [{ tag: "light" }, { tag: "dark" }]; }
        function test_modalFocus(data) {
            Theme.setThemeMode(data.tag);
            const rail = createTemporaryObject(modalRailFactory, scene, { hideOnCollapse: true });
            const popup = part(rail, "modalWideRailPopup");
            const surface = opener.background;
            function ringPixel() {
                const y = -surface.tokens.focusOffset - surface.tokens.focusThickness / 2;
                return capture.pixel(grabImage(capture), surface, surface.width / 2, y);
            }
            mouseMove(scene, 700, 660);
            opener.forceActiveFocus(Qt.TabFocusReason);
            opener.focusReason = Qt.TabFocusReason;
            tryVerify(() => opener.visualFocus && Qt.colorEqual(ringPixel(), surface.focusIndicatorColor));
            rail.state.expand();
            tryVerify(() => popup.opened && popup.activeFocus && !rail.state.isAnimating);
            verify(!opener.activeFocus);
            keyClick(Qt.Key_Escape);
            tryVerify(() => !popup.visible && !rail._modalOpen);
            verify(opener.activeFocus && opener.visualFocus);
            tryVerify(() => Qt.colorEqual(ringPixel(), surface.focusIndicatorColor));

            mouseClick(opener);
            rail.state.expand();
            tryVerify(() => popup.opened && popup.activeFocus && !rail.state.isAnimating);
            rail.state.collapse();
            tryVerify(() => !popup.visible);
            verify(opener.activeFocus && !opener.visualFocus);
            tryVerify(() => Qt.colorEqual(ringPixel(), scene.color));
        }

        function test_modalFocusTransferred() {
            const rail = createTemporaryObject(modalRailFactory, scene, { hideOnCollapse: true });
            const popup = part(rail, "modalWideRailPopup");
            opener.forceActiveFocus(Qt.TabFocusReason);
            rail.state.snapTo(M.WideNavigationRailValue.Expanded);
            tryVerify(() => popup.opened && popup.activeFocus);
            scene.forceActiveFocus(Qt.OtherFocusReason);
            rail.state.snapTo(M.WideNavigationRailValue.Collapsed);
            tryVerify(() => !popup.visible);
            compare(scene.Window.window.activeFocusItem, scene);
        }

        function test_modalRail() {
            const rail = createTemporaryObject(modalRailFactory, scene);
            compare(rail.width, 96);
            const popup = part(scene.Window.window.contentItem, "modalWideRailPopup") || findChild(rail, "modalWideRailPopup");
            rail.state.expand();
            tryVerify(() => rail._modalOpen && !rail.state.isAnimating);
            const sheet = findChild(scene.Window.window.contentItem, "modalWideRailSheet");
            verify(!!sheet && sheet.width >= 220);
            const surf = part(sheet, "wideRailSurface");
            compare(surf.color, Theme.colors.surfaceContainer);
            compare(surf.topRightRadius, 16);

            // Dismiss via Escape
            keyClick(Qt.Key_Escape);
            tryVerify(() => !rail._modalOpen);

            // hideOnCollapse collapses inline footprint to 0
            rail.hideOnCollapse = true;
            compare(rail.width, 0);

            rail.state.expand();
            tryVerify(() => rail._modalOpen && !rail.state.isAnimating);
            const m1 = findChild(scene.Window.window.contentItem, "m1");
            mouseClick(m1);
            compare(rail.current, 1);
            tryVerify(() => !rail._modalOpen);
        }

        function test_themeAndRtl_data() { return [{ tag: "light" }, { tag: "dark" }]; }
        function test_themeAndRtl(data) {
            Theme.setThemeMode(data.tag);
            const rail = createTemporaryObject(standardRailFactory, scene);
            compare(rail.colors.containerColor, Theme.colors.surface);
            const fab = part(rail, "railFab");
            compare(fab._targetElevation, 0);
            rail.rtl = true;
            rail.state.snapTo(M.WideNavigationRailValue.Expanded);
            const home = part(rail, "home");
            verify(part(home, "navIcon").x > part(home, "navLabel").x);
        }
    }
}
