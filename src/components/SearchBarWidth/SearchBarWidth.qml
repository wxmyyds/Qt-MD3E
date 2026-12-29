pragma Singleton
import QtQuick

QtObject {
    enum Mode { Bounded }

    function adaptive(maxWidth = Infinity) {
        if (typeof maxWidth !== "number" || !(maxWidth > 0))
            throw new RangeError("maxWidth must be positive");
        return Object.freeze({ maxWidth });
    }
}
