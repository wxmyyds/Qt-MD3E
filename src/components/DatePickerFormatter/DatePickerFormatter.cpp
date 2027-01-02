#include "DatePickerFormatter.h"

#include "../DatePickerState/DateUtc_p.h"

namespace md3e {

DatePickerFormatter::DatePickerFormatter(QObject *parent) : QObject(parent) {}

QString DatePickerFormatter::formatMonthYear(const QVariant &monthMillis, const QLocale &locale) const
{
    return locale.toString(dateUtc::calendarDay(monthMillis), QStringLiteral("MMMM yyyy"));
}

QString DatePickerFormatter::formatDate(const QVariant &dateMillis, const QLocale &locale,
                                       bool forContentDescription) const
{
    const QDate date = dateUtc::calendarDay(dateMillis);
    return forContentDescription ? locale.toString(date, QLocale::LongFormat)
                                 : locale.toString(date, QStringLiteral("MMM d, yyyy"));
}

} // namespace md3e
