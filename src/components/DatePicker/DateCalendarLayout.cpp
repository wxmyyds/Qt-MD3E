#include "DateCalendar_p.h"

#include "CalendarList.h"
#include "DateInput.h"
#include "../Button/ButtonRow.h"
#include "../Button/ButtonStyle.h"
#include "../Checkbox/InkDrawing.h"
#include "../DatePickerDefaults/DatePickerDefaults.h"
#include "../DateRangePickerDefaults/DateRangePickerDefaults.h"
#include "../HorizontalDivider/HorizontalDivider.h"
#include "../IconButton/IconButton.h"
#include "../TextButton/TextButton.h"
#include "MaterialSymbol.h"

#include <QQmlContext>
#include <QScopedValueRollback>

namespace md3e {
namespace {

template<class T> void append(T *button, QQuickItem *item)
{
    item->setParent(button);
    auto list = button->content();
    list.append(&list, item);
}

IconButton *makeButton(QQuickItem *parent, DateCalendarBase *root, const QString &name, MaterialSymbol *&icon)
{
    auto *button = new IconButton(parent);
    button->setObjectName(name);
    icon = new MaterialSymbol;
    append(button, icon);
    exposeCalendarButton(button, root);
    message::attached(icon, "Accessible.ignored", true, root);
    return button;
}

} // namespace

void DateCalendarPrivate::initialize()
{
    if (m_header) return;
    message::attached(root, "Accessible.role", int(QAccessible::Grouping));
    message::attached(root, "LayoutMirroring.childrenInherit", true);
    direction.bind();
    m_surface = new InkRect(root, QStringLiteral("datePickerContainer"));
    m_header = new QQuickItem(root);
    m_header->setObjectName(QStringLiteral("datePickerHeader"));
    m_title = new message::Slot(m_header, QStringLiteral("datePickerTitle"));
    m_headline = new message::Slot(m_header, QStringLiteral("datePickerHeadline"));
    m_toggle = makeButton(m_header, root, QStringLiteral("dateModeToggle"), m_modeIcon);
    connect(m_toggle, &ButtonInput::clicked, this, [this] {
        if (state) state->setDisplayMode(input ? DisplayMode::Picker : DisplayMode::Input);
    });
    m_divider = new HorizontalDivider(m_header);
    connect(m_title, &message::Slot::itemChanged, this, &DateCalendarPrivate::layout);
    connect(m_headline, &message::Slot::itemChanged, this, &DateCalendarPrivate::layout);
    watchDialog();
    updateSlots();
    refresh();
}

void DateCalendarPrivate::watchDialog()
{
    button::clearConnections(m_hostLinks);
    m_dialog = nullptr;
    for (auto *host = static_cast<QQuickItem *>(root); host; host = host->parentItem()) {
        m_hostLinks << connect(host, &QQuickItem::parentChanged, this, &DateCalendarPrivate::watchDialog);
        if (auto *dialog = host->property("_datePickerDialog").value<QObject *>()) {
            m_dialog = dialog;
            const auto observe = [this, dialog](const char *name, const char *slot) {
                const QQmlProperty p(dialog, QString::fromLatin1(name));
                if (p.hasNotifySignal()) {
                    m_hostLinks << connect(dialog, p.property().notifySignal(), this,
                                           metaObject()->method(metaObject()->indexOfSlot(slot)));
                }
            };
            observe("shape", "updateSurface()");
            observe("colors", "watchDialog()");
            if (auto *ink = dialog->property("colors").value<DatePickerColors *>())
                m_hostLinks << connect(ink, &DatePickerColors::containerColorChanged, this, &DateCalendarPrivate::updateSurface);
            break;
        }
    }
    updateSurface();
}

void DateCalendarPrivate::updateSurface()
{
    const auto color = palette()->containerColor();
    auto *outer = m_dialog ? m_dialog->property("colors").value<DatePickerColors *>() : nullptr;
    const qreal radius = m_dialog ? m_dialog->property("shape").toReal() : 0;
    m_surface->setColor(color);
    m_surface->setCorners({radius, radius, 0, 0});
    m_surface->setVisible(!outer || outer->containerColor() != color);
}

void DateCalendarPrivate::setSlot(bool summary, QQmlComponent *source)
{
    auto &link = m_sourceLinks[summary];
    disconnect(link);
    (summary ? headline : title).set(root, source);
    if (source) {
        link = connect(source, &QObject::destroyed, this, [this, summary] {
            if (auto *host = summary ? m_headline : m_title) host->install(nullptr);
            updateSlots();
            if (summary) emit root->headlineChanged();
            else emit root->titleChanged();
        });
    }
    updateSlots();
}

void DateCalendarPrivate::updateSlots()
{
    if (!m_header) return;
    m_title->load(title);
    if (!title && !m_title->item()) {
        DateHeaderText *label = range ? static_cast<DateHeaderText *>(new DateRangePickerTitle) : new DatePickerTitle;
        label->setElide(Qt::ElideRight);
        m_title->install(label);
    }
    m_headline->load(headline);
    if (!headline && !m_headline->item()) {
        DateHeadline *label = range ? static_cast<DateHeadline *>(new DateRangePickerHeadline) : new DatePickerHeadline;
        m_headline->install(label);
    }
    updateHeader();
    layout();
}

void DateCalendarPrivate::updateHeader()
{
    auto *p = palette();
    const int mode = input ? DisplayMode::Input : DisplayMode::Picker;
    const int align = rtl() ? Qt::AlignRight : Qt::AlignLeft;
    if (!title && m_title->item()) {
        auto *label = static_cast<DateHeaderText *>(m_title->item());
        label->setHorizontalAlignment(align);
        label->setDisplayMode(mode);
        label->setColor(p->titleContentColor());
        label->expose(root);
    }
    if (!headline && m_headline->item()) {
        auto *label = static_cast<DateHeadline *>(m_headline->item());
        label->setHorizontalAlignment(align);
        label->setDisplayMode(mode);
        label->setColor(p->headlineContentColor());
        label->setDateFormatter(format());
        label->setLocale(locale);
        const auto value = [](const QDate &date) {
            return date.isValid() ? QVariant(millis(date)) : QVariant::fromValue(nullptr);
        };
        if (range) {
            auto *summary = static_cast<DateRangePickerHeadline *>(label);
            summary->setSelectedStartDateMillis(value(start));
            summary->setSelectedEndDateMillis(value(end));
        } else {
            static_cast<DatePickerHeadline *>(label)->setSelectedDateMillis(value(start));
        }
        label->expose(root);
    }
    m_toggle->colors()->setContentColor(p->navigationContentColor());
    m_modeIcon->setText(input ? QStringLiteral("calendar_today") : QStringLiteral("edit"));
    message::attached(m_toggle, "Accessible.name", input ? tr("Switch to calendar mode") : tr("Switch to text input mode"), root);
    m_divider->setColor(p->dividerColor());
}

void DateCalendarPrivate::createCalendar()
{
    if (!range) {
        m_navigation = new QQuickItem(root);
        m_navigation->setObjectName(QStringLiteral("dateMonthNav"));
        m_yearMenu = new TextButton(m_navigation);
        m_yearMenu->setObjectName(QStringLiteral("dateYearMenuButton"));
        m_monthText = new DateText;
        m_arrow = new MaterialSymbol;
        m_arrow->setIconSize(18);
        append(m_yearMenu, m_monthText);
        append(m_yearMenu, m_arrow);
        exposeCalendarButton(m_yearMenu, root);
        connect(m_yearMenu, &TextButton::resolvedContentColorChanged, this, [this] {
            m_monthText->setColor(m_yearMenu->resolvedContentColor());
        });
        connect(m_yearMenu, &ButtonInput::clicked, this, [this] { setYears(!years); });
        m_prev = makeButton(m_navigation, root, QStringLiteral("datePrevMonth"), m_previousIcon);
        m_next = makeButton(m_navigation, root, QStringLiteral("dateNextMonth"), m_nextIcon);
        connect(m_prev, &ButtonInput::clicked, this, [this] { setMonth(month.addMonths(-1)); });
        connect(m_next, &ButtonInput::clicked, this, [this] { setMonth(month.addMonths(1)); });
    }
    m_weekdays = new QQuickItem(root);
    m_weekdays->setObjectName(QStringLiteral("dateWeekdays"));
    for (auto *&day : m_week) {
        day = new DateText(m_weekdays);
        day->setHorizontalAlignment(Qt::AlignHCenter);
        message::attached(day, "Accessible.role", int(QAccessible::ColumnHeader), root);
    }
    if (range) list = new CalendarList(this);
    else single = new CalendarMonth(this, root);
}

void DateCalendarPrivate::updateCalendar()
{
    if (!m_weekdays) return;
    auto *p = palette();
    if (!range) {
        m_navigation->setVisible(!input);
        m_prev->setVisible(!years);
        m_next->setVisible(!years);
        m_prev->setEnabled(month > QDate(first, 1, 1));
        m_next->setEnabled(month < QDate(last, 12, 1));
        m_prev->colors()->setContentColor(p->navigationContentColor());
        m_next->colors()->setContentColor(p->navigationContentColor());
        m_previousIcon->setText(rtl() ? QStringLiteral("chevron_right") : QStringLiteral("chevron_left"));
        m_nextIcon->setText(rtl() ? QStringLiteral("chevron_left") : QStringLiteral("chevron_right"));
        m_arrow->setText(years ? QStringLiteral("arrow_drop_up") : QStringLiteral("arrow_drop_down"));
        m_yearMenu->colors()->setContentColor(p->subheadContentColor());
        if (auto *row = qobject_cast<ButtonRow *>(m_yearMenu->content().object)) row->setMirrored(rtl());
        m_monthText->setText(monthLabel(month));
        m_monthText->setColor(m_yearMenu->resolvedContentColor());
        m_monthText->setFont(Typography::instance()->labelLarge()->font());
        message::attached(m_yearMenu, "Accessible.name", m_monthText->text(), root);
        message::attached(m_yearMenu, "Accessible.expanded", years, root);
        message::attached(m_prev, "Accessible.name", tr("Previous month"), root);
        message::attached(m_next, "Accessible.name", tr("Next month"), root);
        if (years && !list) list = new CalendarList(this);
        single->setVisible(!input && !years);
        if (!input && !years) single->bind(month);
    }
    m_weekdays->setVisible(!input && !years);
    for (int i = 0; i < 7; ++i) {
        const int day = ((int(locale.firstDayOfWeek()) - 1 + i) % 7) + 1;
        m_week[i]->setText(locale.dayName(day, QLocale::NarrowFormat));
        m_week[i]->setColor(p->weekdayContentColor());
        m_week[i]->setFont(Typography::instance()->bodyLarge()->font());
        message::attached(m_week[i], "Accessible.name", locale.dayName(day, QLocale::LongFormat), root);
    }
}

void DateCalendarPrivate::layout()
{
    if (!fields || m_relayout) return;
    QScopedValueRollback guard(m_relayout, true);
    const qreal header = metric(range ? "rangeHeader" : "header");
    const qreal side = cell();
    const qreal gridWidth = 7 * side;
    const qreal calendarHeight = range ? 360 : 388;
    root->setImplicitWidth(metric("width"));
    root->setImplicitHeight(header + (input ? 116 : calendarHeight));
    const qreal minimum = input || (!range && !years) ? root->implicitHeight()
        : header + (range ? 80 + side : 56 + 52);
    message::attached(root, "Layout.minimumWidth", 280.);
    message::attached(root, "Layout.minimumHeight", minimum);
    const qreal w = root->width();
    const qreal margin = metric("margin");
    const qreal contentWidth = qMax<qreal>(0, w - 48);
    const qreal headlineWidth = qMax<qreal>(0, contentWidth - (toggleVisible ? 40 : 0));
    m_surface->setSize(root->size());
    m_header->setSize({w, header});
    m_title->setPosition({24, 16});
    m_title->constrain(contentWidth, true);
    m_headline->setPosition({rtl() ? w - 24 - headlineWidth : 24, header - 52});
    m_headline->constrain(headlineWidth, true);
    m_headline->setHeight(40);
    if (m_headline->item()) m_headline->item()->setHeight(40);
    m_toggle->setVisible(toggleVisible);
    m_toggle->setPosition({rtl() ? margin : w - margin - m_toggle->width(), header - 56});
    m_divider->setY(header - m_divider->height());
    fields->setPosition({24, header + 16});
    fields->setVisible(input);
    fields->arrange(contentWidth);
    if (!m_weekdays) return;
    const qreal left = (w - gridWidth) / 2;
    const qreal weekY = header + (range ? 0 : 56);
    if (m_navigation) {
        m_navigation->setSize({w, 56});
        m_navigation->setY(header);
        const auto place = [this, w](QQuickItem *button, qreal x) {
            button->setPosition({rtl() ? w - x - button->width() : x, (56 - button->height()) / 2});
        };
        place(m_yearMenu, margin);
        place(m_next, w - margin - m_next->width());
        place(m_prev, w - margin - m_next->width() - m_prev->width());
    }
    m_weekdays->setSize({gridWidth, 40});
    m_weekdays->setPosition({left, weekY});
    for (int i = 0; i < 7; ++i) {
        m_week[i]->setSize({side, 40});
        m_week[i]->setX((rtl() ? 6 - i : i) * side);
    }
    if (single) single->setPosition({left, weekY + 40});
    if (list) {
        const qreal top = weekY + (range ? 40 : 0);
        list->setPosition({left, top});
        list->sync({gridWidth, qMax<qreal>(0, root->height() - top)}, !input && (range || years));
    }
}

} // namespace md3e
