#include "DateCalendar_p.h"

#include "CalendarList.h"
#include "DateInput.h"
#include "../Button/ButtonStyle.h"
#include "../DatePickerState/DatePickerState.h"
#include "../DatePickerState/DateUtc_p.h"
#include "../DateRangePickerState/DateRangePickerState.h"

#include <QKeyEvent>
#include <QQuickWindow>
#include <QScopedValueRollback>

namespace md3e {

DateCalendarBase::DateCalendarBase(bool range, QQuickItem *parent)
    : QQuickItem(parent), d(std::make_unique<DateCalendarPrivate>(this, range))
{
    setFlag(ItemIsFocusScope);
    setImplicitSize(d->metric("width"), d->metric(range ? "rangeHeader" : "header") + (range ? 360 : 388));
}

DateCalendarBase::~DateCalendarBase() = default;

void DateCalendarBase::classBegin()
{
    QQuickItem::classBegin();
    d->ready = false;
}

void DateCalendarBase::componentComplete()
{
    QQuickItem::componentComplete();
    d->ready = true;
    d->initialize();
}

void DateCalendarBase::geometryChange(const QRectF &geometry, const QRectF &previous)
{
    QQuickItem::geometryChange(geometry, previous);
    if (geometry.size() != previous.size()) d->layout();
}

void DateCalendarBase::keyPressEvent(QKeyEvent *event)
{
    auto *focus = window() ? window()->activeFocusItem() : nullptr;
    if (auto *cell = qobject_cast<CalendarCell *>(focus); cell && isAncestorOf(cell)) {
        event->ignore();
        d->navigate(cell, event);
        if (event->isAccepted()) return;
    }
    QQuickItem::keyPressEvent(event);
}

DateStateBase *DateCalendarBase::calendarState() const { return d->state; }
void DateCalendarBase::setCalendarState(DateStateBase *value) { d->setState(value); }
bool DateCalendarBase::inputMode() const { return d->input; }
bool DateCalendarBase::yearMode() const { return d->years; }
int DateCalendarBase::firstYear() const { return d->first; }
int DateCalendarBase::lastYear() const { return d->last; }
int DateCalendarBase::displayedYear() const { return d->month.year(); }
int DateCalendarBase::displayedMonth0() const { return d->month.month() - 1; }
DatePickerColors *DateCalendarBase::colors() const { return d->colors; }
DatePickerFormatter *DateCalendarBase::dateFormatter() const { return d->formatter; }
QQmlComponent *DateCalendarBase::title() const { return d->title; }
QQmlComponent *DateCalendarBase::headline() const { return d->headline; }
bool DateCalendarBase::showModeToggle() const { return d->toggleVisible; }

void DateCalendarBase::setColors(DatePickerColors *value)
{
    if (colors() == value) return;
    d->watchColors(value);
    d->refresh();
    emit colorsChanged();
}

void DateCalendarBase::setDateFormatter(DatePickerFormatter *value)
{
    if (dateFormatter() == value) return;
    if (dateFormatter()) disconnect(dateFormatter(), nullptr, d.get(), nullptr);
    d->formatter.set(this, value);
    if (value) {
        message::observe(value, d.get(), "refresh()");
        connect(value, &QObject::destroyed, d.get(), [this] {
            d->refresh();
            emit dateFormatterChanged();
        });
    }
    d->refresh();
    emit dateFormatterChanged();
}

void DateCalendarBase::setTitle(QQmlComponent *value)
{
    if (title() == value) return;
    d->setSlot(false, value);
    emit titleChanged();
}

void DateCalendarBase::setHeadline(QQmlComponent *value)
{
    if (headline() == value) return;
    d->setSlot(true, value);
    emit headlineChanged();
}

void DateCalendarBase::setShowModeToggle(bool value)
{
    if (showModeToggle() == value) return;
    d->toggleVisible = value;
    d->layout();
    emit showModeToggleChanged();
}

DateCalendarPrivate::DateCalendarPrivate(DateCalendarBase *owner, bool isRange)
    : root(owner), range(isRange), spec(Appearance::instance()->datePicker()), direction(root),
      defaultColors(new DatePickerColors(root)), defaultFormatter(new DatePickerFormatter(root))
{
    formatter.set(root, defaultFormatter);
    watchColors(defaultColors);
    connect(Appearance::instance(), &Appearance::tokensChanged, this, &DateCalendarPrivate::refresh);
    connect(&direction, &message::Direction::changed, this, &DateCalendarPrivate::refresh);
}

void DateCalendarPrivate::watchColors(DatePickerColors *value)
{
    if (colors) {
        disconnect(colors, nullptr, this, SLOT(refresh()));
        disconnect(colors, &QObject::destroyed, this, nullptr);
    }
    colors.set(root, value);
    message::observe(value, this, "refresh()");
    if (value) {
        connect(value, &QObject::destroyed, this, [this] {
            refresh();
            emit root->colorsChanged();
        });
    }
}

void DateCalendarPrivate::setState(DateStateBase *value)
{
    if (state) disconnect(state, nullptr, this, nullptr);
    state.set(root, value);
    if (value) {
        connect(value, &DateStateBase::selectionStartChanged, this, &DateCalendarPrivate::syncSelection);
        if (range) {
            connect(static_cast<DateRangePickerState *>(value), &DateRangePickerState::selectedEndDateMillisChanged,
                    this, &DateCalendarPrivate::syncSelection);
        }
        connect(value, &DateStateBase::displayedMonthMillisChanged, this, &DateCalendarPrivate::refresh);
        connect(value, &DateStateBase::displayModeChanged, this, &DateCalendarPrivate::refresh);
        connect(value, &DateStateBase::yearRangeChanged, this, &DateCalendarPrivate::constraintsChanged);
        connect(value, &DateStateBase::localeChanged, this, &DateCalendarPrivate::refresh);
        connect(value, &DateStateBase::selectableDatesChanged, this, [this] {
            watchSelectable();
            if (fields) fields->revalidate();
        });
        connect(value, &QObject::destroyed, this, &DateCalendarPrivate::watchSelectable);
    }
    watchSelectable();
    if (ready && !m_header) initialize();
    if (fields) fields->restore();
}

void DateCalendarPrivate::watchSelectable()
{
    if (m_selectable) disconnect(m_selectable, nullptr, this, nullptr);
    m_selectable = state ? state->selectableDates() : nullptr;
    message::observe(m_selectable, this, "constraintsChanged()");
    refresh();
}

void DateCalendarPrivate::constraintsChanged()
{
    refresh();
    if (fields) fields->revalidate();
}

void DateCalendarPrivate::syncSelection()
{
    const QDate oldStart = start, oldEnd = end;
    refresh();
    if (fields) fields->restore();
    if ((start != oldStart || end != oldEnd) && !headline && m_headline && m_headline->isVisible()
        && QAccessible::isActive()) {
        auto *item = m_headline->item();
        if (!item) return;
        QAccessibleAnnouncementEvent announcement(item, item->property("text").toString());
        announcement.setPoliteness(QAccessible::AnnouncementPoliteness::Polite);
        QAccessible::updateAccessibility(&announcement);
    }
}

void DateCalendarPrivate::refresh()
{
    if (!ready || !m_header || m_updating) return;
    QScopedValueRollback guard(m_updating, true);
    const auto before = month;
    const auto oldFirst = first, oldLast = last;
    const bool wasInput = input;
    input = state && state->displayMode() == DisplayMode::Input;
    if (input && years) {
        years = false;
        emit root->yearModeChanged();
    }
    const auto bounds = state ? button::value(state->yearRange()).toMap() : QVariantMap{};
    // The Date state stores JS-compatible UTC milliseconds; keep arithmetic
    // inside the representable range of complete positive Gregorian years.
    first = qBound(1, bounds.value(QStringLiteral("first"), 1900).toInt(), 275759);
    last = qBound(first, bounds.value(QStringLiteral("last"), 2100).toInt(), 275759);
    locale = state ? state->locale().value<QLocale>() : QLocale();
    start = state ? dateUtc::calendarDay(state->selectionStart()) : QDate();
    DateStateBase *current = state;
    end = range && current ? dateUtc::calendarDay(static_cast<DateRangePickerState *>(current)->selectedEndDateMillis()) : QDate();
    const auto display = state ? dateUtc::calendarDay(state->displayedMonthMillis()) : today;
    month = qBound(QDate(first, 1, 1), monthOf(display.isValid() ? display : today), QDate(last, 12, 1));
    if (!fields) fields = new DateInput(this);
    if (wasInput != input) fields->restore();
    if (!input && !m_weekdays) createCalendar();
    updateSurface();
    updateHeader();
    updateCalendar();
    layout();
    if (wasInput != input) emit root->inputModeChanged();
    if (oldFirst != first || oldLast != last || before != month) emit root->calendarChanged();
}

void DateCalendarPrivate::setYears(bool visible)
{
    if (years == visible || range || input) return;
    years = visible;
    refresh();
    emit root->yearModeChanged();
}

int DateCalendarPrivate::offset(const QDate &date) const
{
    return (date.dayOfWeek() - locale.firstDayOfWeek() + 7) % 7;
}

QString DateCalendarPrivate::monthLabel(const QDate &date) const
{
    return calendar::formatMonth(format(), millis(date), locale);
}

bool DateCalendarPrivate::allowed(const QDate &date, bool year) const
{
    if (!state || !date.isValid() || date.year() < first || date.year() > last) return false;
    auto *filter = state->selectableDates();
    return !filter || (filter->isSelectableYear(date.year()) && (year || filter->isSelectableDate(millis(date))));
}

void DateCalendarPrivate::setMonth(const QDate &date)
{
    if (state && date.isValid())
        state->setDisplayedMonthMillis(millis(qBound(QDate(first, 1, 1), monthOf(date), QDate(last, 12, 1))));
}

void DateCalendarPrivate::pick(const QDate &date)
{
    if (!allowed(date)) return;
    DateStateBase *current = state;
    if (!range) {
        static_cast<DatePickerState *>(current)->setSelectedDateMillis(millis(date));
    } else {
        auto *rangeState = static_cast<DateRangePickerState *>(current);
        if (start.isValid() && !end.isValid() && date >= start)
            rangeState->setSelection(millis(start), millis(date));
        else
            rangeState->setSelection(millis(date), QVariant::fromValue(nullptr));
    }
}

void DateCalendarPrivate::navigate(CalendarCell *cell, QKeyEvent *event)
{
    if (!state || event->modifiers() & (Qt::ControlModifier | Qt::AltModifier | Qt::MetaModifier)) return;
    const bool year = cell->year();
    const int right = rtl() ? -1 : 1;
    int step = 0;
    QDate target = cell->date();
    switch (event->key()) {
    case Qt::Key_Left: step = -right; break;
    case Qt::Key_Right: step = right; break;
    case Qt::Key_Up: step = year ? -3 : -7; break;
    case Qt::Key_Down: step = year ? 3 : 7; break;
    case Qt::Key_Home: target = year ? QDate(first, month.month(), 1) : monthOf(target); break;
    case Qt::Key_End: target = year ? QDate(last, month.month(), 1) : monthOf(target).addDays(target.daysInMonth() - 1); break;
    case Qt::Key_PageUp:
    case Qt::Key_PageDown: {
        const int direction = event->key() == Qt::Key_PageUp ? -1 : 1;
        if (year) target = target.addYears(direction * 12);
        else target = target.addMonths(direction * (event->modifiers() & Qt::ShiftModifier ? 12 : 1));
        break;
    }
    default: return;
    }
    event->accept();
    if (step) {
        for (;;) {
            target = year ? target.addYears(step) : target.addDays(step);
            if (!target.isValid() || target.year() < first || target.year() > last || !state) return;
            if (!allowed(target, true)) {
                // Skip a rejected year in one jump, retaining the weekday for vertical movement.
                if (!year) {
                    const int remaining = step > 0 ? target.daysInYear() - target.dayOfYear() : target.dayOfYear() - 1;
                    target = target.addDays(remaining / qAbs(step) * step);
                }
                continue;
            }
            auto *filter = state ? state->selectableDates() : nullptr;
            if (year || !filter || filter->isSelectableDate(millis(target))) break;
        }
    } else if (!allowed(target, year)) {
        return;
    }
    if (!year && !range && monthOf(target) != month) setMonth(target);
    auto *button = year || range ? list->locate(target) : single->day(target.day());
    if (button) {
        button->forceActiveFocus(Qt::TabFocusReason);
        reveal(button);
    }
}

void DateCalendarPrivate::reveal(CalendarCell *cell)
{
    for (auto *view = cell->parentItem(); view; view = view->parentItem()) {
        if (view == list || view->property("contentHeight").toReal() <= view->height()
            || !view->property("contentY").isValid()) continue;
        const auto rect = cell->mapRectToItem(view, cell->boundingRect());
        const auto delta = rect.top() < 0 ? rect.top() : qMax<qreal>(0, rect.bottom() - view->height());
        if (delta != 0) view->setProperty("contentY", view->property("contentY").toReal() + delta);
    }
}

} // namespace md3e
