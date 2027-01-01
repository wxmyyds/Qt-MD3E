#include "DatePickerState.h"

namespace md3e {

DatePickerState::DatePickerState(QObject *parent) : DateStateBase(parent) {}

void DatePickerState::componentComplete()
{
    const QVariant seed = m_selectedDateMillis.isNull() ? m_initialSelectedDateMillis : m_selectedDateMillis;
    if (!seed.isNull())
        setSelectedDateMillis(normalizedDay(seed));
    DateStateBase::componentComplete();
}

void DatePickerState::setInitialSelectedDateMillis(const QVariant &value)
{
    if (m_initialSelectedDateMillis == value)
        return;
    m_initialSelectedDateMillis = value;
    emit initialSelectedDateMillisChanged();
}

void DatePickerState::setSelectedDateMillis(const QVariant &value)
{
    if (m_selectedDateMillis == value)
        return;
    m_selectedDateMillis = value;
    emit selectedDateMillisChanged();
    emit selectionStartChanged();
}

} // namespace md3e
