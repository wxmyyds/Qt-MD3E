import QtQuick

QtObject {
    enum Position { Above = 0, Below = 1, Left = 2, Right = 3, Start = 4, End = 5 }

    component Custom: QtObject {
        required property var xCandidates
        required property var yCandidates
    }
}
