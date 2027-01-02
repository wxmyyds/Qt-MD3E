#include "DateStateBase.h"

#include "DateUtc_p.h"

#include <QLocale>

namespace md3e {
namespace {

qreal monthStart(const QDate &date)
{
    return QDate(date.year(), date.month(), 1).startOfDay(QTimeZone::UTC).toMSecsSinceEpoch();
}

} // namespace

DateStateBase::DateStateBase(QObject *parent)
    : QObject(parent), m_displayedMonthMillis(monthStart(QDate::currentDate())),
      m_yearRange(QVariantMap{{QStringLiteral("first"), 1900}, {QStringLiteral("last"), 2100}}),
      m_locale(QVariant::fromValue(QLocale()))
{
    setSelectableDates(new SelectableDates(this));
}

QVariant DateStateBase::normalizedDay(const QVariant &value)
{
    const QDate date = dateUtc::calendarDay(value);
    if (!date.isValid())
        return QVariant::fromValue(nullptr);
    return qreal(date.startOfDay(QTimeZone::UTC).toMSecsSinceEpoch());
}

void DateStateBase::showMonth(const QVariant &millis)
{
    const QDate date = dateUtc::calendarDay(millis);
    if (date.isValid())
        setDisplayedMonthMillis(monthStart(date));
}

void DateStateBase::componentComplete()
{
    showMonth(m_initialDisplayedMonthMillis.isNull() ? selectionStart() : m_initialDisplayedMonthMillis);
    m_initialized = true;
}

void DateStateBase::setInitialDisplayedMonthMillis(const QVariant &value)
{
    if (value.value<QObject *>() || m_initialDisplayedMonthMillis == value)
        return;
    m_initialDisplayedMonthMillis = value;
    emit initialDisplayedMonthMillisChanged();
}

void DateStateBase::setInitialDisplayMode(int value)
{
    if (m_initialDisplayMode == value)
        return;
    m_initialDisplayMode = value;
    if (!m_explicitDisplayMode)
        updateDisplayMode(value);
    emit initialDisplayModeChanged();
}

void DateStateBase::setDisplayMode(int value)
{
    // An explicit write detaches the initialDisplayMode binding, even for the same value.
    m_explicitDisplayMode = true;
    updateDisplayMode(value);
}

void DateStateBase::updateDisplayMode(int value)
{
    if (m_displayMode == value)
        return;
    m_displayMode = value;
    if (m_initialized)
        showMonth(selectionStart());
    emit displayModeChanged();
}

void DateStateBase::setDisplayedMonthMillis(qreal value)
{
    const auto date = dateUtc::calendarDay(value);
    if (!date.isValid()) return;
    const auto month = monthStart(date);
    if (m_displayedMonthMillis == month)
        return;
    m_displayedMonthMillis = month;
    emit displayedMonthMillisChanged();
}

void DateStateBase::setYearRange(const QVariant &value)
{
    if (value.value<QObject *>() || m_yearRange == value)
        return;
    m_yearRange = value;
    emit yearRangeChanged();
}

void DateStateBase::setSelectableDates(SelectableDates *value)
{
    if (m_selectableDates == value)
        return;
    disconnect(m_selectableDatesDestroyed);
    m_selectableDates = value;
    if (value) {
        m_selectableDatesDestroyed = connect(value, &QObject::destroyed, this, [this] {
            m_selectableDates = nullptr;
            emit selectableDatesChanged();
        });
    }
    emit selectableDatesChanged();
}

void DateStateBase::setLocale(const QVariant &value)
{
    if (value.value<QObject *>() || m_locale == value)
        return;
    m_locale = value;
    emit localeChanged();
}

} // namespace md3e
