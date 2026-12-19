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

    function test_symbol() {
        compare(symbol.font.pixelSize, 24);
        compare(symbol.opticalSize, 24);
    }
}
