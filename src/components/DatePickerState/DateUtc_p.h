#pragma once

#include <QDateTime>
#include <QTimeZone>
#include <QVariant>

namespace md3e::dateUtc {

inline QDate calendarDay(const QVariant &value)
{
    if (value.isNull())
        return {};

    if (value.metaType().id() == QMetaType::QDateTime)
        return value.toDateTime().toUTC().date();

    bool ok = false;
    const double millis = value.toDouble(&ok);
    // The Date time clip limit is 100 million days either side of the epoch.
    if (!ok || !qIsFinite(millis) || qAbs(millis) > 8640000000000000.)
        return {};
    return QDateTime::fromMSecsSinceEpoch(qint64(millis), QTimeZone::UTC).date();
}

} // namespace md3e::dateUtc
