import QtQuick

QtObject {
    required property SnackbarVisuals visuals
    property var _complete: null

    function _finish(result) {
        const complete = _complete;
        if (!complete) return;
        _complete = null;
        complete(result);
    }
    function performAction() { _finish(SnackbarResult.ActionPerformed); }
    function dismiss() { _finish(SnackbarResult.Dismissed); }
}
