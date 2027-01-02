#include "DateRangePickerDefaults.h"

#include "Typography.h"

namespace md3e {

QString DateRangePickerDefaults::title() { return tr("Select dates"); }
QString DateRangePickerDefaults::startLabel() { return tr("Start date"); }
QString DateRangePickerDefaults::endLabel() { return tr("End date"); }

DateRangePickerTitle::DateRangePickerTitle(QQuickItem *parent)
    : DateHeaderText(Typography::instance()->labelLarge(), parent)
{
    refreshText();
}

void DateRangePickerTitle::refreshText()
{
    defaultText(DateRangePickerDefaults::title());
}

DateRangePickerHeadline::DateRangePickerHeadline(QQuickItem *parent)
    : DateHeadline(Typography::instance()->titleLarge(), parent)
{
    refreshText();
}

void DateRangePickerHeadline::setSelectedStartDateMillis(const QVariant &value)
{
    if (value.value<QObject *>() || m_start == value) return;
    m_start = value;
    refreshText();
    emit selectedStartDateMillisChanged();
}

void DateRangePickerHeadline::setSelectedEndDateMillis(const QVariant &value)
{
    if (value.value<QObject *>() || m_end == value) return;
    m_end = value;
    refreshText();
    emit selectedEndDateMillisChanged();
}

QString DateRangePickerHeadline::compose(bool verbose) const
{
    const auto first = formatted(m_start, DateRangePickerDefaults::startLabel(), verbose);
    const auto last = formatted(m_end, DateRangePickerDefaults::endLabel(), verbose);
    return first + QStringLiteral(" – ") + last;
}

} // namespace md3e
