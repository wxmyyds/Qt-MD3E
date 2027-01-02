import QtQuick
import QtTest
import MD3E.Components as M
import MD3E.Theme

Rectangle {
    id: scene
    width: 240; height: 140
    color: Theme.colors.surface

    Component {
        id: dotFactory
        M.Badge { x: 20; y: 12 }
    }
    Component {
        id: labelFactory
        M.Badge {
            id: b
            x: 20; y: 12
            property string labelText: "1"
            Text { objectName: "badgeText"; text: b.labelText }
        }
    }
    Component {
        id: slotOwner
        QtObject {
            property Component source: Component { Item { width: 30; height: 16 } }
        }
    }
    Component {
        id: replacement
        Item { width: 60; height: 16 }
    }
    Component {
        id: boxWithCountFactory
        M.BadgedBox {
            x: 80; y: 40
            badge: M.Badge {
                objectName: "innerBadge"
                Text { text: "8" }
            }
            Item { objectName: "anchorIcon"; width: 24; height: 24 }
        }
    }
    Component {
        id: boxDotFactory
        M.BadgedBox {
            x: 80; y: 40
            badge: M.Badge { objectName: "innerBadge" }
            Item { objectName: "anchorIcon"; width: 24; height: 24 }
        }
    }

    TestCase {
        name: "Badge"
        when: windowShown

        function cleanup() { Theme.reset(); }

        function test_defaults() {
            compare(M.BadgeDefaults.size, 6);
            compare(M.BadgeDefaults.largeSize, 16);
            compare(M.BadgeDefaults.containerColor, Theme.colors.error);
        }

        function test_dotAndLarge() {
            const dot = createTemporaryObject(dotFactory, scene);
            verify(!dot._hasSlot);
            compare(dot.width, 6);
            compare(dot.height, 6);
            verify(!dot.activeFocusOnTab && dot.Accessible.ignored);

            for (const [txt, minW] of [["1", 16], ["999", 16], ["999+", 16], ["NEW", 16]]) {
                const b = createTemporaryObject(labelFactory, scene, { labelText: txt });
                verify(b._hasSlot);
                compare(b.height, 16);
                verify(b.width >= minW);
                const t = findChild(b, "badgeText");
                compare(t.font.pixelSize, Typography.labelSmall.pixelSize);
                compare(t.color.toString(), Theme.colors.onError.toString());
            }
        }

        function test_replaceDestroyedSource_data() {
            return [{ tag: "contentChanged" }, { tag: "itemChanged" }];
        }

        function test_replaceDestroyedSource(data) {
            const badge = createTemporaryObject(dotFactory, scene);
            const owner = slotOwner.createObject(scene);
            badge.content = owner.source;
            compare(badge.width, 38);
            const slot = badge.children[0].children[0];
            const signal = data.tag === "contentChanged" ? badge.contentChanged : slot.itemChanged;
            signal.connect(() => {
                if (!badge.content)
                    badge.content = replacement;
            });
            owner.destroy();
            tryCompare(badge, "content", replacement);
            // Let the old visual's deferred deletion run before checking the new one.
            wait(0);
            compare(badge.width, 68);
            verify(!!slot.item);
        }

        function test_badgedBoxPlacement() {
            const dotBox = createTemporaryObject(boxDotFactory, scene);
            const dotBadge = findChild(dotBox, "innerBadge");
            compare(dotBox.width, 24);
            compare(dotBox.height, 24);
            // Dot badge: right aligned at anchor right - 0 offset => x = 24 - 6 = 18, y = 0
            compare(dotBadge.parent.x, 18);
            compare(dotBadge.parent.y, 0);

            const countBox = createTemporaryObject(boxWithCountFactory, scene);
            const countBadge = findChild(countBox, "innerBadge");
            compare(countBadge.height, 16);
            compare(countBadge.parent.x, 12);
            verify(countBadge.parent.y < 0);

            // RTL mirroring
            countBox.LayoutMirroring.enabled = true;
            countBox.LayoutMirroring.childrenInherit = true;
            compare(countBadge.parent.x + countBadge.width, 12);
        }

        function test_themeAndOverrides() {
            const b = createTemporaryObject(labelFactory, scene, { labelText: "12" });
            for (const dark of [false, true]) {
                Theme.setDark(dark);
                compare(b.containerColor, Theme.colors.error);
                compare(b.contentColor, Theme.colors.onError);
            }
            b.containerColor = "#111111";
            b.contentColor = "#eeeeee";
            Theme.reset();
            compare(b.containerColor.toString(), "#111111");
            compare(b.contentColor.toString(), "#eeeeee");
        }
    }
}
