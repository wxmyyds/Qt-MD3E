import QtQuick
import QtTest
import MD3E.Icons

TestCase {
    name: "Icons"

    MaterialSymbol {
        id: symbol
        text: "add"
        iconSize: 24
    }

    function test_unrepresentableAxes() {
        for (const value of [NaN, Infinity, Number.MAX_VALUE]) {
            symbol.iconSize = value;
            symbol.fill = value;
            compare(symbol.iconSize, 24);
            compare(symbol.renderedIconSize, 24);
            compare(symbol.fill, 1);
            compare(symbol.roundedFill, 1);
            compare(symbol.font.variableAxes.FILL, 1);
        }
    }

    function test_symbol() {
        compare(symbol.font.pixelSize, 24);
        compare(symbol.opticalSize, 24);
    }
}
