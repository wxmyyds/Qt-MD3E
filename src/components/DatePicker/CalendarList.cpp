#include "CalendarList.h"

#include "DateCalendar_p.h"
#include "../DropdownMenuPopup/MenuViewport.h"
#include "../HorizontalDivider/HorizontalDivider.h"

#include <QScopedValueRollback>
#include <algorithm>

namespace md3e {
namespace {
constexpr int cycleMonths = 400 * 12; // The Gregorian weekday pattern repeats every 400 years.
constexpr qreal yearRow = 52;
}

CalendarList::CalendarList(DateCalendarPrivate *calendar)
    : QQuickItem(calendar->root), m_calendar(calendar), m_view(new message::Viewport(this, false)),
      m_divider(calendar->range ? nullptr : new HorizontalDivider(this))
{
    setObjectName(calendar->range ? QStringLiteral("dateRangeMonthList") : QStringLiteral("dateYearGrid"));
    connect(m_view, &message::Viewport::contentYChanged, this, &CalendarList::scrolled);
    connect(m_view, &message::Viewport::movingChanged, this, &CalendarList::movingChanged);
    connect(m_view, &message::Viewport::extentChanged, this, &CalendarList::extentChanged);
    connect(this, &QQuickItem::visibleChanged, this, [this] {
        if (!isVisible()) m_view->cancel();
    });
}

CalendarList::~CalendarList()
{
    disconnect(this, nullptr, this, nullptr);
    disconnect(m_view, nullptr, this, nullptr);
}

qreal CalendarList::contentY() const { return m_view->contentY(); }
qreal CalendarList::contentHeight() const { return m_view->contentHeight(); }
bool CalendarList::moving() const { return m_view->moving(); }
void CalendarList::setContentY(qreal value) { m_view->setContentY(value); }

int CalendarList::indexOf(const QDate &date) const
{
    const int year = date.year() - m_first;
    return m_calendar->range ? year * 12 + date.month() - 1 : year;
}

qreal CalendarList::top(int index) const
{
    if (!m_calendar->range) return (index / 3) * yearRow;
    return (index / cycleMonths) * m_offsets.last() + m_offsets.at(index % cycleMonths);
}

int CalendarList::indexAt(qreal x, qreal y) const
{
    if (!m_count || y < 0 || y >= contentHeight() || x < 0 || x >= width()) return -1;
    if (m_calendar->range) {
        const auto cycles = int(y / m_offsets.last());
        const auto offset = y - cycles * m_offsets.last();
        const auto it = std::upper_bound(m_offsets.cbegin(), m_offsets.cend(), offset);
        return cycles * cycleMonths + int(it - m_offsets.cbegin()) - 1;
    }
    const int column = int(3 * x / width());
    const int index = 3 * int(y / yearRow) + (m_calendar->rtl() ? 2 - column : column);
    return index < m_count ? index : -1;
}

QQuickItem *CalendarList::itemAt(qreal x, qreal y) const { return itemAtIndex(indexAt(x, y)); }
QQuickItem *CalendarList::itemAtIndex(int index) const { return m_items.value(index); }

void CalendarList::positionViewAtIndex(int index, int mode)
{
    if (index < 0 || index >= m_count) return;
    m_view->cancel();
    const auto row = m_calendar->range ? top(index + 1) - top(index) : yearRow;
    const auto delta = mode == 1 ? (height() - row) / 2 : mode == 2 ? height() - row : 0;
    setContentY(top(index) - delta);
}

void CalendarList::measure()
{
    m_offsets = {0};
    QDate month(m_first, 1, 1);
    for (int i = 0; i < qMin(m_count, cycleMonths); ++i) {
        const auto rows = (m_calendar->offset(month) + month.daysInMonth() + 6) / 7;
        m_offsets.append(m_offsets.last() + 40 + rows * m_cell);
        month = month.addMonths(1);
    }
}

void CalendarList::sync(QSizeF size, bool active)
{
    QScopedValueRollback guard(m_syncing, true);
    auto *c = m_calendar;
    setVisible(active);
    setSize(size);
    const int count = active ? (c->last - c->first + 1) * (c->range ? 12 : 1) : 0;
    const bool changed = m_first != c->first || m_count != count || m_cell != c->cell()
        || m_weekStart != c->locale.firstDayOfWeek();
    m_first = c->first;
    m_count = count;
    m_cell = c->cell();
    m_weekStart = c->locale.firstDayOfWeek();
    if (changed && c->range) measure();
    if (m_divider) m_divider->setColor(c->palette()->dividerColor());
    const qreal extent = c->range ? top(count) : ((count + 2) / 3) * yearRow;
    m_view->setExtent(size, extent, c->rtl());
    if (active && !m_publishing && (changed || m_month != c->month))
        positionViewAtIndex(indexOf(c->month), c->range ? 0 : 1);
    m_month = c->month;
    populate(true);
}

void CalendarList::populate(bool refresh)
{
    auto *c = m_calendar;
    int begin = 0, end = 0;
    if (m_count && height() > 0 && width() > 0) {
        if (c->range) {
            begin = qMax(0, indexAt(0, contentY()));
            end = begin;
            while (end < m_count && top(end) < contentY() + height()) ++end;
        } else {
            begin = int(contentY() / yearRow) * 3;
            end = qMin(m_count, qCeil((contentY() + height()) / yearRow) * 3);
        }
    }
    for (auto it = m_items.begin(); it != m_items.end();) {
        if (it.key() >= begin && it.key() < end) {
            ++it;
            continue;
        }
        // A key press can move focus into another month while its previous
        // button is still dispatching that press. Retire the old block later.
        auto *block = it.value();
        it = m_items.erase(it);
        block->setVisible(false);
        block->setParentItem(nullptr);
        block->setParent(nullptr);
        block->deleteLater();
    }
    for (int i = begin; i < end; ++i) {
        auto *&block = m_items[i];
        if (block && !refresh) continue;
        if (c->range) {
            if (!block) block = new CalendarMonth(c, m_view->contentItem());
            block->setY(top(i));
            static_cast<CalendarMonth *>(block)->bind(QDate(m_first + i / 12, i % 12 + 1, 1));
        } else {
            if (!block) {
                block = new QQuickItem(m_view->contentItem());
                new CalendarCell(c, block, true);
            }
            const qreal column = width() / 3;
            block->setPosition({(c->rtl() ? 2 - i % 3 : i % 3) * column, top(i)});
            block->setSize({column, yearRow});
            auto *button = static_cast<CalendarCell *>(block->childItems().first());
            button->bind(QDate(m_first + i, c->month.month(), 1));
            button->setPosition({(column - button->width()) / 2, (yearRow - button->height()) / 2});
        }
        if (auto *next = m_items.value(i + 1)) block->stackBefore(next);
    }
}

void CalendarList::scrolled()
{
    if (!m_syncing) {
        populate(false);
        const int index = indexAt(width() / 2, contentY() + .5);
        if (m_calendar->range && index >= 0 && index != indexOf(m_calendar->month)) {
            QScopedValueRollback guard(m_publishing, true);
            m_calendar->setMonth(QDate(m_first + index / 12, index % 12 + 1, 1));
        }
    }
    emit contentYChanged();
}

CalendarCell *CalendarList::locate(const QDate &date)
{
    const int index = indexOf(date);
    if (!m_items.contains(index)) positionViewAtIndex(index, m_calendar->range ? 0 : 1);
    auto *block = m_items.value(index);
    if (!block) return nullptr;
    return m_calendar->range ? static_cast<CalendarMonth *>(block)->day(date.day())
                             : static_cast<CalendarCell *>(block->childItems().first());
}

} // namespace md3e
