#include "DateRangePickerState.h"

#include <QJSEngine>

#include <stdexcept>

namespace md3e {

DateRangePickerState::DateRangePickerState(QObject *parent) : DateStateBase(parent) {}

void DateRangePickerState::componentComplete()
{
    const QVariant start = m_selectedStartDateMillis.isNull() ? m_initialSelectedStartDateMillis : m_selectedStartDateMillis;
    const QVariant end = m_selectedEndDateMillis.isNull() ? m_initialSelectedEndDateMillis : m_selectedEndDateMillis;
    updateSelection(normalizedDay(start), normalizedDay(end));
    DateStateBase::componentComplete();
}

void DateRangePickerState::setInitialSelectedStartDateMillis(const QVariant &value)
{
    if (value.value<QObject *>() || m_initialSelectedStartDateMillis == value)
        return;
    m_initialSelectedStartDateMillis = value;
    emit initialSelectedStartDateMillisChanged();
}

void DateRangePickerState::setInitialSelectedEndDateMillis(const QVariant &value)
{
    if (value.value<QObject *>() || m_initialSelectedEndDateMillis == value)
        return;
    m_initialSelectedEndDateMillis = value;
    emit initialSelectedEndDateMillisChanged();
}

void DateRangePickerState::setSelectedStartDateMillis(const QVariant &value)
{
    updateSelection(normalizedDay(value), m_selectedEndDateMillis);
}

void DateRangePickerState::setSelectedEndDateMillis(const QVariant &value)
{
    updateSelection(m_selectedStartDateMillis, normalizedDay(value));
}

void DateRangePickerState::setSelection(const QVariant &startDateMillis, const QVariant &endDateMillis)
{
    const QVariant start = normalizedDay(startDateMillis);
    const QVariant end = normalizedDay(endDateMillis);
    if (!start.isNull() && !end.isNull() && start.toDouble() > end.toDouble()) {
        constexpr auto message = "startDateMillis must be <= endDateMillis";
        if (auto *engine = qjsEngine(this)) {
            engine->throwError(QJSValue::RangeError, QString::fromLatin1(message));
            return;
        }
        throw std::range_error(message);
    }
    updateSelection(start, end);
}

void DateRangePickerState::updateSelection(const QVariant &start, const QVariant &end)
{
    const bool startChanged = m_selectedStartDateMillis != start;
    const bool endChanged = m_selectedEndDateMillis != end;
    m_selectedStartDateMillis = start;
    m_selectedEndDateMillis = end;
    if (startChanged) {
        emit selectedStartDateMillisChanged();
        emit selectionStartChanged();
    }
    if (endChanged)
        emit selectedEndDateMillisChanged();
}

} // namespace md3e
