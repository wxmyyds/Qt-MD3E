#include "DateCalendar_p.h"

#include "../Button/ButtonSurface.h"
#include "../Checkbox/InkDrawing.h"

#include <QQmlContext>

namespace md3e {

// Native subitems have no context of their own. Resolve Qt's attached
// accessibility properties in the enclosing picker's context, when present.
void exposeCalendarButton(ButtonInput *button, DateCalendarBase *root)
{
    auto *context = qmlContext(root);
    if (!context || !context->isValid()) return;
    const QQmlProperty role(button, QStringLiteral("Accessible.role"), context);
    if (!role.isValid()) return;
    role.write(int(QAccessible::Button));
    message::attached(button, "Accessible.focusable", true, root);
    auto *actions = role.object();
    const auto press = actions->metaObject()->indexOfSignal("pressAction()");
    const auto click = button->metaObject()->indexOfMethod("click()");
    if (press >= 0 && click >= 0)
        QObject::connect(actions, actions->metaObject()->method(press), button, button->metaObject()->method(click),
                         Qt::UniqueConnection);
}

CalendarCell::CalendarCell(DateCalendarPrivate *calendar, QQuickItem *parent, bool year)
    : ButtonInput(parent), m_calendar(calendar), m_year(year), m_label(new DateText(this))
{
    background()->setAnimateSurface(false);
    background()->setTokens(calendar->spec);
    m_label->setHorizontalAlignment(Qt::AlignHCenter);
    if (calendar->range) {
        m_band = new InkRect(this, QStringLiteral("dateRangeBand"));
        m_band->setZ(-2);
    }
    exposeCalendarButton(this, calendar->root);
    message::attached(m_label, "Accessible.ignored", true, calendar->root);
    connect(this, &ButtonInput::clicked, calendar, [this] {
        if (m_year) {
            m_calendar->setMonth(m_date);
            m_calendar->setYears(false);
        } else {
            m_calendar->pick(m_date);
        }
    });
    connect(this, &ButtonInput::visualFocusChanged, calendar, [this] {
        if (visualFocus()) m_calendar->reveal(this);
    });
    connect(this, &QQuickItem::enabledChanged, calendar, [this] { styleCell(); });
    connect(m_label, &DateText::colorChanged, this, &CalendarCell::inkColorChanged);
}

qreal CalendarCell::millis() const { return DateCalendarPrivate::millis(m_date); }

void CalendarCell::bind(const QDate &date)
{
    const bool changed = date != m_date;
    m_date = date;
    const auto *c = m_calendar;
    const QString label = QString::number(m_year ? date.year() : date.day());
    if (changed || objectName().isEmpty()) {
        setObjectName(m_year ? QStringLiteral("dateYear-") + label
            : c->range ? QStringLiteral("rangeDay-") + QString::number(qint64(millis())) : QStringLiteral("day-") + label);
        m_label->setText(label);
        emit textChanged();
    }
    setEnabled(c->allowed(date, m_year));
    const auto size = m_year ? QSizeF(c->metric("yearWidth"), c->metric("yearHeight")) : QSizeF(c->cell(), c->cell());
    setSize(size);
    const qreal indicator = m_year ? height() : c->metric("indicator");
    const qreal inset = m_year ? 0 : (width() - indicator) / 2;
    setBackgroundInsets({inset, inset, inset, inset});
    background()->setTargetShape(indicator / 2);
    m_label->setSize(size);
    m_label->setFont(Typography::instance()->bodyLarge()->font());
    const bool selected = m_year ? date.year() == c->month.year() : date == c->start || date == c->end;
    if (m_selected != selected) {
        m_selected = selected;
        emit selectionChanged();
    }
    styleCell();
    message::attached(this, "Accessible.selected", selected, c->root);
    message::attached(this, "Accessible.name", m_year ? label : calendar::formatDate(c->format(), millis(), c->locale, true), c->root);
}

void CalendarCell::styleCell()
{
    if (!m_date.isValid()) return;
    auto *p = m_calendar->palette();
    const bool current = m_year ? m_date.year() == m_calendar->today.year() : m_date == m_calendar->today;
    const bool enabled = isEnabled();
    const bool between = m_band && m_calendar->start.isValid() && m_calendar->end.isValid()
        && m_calendar->start <= m_date && m_date <= m_calendar->end;
    if (m_band) {
        const qreal height = m_calendar->metric("indicator");
        m_band->setVisible(between && m_calendar->start != m_calendar->end);
        m_band->setColor(p->dayInSelectionRangeContainerColor());
        m_band->setSize({m_selected ? width() / 2 : width(), height});
        const bool right = (m_date == m_calendar->start) != m_calendar->rtl();
        m_band->setPosition({m_selected && right ? width() / 2 : 0, (this->height() - height) / 2});
    }
    QColor ink, fill = Qt::transparent;
    if (m_year) {
        if (m_selected) {
            ink = enabled ? p->selectedYearContentColor() : p->disabledSelectedYearContentColor();
            fill = enabled ? p->selectedYearContainerColor() : p->disabledSelectedYearContainerColor();
        } else {
            ink = !enabled ? p->disabledYearContentColor() : current ? p->currentYearContentColor() : p->yearContentColor();
        }
    } else if (m_selected) {
        ink = enabled ? p->selectedDayContentColor() : p->disabledSelectedDayContentColor();
        fill = enabled ? p->selectedDayContainerColor() : p->disabledSelectedDayContainerColor();
    } else {
        ink = !enabled ? p->disabledDayContentColor() : between ? p->dayInSelectionRangeContentColor()
            : current ? p->todayContentColor() : p->dayContentColor();
    }
    m_label->setColor(ink);
    background()->setColor(fill);
    background()->setBorder(current && !m_selected ? m_calendar->metric("outlineWidth") : 0, p->todayDateBorderColor());
    background()->setRippleColor(ink);
    background()->setStateLayerColor(ink);
}

CalendarMonth::CalendarMonth(DateCalendarPrivate *calendar, QQuickItem *parent)
    : QQuickItem(parent), m_calendar(calendar), m_heading(calendar->range ? new DateText(this) : nullptr)
{
    if (!m_heading)
        setObjectName(QStringLiteral("dateMonthGrid"));
}

void CalendarMonth::bind(const QDate &month)
{
    const auto *c = m_calendar;
    const auto side = c->cell();
    const auto offset = c->offset(month);
    const auto count = month.daysInMonth();
    const qreal top = m_heading ? 40 : 0;
    const int rows = m_heading ? (offset + count + 6) / 7 : 6;
    setSize({side * 7, top + side * rows});
    if (m_heading) {
        m_heading->setPosition({12, 0});
        m_heading->setSize({qMax<qreal>(0, width() - 24), top});
        m_heading->setHorizontalAlignment(c->rtl() ? Qt::AlignRight : Qt::AlignLeft);
        m_heading->setFont(Typography::instance()->titleSmall()->font());
        m_heading->setText(c->monthLabel(month));
        m_heading->setColor(c->palette()->subheadContentColor());
        message::attached(m_heading, "Accessible.role", int(QAccessible::Heading), c->root);
        message::attached(m_heading, "Accessible.name", m_heading->text(), c->root);
    }
    for (int i = 0; i < int(m_days.size()); ++i) {
        auto *&button = m_days[i];
        if (i >= count) {
            if (button) {
                button->setVisible(false);
                button->setObjectName({});
            }
            continue;
        }
        if (!button) button = new CalendarCell(m_calendar, this, false);
        const int column = (i + offset) % 7;
        button->setPosition({(c->rtl() ? 6 - column : column) * side, top + ((i + offset) / 7) * side});
        button->bind(month.addDays(i));
        button->setVisible(true);
    }
}

} // namespace md3e
