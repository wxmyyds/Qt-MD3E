import QtQuick

QtObject {
    id: root

    readonly property SnackbarData currentSnackbarData: _current
    property SnackbarData _current: null
    property var _pending: []
    readonly property Component _dataFactory: Component { SnackbarData {} }
    readonly property Component _visualsFactory: Component { SnackbarVisuals {} }

    function showSnackbar(message, actionLabel = null, withDismissAction = false, duration = undefined) {
        const source = message instanceof SnackbarVisuals ? message
            : { message, actionLabel, withDismissAction, duration };
        const label = source.actionLabel;
        const time = source.duration === undefined
            ? (label === null ? SnackbarDuration.Short : SnackbarDuration.Indefinite) : source.duration;
        if (typeof source.message !== "string" || (label !== null && typeof label !== "string"))
            throw new TypeError("Expected message text and an optional action label");
        if (label !== null && (!label.trim() || /[\r\n\u2028\u2029]/.test(label)))
            throw new RangeError("Expected a non-empty single-line action label");
        if (![SnackbarDuration.Short, SnackbarDuration.Long, SnackbarDuration.Indefinite].includes(time))
            throw new RangeError("Invalid SnackbarDuration");

        // The caller can reuse or unload its visuals while this request waits in the queue.
        const visuals = _visualsFactory.createObject(null, {
            message: source.message, actionLabel: label,
            withDismissAction: source.withDismissAction, duration: time
        });
        const data = _dataFactory.createObject(null, { visuals });
        return new Promise(resolve => {
            data._complete = result => {
                resolve(result);
                root._current = root._pending.shift() ?? null;
            };
            if (root._current) root._pending.push(data);
            else root._current = data;
        });
    }
}
