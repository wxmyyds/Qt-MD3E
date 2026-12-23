pragma Singleton
import QtQuick

QtObject {
    enum Limits { SingleLine, Default }

    function multiLine(minHeightInLines = 1, maxHeightInLines = 2147483647) {
        if (!Number.isInteger(minHeightInLines) || !Number.isInteger(maxHeightInLines)
                || minHeightInLines < 1 || maxHeightInLines < minHeightInLines || maxHeightInLines > 2147483647)
            throw new RangeError("Expected 1 <= minHeightInLines <= maxHeightInLines <= 2147483647");
        return {minHeightInLines, maxHeightInLines};
    }
}
