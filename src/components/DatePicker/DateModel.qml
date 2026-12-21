import QtQuick

// Civil dates are ISO strings. Month indices are zero-based from January 0001.
QtObject {
    id: model
    required property Item picker
    readonly property string lower: picker.minimumDate || "0001-01-01"
    readonly property string upper: picker.maximumDate || "9999-12-31"
    readonly property bool valid: validDate(lower) && validDate(upper) && lower <= upper
    readonly property int firstMonth: valid ? monthOf(lower) : 0
    readonly property int lastMonth: valid ? monthOf(upper) : 0
    readonly property var order: picker.locale.dateFormat(Locale.ShortFormat).match(/[yMd]+/g).map(s => s[0])
    readonly property string hint: order.map(c => c === "y" ? "YYYY" : c === "M" ? "MM" : "DD").join("/")
    property string today
    property string cursor
    property string start
    property string end
    readonly property int month: cursor ? monthOf(cursor) : firstMonth
    readonly property bool complete: allowed(start) && (!picker.range || (allowed(end) && end >= start))

    function pad(n, digits) { return String(n).padStart(digits, "0"); }
    function year(m) { return Math.floor(m / 12) + 1; }
    function iso(m, day) { return pad(year(m), 4) + "-" + pad(m % 12 + 1, 2) + "-" + pad(day, 2); }
    function monthOf(s) { return (Number(s.slice(0, 4)) - 1) * 12 + Number(s.slice(5, 7)) - 1; }
    function days(m) {
        const y = year(m);
        const leap = y % 4 === 0 && (y % 100 !== 0 || y % 400 === 0);
        return [31, leap ? 29 : 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31][m % 12];
    }
    function validDate(s) {
        return /^[0-9]{4}-(0[1-9]|1[012])-[0-9]{2}$/.test(s) && Number(s.slice(0, 4)) > 0
            && Number(s.slice(8)) >= 1 && Number(s.slice(8)) <= days(monthOf(s));
    }
    function allowed(s) { return valid && validDate(s) && s >= lower && s <= upper; }
    function clamp(s) { return s < lower ? lower : s > upper ? upper : s; }
    function firstDay(m) {
        // Number of days since Monday, January 1st, 0001.
        const y = year(m) - 1;
        let n = 365 * y + Math.floor(y / 4) - Math.floor(y / 100) + Math.floor(y / 400);
        for (let i = m - m % 12; i < m; ++i)
            n += days(i);
        return (n + 8 - picker.locale.firstDayOfWeek) % 7;
    }
    function shift(m, d) {
        if (d < 1) { --m; d += days(m); }
        else if (d > days(m)) { d -= days(m); ++m; }
        return m < 0 || m >= 9999 * 12 ? "" : iso(m, d);
    }
    function jump(m) {
        m = Math.max(firstMonth, Math.min(lastMonth, m));
        cursor = clamp(iso(m, Math.min(Number(cursor.slice(8)), days(m))));
    }
    function reset() {
        const now = new Date();
        today = iso((now.getFullYear() - 1) * 12 + now.getMonth(), now.getDate());
        start = picker.date;
        end = picker.range ? picker.endDate : "";
        cursor = start || clamp(today);
    }
    function choose(s) {
        if (!allowed(s)) return;
        cursor = s;
        if (picker.range && start && !end && s >= start) end = s;
        else { start = s; end = ""; }
    }
    function format(s) {
        if (!validDate(s)) return "";
        const fields = {y: s.slice(0, 4), M: s.slice(5, 7), d: s.slice(8)};
        return order.map(c => fields[c]).join("/");
    }
    function parse(raw) {
        let s = raw.trim();
        const zero = String(picker.locale.zeroDigit).charCodeAt(0);
        if (zero !== 48)
            s = Array.from(s, c => c.charCodeAt(0) >= zero && c.charCodeAt(0) < zero + 10 ? String(c.charCodeAt(0) - zero) : c).join("");
        if (validDate(s)) return s;
        let parts = s.split(/[-.\/\s]+/);
        if (/^[0-9]{8}$/.test(s)) {
            let pos = 0;
            parts = order.map(c => { const i = pos; pos += c === "y" ? 4 : 2; return s.slice(i, pos); });
        }
        if (parts.length !== 3) return "";
        const fields = {};
        for (let i = 0; i < 3; ++i) {
            const c = order[i];
            if (!(c === "y" ? /^[0-9]{4}$/ : /^[0-9]{1,2}$/).test(parts[i])) return "";
            fields[c] = parts[i].padStart(2, "0");
        }
        const result = fields.y + "-" + fields.M + "-" + fields.d;
        return validDate(result) ? result : "";
    }
    function describe(s, pattern) {
        if (!validDate(s)) return "";
        const d = new Date(2000, 0, 1, 12);
        d.setFullYear(year(monthOf(s)), monthOf(s) % 12, Number(s.slice(8)));
        return d.toLocaleDateString(picker.locale, pattern);
    }
}
