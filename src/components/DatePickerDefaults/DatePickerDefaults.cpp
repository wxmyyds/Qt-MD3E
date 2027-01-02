#include "DatePickerDefaults.h"

#include "Typography.h"

namespace md3e {

DatePickerDefaults::DatePickerDefaults(QObject *parent)
    : QObject(parent), m_allDates(new SelectableDates(this)), m_shape(Appearance::token("datePicker.modalRadius").toReal())
{
    connect(Appearance::instance(), &Appearance::tokensChanged, this, [this] {
        const auto next = Appearance::token("datePicker.modalRadius").toReal();
        if (m_shape != next) {
            m_shape = next;
            emit shapeChanged();
        }
    });
}

QVariant DatePickerDefaults::yearRange() const
{
    return QVariantMap{{QStringLiteral("first"), 1900}, {QStringLiteral("last"), 2100}};
}

DatePickerColors *DatePickerDefaults::colors(const QVariantMap &overrides) const
{
    return style::make<DatePickerColors>(overrides);
}

DatePickerFormatter *DatePickerDefaults::dateFormatter() const
{
    return new DatePickerFormatter;
}

DatePickerTitle::DatePickerTitle(QQuickItem *parent) : DateHeaderText(Typography::instance()->labelLarge(), parent)
{
    refreshText();
}

void DatePickerTitle::refreshText()
{
    defaultText(tr("Select date"));
}

DatePickerHeadline::DatePickerHeadline(QQuickItem *parent) : DateHeadline(Typography::instance()->headlineLarge(), parent)
{
    refreshText();
}

void DatePickerHeadline::setSelectedDateMillis(const QVariant &value)
{
    if (value.value<QObject *>() || m_date == value) return;
    m_date = value;
    refreshText();
    emit selectedDateMillisChanged();
}

QString DatePickerHeadline::compose(bool verbose) const
{
    return formatted(m_date, displayMode() == DisplayMode::Input ? tr("Entered date") : tr("Select date"), verbose);
}

} // namespace md3e
