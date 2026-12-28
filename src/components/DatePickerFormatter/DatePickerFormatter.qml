import QtQuick

QtObject {
    function _dateFromUtc(millis) {
        if (millis === null || millis === undefined || Number.isNaN(Number(millis))) return null;
        const d = new Date(Number(millis));
        if (Number.isNaN(d.getTime())) return null;
        // Convert UTC calendar day to local noon so Qt formatDate/toLocaleDateString never shifts day across timezones
        const local = new Date(2000, 0, 1, 12, 0, 0, 0);
        local.setFullYear(d.getUTCFullYear(), d.getUTCMonth(), d.getUTCDate());
        return local;
    }

    function formatMonthYear(monthMillis, locale = Qt.locale()) {
        const d = _dateFromUtc(monthMillis);
        return d ? d.toLocaleDateString(locale, "MMMM yyyy") : "";
    }

    function formatDate(dateMillis, locale = Qt.locale(), forContentDescription = false) {
        const d = _dateFromUtc(dateMillis);
        if (!d) return "";
        if (forContentDescription)
            return d.toLocaleDateString(locale, Locale.LongFormat);
        return d.toLocaleDateString(locale, "MMM d, yyyy");
    }
}
