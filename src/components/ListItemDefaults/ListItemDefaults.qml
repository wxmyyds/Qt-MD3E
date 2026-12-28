pragma Singleton
import QtQuick
import MD3E.Theme

QtObject {
    id: root

    readonly property var contentPadding: ({
        start: Appearance.list.horizontalPadding,
        top: Appearance.list.verticalPadding,
        end: Appearance.list.horizontalPadding,
        bottom: Appearance.list.verticalPadding
    })
    readonly property real segmentedGap: Appearance.list.segmentedGap
    readonly property color containerColor: Appearance.list.containerColor
    readonly property color contentColor: Appearance.list.labelColor

    readonly property Component _colorsFactory: Component { ListItemColors {} }
    readonly property Component _shapesFactory: Component { ListItemShapes {} }
    readonly property Component _elevationFactory: Component { ListItemElevation {} }

    function colors(overrides = {}) {
        return _colorsFactory.createObject(null, overrides);
    }
    function segmentedColors(overrides = {}) {
        return _colorsFactory.createObject(null, overrides);
    }
    function shapes(overrides = {}) {
        return _shapesFactory.createObject(null, overrides);
    }

    function _mergeCorners(innerSpec, topOuter, bottomOuter) {
        const outer = Appearance.list.outerRadius;
        const inner = typeof innerSpec === "number" ? innerSpec : (innerSpec?.topStart ?? Appearance.list.innerRadius);
        const top = topOuter ? outer : inner;
        const bottom = bottomOuter ? outer : inner;
        return { topStart: top, topEnd: top, bottomEnd: bottom, bottomStart: bottom };
    }

    function segmentedShapes(index, count, defaultShapes = null) {
        const base = defaultShapes || shapes();
        const isFirst = index <= 0;
        const isLast = count <= 1 || index >= count - 1;
        return _shapesFactory.createObject(null, {
            shape: _mergeCorners(base.shape, isFirst, isLast),
            hoveredShape: _mergeCorners(base.hoveredShape, isFirst, isLast),
            selectedShape: base.selectedShape,
            pressedShape: base.pressedShape,
            focusedShape: base.focusedShape,
            draggedShape: base.draggedShape
        });
    }

    function elevation(overrides = {}) {
        return _elevationFactory.createObject(null, overrides);
    }
    function verticalAlignment() {
        return "auto";
    }
}
