#pragma once

#include "DateCalendarBase.h"
#include "../Button/ButtonInput.h"
#include "../DatePickerDefaults/DateText.h"
#include "../TooltipBox/MessageItems.h"

#include <QDate>
#include <QTimeZone>
#include <array>

namespace md3e {

class CalendarList;
class CalendarMonth;
class DateInput;
class HorizontalDivider;
class IconButton;
class InkRect;
class MaterialSymbol;
class TextButton;

void exposeCalendarButton(ButtonInput *button, DateCalendarBase *root);

class CalendarCell final : public ButtonInput {
    Q_OBJECT
    Q_PROPERTY(bool isSelected READ selected NOTIFY selectionChanged)
    Q_PROPERTY(QColor inkColor READ inkColor NOTIFY inkColorChanged)
    Q_PROPERTY(QString text READ text NOTIFY textChanged)
    Q_PROPERTY(qreal utcMs READ millis NOTIFY textChanged)

  public:
    CalendarCell(DateCalendarPrivate *calendar, QQuickItem *parent, bool year);
    void bind(const QDate &date);
    bool selected() const { return m_selected; }
    QColor inkColor() const { return m_label->color(); }
    QString text() const { return m_label->text(); }
    qreal millis() const;
    QDate date() const { return m_date; }
    bool year() const { return m_year; }

  signals:
    void selectionChanged();
    void inkColorChanged();
    void textChanged();

  private:
    void styleCell();
    DateCalendarPrivate *const m_calendar;
    const bool m_year;
    DateText *const m_label;
    InkRect *m_band = nullptr;
    QDate m_date;
    bool m_selected = false;
};

class CalendarMonth final : public QQuickItem {
    Q_OBJECT
  public:
    CalendarMonth(DateCalendarPrivate *calendar, QQuickItem *parent);
    void bind(const QDate &month);
    CalendarCell *day(int number) const { return m_days.at(number - 1); }
  private:
    DateCalendarPrivate *const m_calendar;
    DateText *const m_heading;
    std::array<CalendarCell *, 31> m_days{};
};

class DateCalendarPrivate final : public QObject {
    Q_OBJECT
  public:
    DateCalendarPrivate(DateCalendarBase *owner, bool range);
    void initialize();
    void setState(DateStateBase *value);
    void watchColors(DatePickerColors *value);
    void watchSelectable();
    void setYears(bool visible);
    void setMonth(const QDate &date);
    void pick(const QDate &date);
    void navigate(CalendarCell *cell, QKeyEvent *event);
    void reveal(CalendarCell *cell);
    bool allowed(const QDate &date, bool year = false) const;
    int offset(const QDate &month) const;
    QString monthLabel(const QDate &month) const;
    void updateHeader();
    void setSlot(bool summary, QQmlComponent *source);
    void updateSlots();
    void layout();
    qreal metric(const char *name) const { return spec->property(name).toReal(); }
    qreal cell() const { return qMax<qreal>(1, metric("cell")); }
    bool rtl() const { return direction.rtl(); }
    static qreal millis(const QDate &date) { return date.startOfDay(QTimeZone::UTC).toMSecsSinceEpoch(); }
    static QDate monthOf(const QDate &date) { return QDate(date.year(), date.month(), 1); }
    DatePickerColors *palette() const { return colors ? static_cast<DatePickerColors *>(colors) : defaultColors; }
    DatePickerFormatter *format() const { return formatter ? static_cast<DatePickerFormatter *>(formatter) : defaultFormatter; }
    DateCalendarBase *const root;
    const bool range;
    QObject *const spec;
    message::Direction direction;
    DatePickerColors *const defaultColors;
    DatePickerFormatter *const defaultFormatter;
    button::Reference<DateStateBase> state;
    button::Reference<DatePickerColors> colors;
    button::Reference<DatePickerFormatter> formatter;
    button::Reference<QQmlComponent> title, headline;
    bool toggleVisible = true;
    bool years = false, input = false, ready = true;
    int first = 1900, last = 2100;
    QLocale locale;
    QDate today = QDate::currentDate();
    QDate month = monthOf(today), start, end;
    DateInput *fields = nullptr;
    CalendarMonth *single = nullptr;
    CalendarList *list = nullptr;

  public slots:
    void refresh();
    void constraintsChanged();
    void watchDialog();
    void updateSurface();

  private:
    void createCalendar();
    void updateCalendar();
    void syncSelection();
    bool m_updating = false, m_relayout = false;
    QPointer<SelectableDates> m_selectable;
    QPointer<QObject> m_dialog;
    QList<QMetaObject::Connection> m_hostLinks;
    std::array<QMetaObject::Connection, 2> m_sourceLinks;
    InkRect *m_surface = nullptr;
    QQuickItem *m_header = nullptr, *m_navigation = nullptr, *m_weekdays = nullptr;
    message::Slot *m_title = nullptr, *m_headline = nullptr;
    HorizontalDivider *m_divider = nullptr;
    IconButton *m_toggle = nullptr, *m_prev = nullptr, *m_next = nullptr;
    MaterialSymbol *m_modeIcon = nullptr, *m_previousIcon = nullptr, *m_nextIcon = nullptr, *m_arrow = nullptr;
    TextButton *m_yearMenu = nullptr;
    DateText *m_monthText = nullptr;
    std::array<DateText *, 7> m_week{};
};

} // namespace md3e
