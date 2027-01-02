import QtQuick
import QtTest
import MD3E.Components
import MD3E.Theme

TestCase {
    id: testCase
    name: "Components"

    Component {
        id: factoryHost
        Item {
            property alias box: box
            property alias radio: radio
            property alias card: card
            property SearchTopAppBarColors search
            Checkbox { id: box; checked: true; onCheckedChange: () => {} }
            RadioButton { id: radio; selected: true; onClick: () => {} }
            Card { id: card }
        }
    }

    function test_factoryLifetime() {
        const host = createTemporaryObject(factoryHost, testCase);
        function assign() {
            host.box.colors = CheckboxDefaults.colors({ checkedBoxColor: "red" });
            host.radio.colors = RadioButtonDefaults.colors({ selectedColor: "green" });
            host.card.colors = CardDefaults.cardColors({ containerColor: "blue" });
            host.card.elevation = CardDefaults.cardElevation({ defaultElevation: 8 });
            host.search = SearchBarDefaults.searchTopAppBarColors({
                searchBarColors: SearchBarDefaults.colors({
                    inputFieldColors: TextFieldDefaults.colors({ focusedTextColor: "red" })
                })
            });
        }
        assign();
        gc();
        wait(0);
        verify(!!host.box.colors && !!host.radio.colors && !!host.card.colors && !!host.card.elevation);
        compare(host.box.colors.checkedBoxColor, Qt.color("red"));
        compare(host.radio.colors.selectedColor, Qt.color("green"));
        compare(host.card.colors.containerColor, Qt.color("blue"));
        compare(host.card.elevation.defaultElevation, 8);
        verify(!!host.search.searchBarColors);
        verify(!!host.search.searchBarColors.inputFieldColors);
        compare(host.search.searchBarColors.inputFieldColors.focusedTextColor, Qt.color("red"));
    }

    function test_nestedColorCopies() {
        const search = SearchBarDefaults.searchTopAppBarColors();
        const date = DatePickerDefaults.colors();
        search.searchBarColors.inputFieldColors.focusedTextColor = "red";
        date.dateTextFieldColors.focusedTextColor = "blue";
        const searchCopy = search.copy();
        const dateCopy = date.copy();
        const custom = TextFieldDefaults.colors({ focusedTextColor: "green" });
        const overridden = search.searchBarColors.copy({ inputFieldColors: custom });
        compare(overridden.inputFieldColors, custom);
        search.searchBarColors.inputFieldColors.focusedTextColor = "yellow";
        date.dateTextFieldColors.focusedTextColor = "yellow";
        search.destroy();
        date.destroy();
        wait(0);
        gc();
        wait(0);
        verify(!!searchCopy.searchBarColors);
        verify(!!searchCopy.searchBarColors.inputFieldColors);
        verify(!!dateCopy.dateTextFieldColors);
        compare(searchCopy.searchBarColors.inputFieldColors.focusedTextColor, Qt.color("red"));
        compare(dateCopy.dateTextFieldColors.focusedTextColor, Qt.color("blue"));
        compare(overridden.inputFieldColors.focusedTextColor, Qt.color("green"));
    }

    Component {
        id: variantHost
        Item {
            property DatePickerState dates: DatePickerState {}
            property ScrollField wheel: ScrollField {
                state: ScrollFieldState { itemCount: 3 }
                contentDescription: "Unit"
            }
            property LoadingIndicator indicator: LoadingIndicator {}
        }
    }

    function test_variantLifetime() {
        const host = createTemporaryObject(variantHost, testCase);
        const object = Qt.createQmlObject('import QtQuick; QtObject {}', host);
        const range = host.dates.yearRange;
        host.dates.yearRange = object;
        host.dates.initialSelectedDateMillis = object;
        host.wheel.contentDescription = object;
        host.indicator.polygons = object;
        compare(host.indicator.polygons, object);
        object.destroy();
        tryCompare(host.indicator, "polygons", null);
        compare(host.dates.yearRange, range);
        verify(host.dates.initialSelectedDateMillis == null);
        compare(host.wheel.contentDescription, "Unit");
    }

    function test_liveFactoryColors() {
        Theme.setDark(false);
        const normal = ButtonDefaults.buttonColors();
        const elevated = ButtonDefaults.elevatedButtonColors();
        const tonal = ButtonDefaults.filledTonalButtonColors();
        const outlined = ButtonDefaults.outlinedButtonColors();
        const text = ButtonDefaults.textButtonColors();
        const icon = IconButtonDefaults.filledIconButtonColors();
        const toggle = IconButtonDefaults.filledTonalIconToggleButtonColors();
        const checked = OutlinedToggleButtonDefaults.colors();
        const card = CardDefaults.elevatedCardColors();
        const time = TimePickerDefaults.vibrantColors();
        const input = TimeInputDefaults.vibrantColors();
        const contained = SearchBarDefaults.containedColors();
        const searchAppBar = SearchBarDefaults.searchTopAppBarColors();
        const fixedSearch = SearchBarDefaults.containedColors();
        const initialSearch = fixedSearch.containerColor;
        fixedSearch.containerColor = initialSearch;
        const pinned = normal.contentColor;
        normal.contentColor = pinned;
        try {
            for (const dark of [true, false, true]) {
                Theme.setDark(dark);
                compare(normal.contentColor, pinned);
                compare(contained.containerColor, Appearance.search.fullScreenColor);
                compare(searchAppBar.searchBarColors.containerColor, Appearance.appBar.searchContainerColor);
                compare(fixedSearch.containerColor, initialSearch);
                compare(normal.containerColor, Theme.colors.primary);
                compare(elevated.containerColor, Theme.colors.surfaceContainerLow);
                compare(tonal.containerColor, Theme.colors.secondaryContainer);
                compare(outlined.contentColor, Theme.colors.onSurfaceVariant);
                compare(text.contentColor, Theme.colors.primary);
                compare(icon.contentColor, Theme.colors.onPrimary);
                compare(toggle.checkedContentColor, Theme.colors.onSecondary);
                compare(checked.checkedContainerColor, Theme.colors.inverseSurface);
                compare(card.containerColor, Theme.colors.surfaceContainerLow);
                compare(time.clockDialColor, Theme.colors.surfaceContainerLowest);
                compare(input.periodSelectorSelectedContainerColor, Theme.colors.primaryContainer);
            }
        } finally {
            Theme.reset();
        }
    }

    function test_stateLayerDefaults() {
        const layer = createTemporaryObject(stateLayerComponent, testCase);
        compare(layer.color, Theme.colors.onSurface);
        compare(layer.activeState, "none");
        verify(!layer.active);
        compare(layer.activeOpacity, 0);
        compare(layer.hoverOpacity, 0.08);
        compare(layer.focusOpacity, 0.10);
        compare(layer.pressedOpacity, 0.10);
        compare(layer.draggedOpacity, 0.16);
        layer.color = "#123456";
        compare(layer.activeColor, layer.color);
        compare(layer.hoverColor, layer.color);
        compare(layer.focusColor, layer.color);
        compare(layer.pressedColor, layer.color);
        compare(layer.draggedColor, layer.color);
    }

    function test_stateLayerCombinations() {
        const layer = createTemporaryObject(stateLayerComponent, testCase, {
            color: "#123456", hoverColor: "red", focusColor: "green", pressedColor: "blue", draggedColor: "yellow",
            hoverOpacity: 0.12, focusOpacity: 0.24, pressedOpacity: 0.36, draggedOpacity: 0.48
        });
        const states = ["none", "hovered", "focused", "pressed", "dragged"];
        const colors = [layer.color, layer.hoverColor, layer.focusColor, layer.pressedColor, layer.draggedColor];
        const opacities = [0, 0.12, 0.24, 0.36, 0.48];
        const expected = [0, 1, 2, 2, 3, 3, 3, 3, 4, 4, 4, 4, 4, 4, 4, 4];
        for (let mask = 0; mask < expected.length; ++mask) {
            layer.hovered = !!(mask & 1);
            layer.focused = !!(mask & 2);
            layer.pressed = !!(mask & 4);
            layer.dragged = !!(mask & 8);
            for (const enabled of [false, true]) {
                layer.enabled = enabled;
                const index = enabled ? expected[mask] : 0;
                compare(layer.activeState, states[index]);
                compare(layer.active, index !== 0);
                compare(layer.activeColor, colors[index]);
                compare(layer.activeOpacity, opacities[index]);
            }
        }
    }

    function test_stateLayerDisableDuringFade() {
        const layer = createTemporaryObject(stateLayerComponent, testCase, { dragged: true });
        const rect = layer.children[0];
        tryCompare(rect, "opacity", 0.16);
        layer.dragged = false;
        layer.enabled = false;
        compare(rect.opacity, 0);
        layer.enabled = true;
        compare(rect.opacity, 0);
        layer.focused = true;
        layer.enabled = false;
        layer.hovered = true;
        wait(80);
        compare(rect.opacity, 0);
        layer.enabled = true;
        tryCompare(rect, "opacity", 0.10);
    }

    function test_stateLayerTransitions() {
        const layer = createTemporaryObject(stateLayerComponent, testCase);
        compare(layer.children.length, 1);
        const rect = layer.children[0];
        compare(rect.radius, Appearance.rounding.small);
        layer.layerRadius = 28;
        compare(rect.radius, 28);
        compare(rect.opacity, 0);
        layer.hovered = true;
        tryCompare(rect, "opacity", 0.08);
        layer.focused = true;
        tryCompare(rect, "opacity", 0.10);
        layer.pressedColor = "#ff0000";
        layer.pressed = true;
        compare(rect.color, layer.pressedColor);
        layer.dragged = true;
        tryCompare(rect, "opacity", 0.16);
        layer.enabled = false;
        compare(rect.opacity, 0);
        layer.dragged = false;
        layer.pressed = false;
        layer.focused = false;
        layer.hovered = false;
        layer.enabled = true;
        compare(rect.opacity, 0);
        layer.hovered = true;
        layer.focused = true;
        tryCompare(rect, "opacity", 0.10);
        layer.focused = false;
        tryCompare(rect, "opacity", 0.08);
        layer.hovered = false;
        tryCompare(rect, "opacity", 0);
    }

    Component {
        id: stateLayerComponent
        StateLayer {
            layerRadius: Appearance.rounding.small
        }
    }
}
