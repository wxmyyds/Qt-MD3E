import QtQuick

QtObject {
    required property string message
    property var actionLabel: null
    property bool withDismissAction: false
    property int duration: actionLabel === null ? SnackbarDuration.Short : SnackbarDuration.Indefinite
}
