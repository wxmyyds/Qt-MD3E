#include "DatePickerState.h"

namespace md3e {

DatePickerState::DatePickerState(QObject *parent) : DateStateBase(parent) {}

void DatePickerState::componentComplete()
{
    const QVariant seed = m_selectedDateMillis.isNull() ? m_initialSelectedDateMillis : m_selectedDateMillis;
    if (!seed.isNull())
        setSelectedDateMillis(seed);
    DateStateBase::componentComplete();
}

void DatePickerState::setInitialSelectedDateMillis(const QVariant &value)
{
    if (value.value<QObject *>() || m_initialSelectedDateMillis == value)
        return;
    m_initialSelectedDateMillis = value;
    emit initialSelectedDateMillisChanged();
}

void DatePickerState::setSelectedDateMillis(const QVariant &value)
{
    const auto day = normalizedDay(value);
    if (m_selectedDateMillis == day)
        return;
    m_selectedDateMillis = day;
    emit selectedDateMillisChanged();
    emit selectionStartChanged();
}

} // namespace md3e
