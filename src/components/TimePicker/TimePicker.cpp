#include "TimePicker.h"
#include "TimeClockDial.h"
#include "TimePeriodSelector.h"
#include "../Button/ButtonSurface.h"
#include "../TimePickerDefaults/TimePickerDefaults.h"
#include "../TimePickerSelectionMode/TimePickerSelectionMode.h"
#include "../TooltipBox/MessageItems.h"

#include <QCoreApplication>
#include <QQmlContext>

namespace md3e {

TimePicker::TimePicker(QQuickItem *parent)
    : TimeControl(false, parent), m_hours(new TimeButton(this, QStringLiteral("timePickerHourBox"))),
      m_minutes(new TimeButton(this, QStringLiteral("timePickerMinuteBox"))), m_dial(new TimeClockDial(this)),
      m_layoutType(TimePickerDefaults::instance()->layoutType())
{
    m_period->stackAfter(m_minutes);
    connect(m_hours, &ButtonInput::clicked, this, [this] {
        if (state()) state()->setSelection(TimePickerSelectionMode::Hour);
    });
    connect(m_minutes, &ButtonInput::clicked, this, [this] {
        if (state()) state()->setSelection(TimePickerSelectionMode::Minute);
    });
    refresh();
}

void TimePicker::componentComplete()
{
    TimeControl::componentComplete();
    if (auto *context = qmlContext(this); context && context->isValid()) {
        m_hours->bind(context);
        m_minutes->bind(context);
    }
}

void TimePicker::setLayoutType(int value)
{
    if (m_layoutType == value) return;
    m_layoutType = value;
    refresh();
    emit layoutTypeChanged();
}

void TimePicker::arrange()
{
    auto *palette = static_cast<TimePickerColors *>(effectiveColors());
    const bool horizontal = layoutType() == TimePickerLayoutType::Horizontal;
    const qreal box = !horizontal && !is12h() ? 114 : 96;
    const qreal h = 80;
    preparePeriod(horizontal, horizontal ? 40 : h);
    const qreal fields = 2 * box + 24;
    const qreal blockWidth = fields + (!horizontal && is12h() ? 12 + m_period->width() : 0);
    const qreal blockHeight = h + (horizontal && is12h() ? 12 + m_period->height() : 0);
    m_dial->configure(state(), palette, animate());
    const qreal dial = m_dial->implicitWidth();
    setImplicitSize(horizontal ? blockWidth + 24 + dial : qMax(blockWidth, dial),
                    horizontal ? qMax(blockHeight, dial) : blockHeight + 24 + dial);
    const qreal x = horizontal ? 0 : (width() - blockWidth) / 2;
    const qreal y = horizontal ? (height() - blockHeight) / 2 : 0;
    m_dial->setPosition(horizontal ? QPointF(blockWidth + 24, (height() - dial) / 2)
                                   : QPointF((width() - dial) / 2, blockHeight + 24));
    m_period->setPosition(horizontal ? QPointF(x, y + h + 12)
                                     : QPointF(x + rowX(blockWidth, fields + 12, m_period->width()), y));
    m_colon->setSize({24, h});
    m_colon->setPosition({x + rowX(blockWidth, box, 24), y});
    auto *style = Typography::instance()->displayLarge();
    m_colon->format(QStringLiteral(":"), timeFont(style, 45), message::palette()->onSurface());
    const qreal corner = qMin(h / 2, fieldRadius());
    for (auto *button : {m_hours, m_minutes}) {
        const bool hour = button == m_hours;
        const int mode = hour ? TimePickerSelectionMode::Hour : TimePickerSelectionMode::Minute;
        const bool selected = state() && state()->selection() == mode;
        const int value = !state() ? 0 : !hour ? state()->minute() : !is12h() ? state()->hour()
                                : (state()->hour() + 11) % 12 + 1;
        const auto fill = selected ? palette->timeSelectorSelectedContainerColor() : palette->timeSelectorUnselectedContainerColor();
        const auto ink = selected ? palette->timeSelectorSelectedContentColor() : palette->timeSelectorUnselectedContentColor();
        const auto name = hour ? QCoreApplication::translate("TimePicker", "Hour")
                               : QCoreApplication::translate("TimePicker", "Minute");
        button->setSize({box, h});
        button->setPosition({x + rowX(blockWidth, hour ? 0 : box + 24, box), y});
        button->configure(timeDigits(value), name, timeFont(style, 45, QFont::Medium), selected,
                          fill, ink, {corner, corner, corner, corner}, false);
        const bool outline = selected && fill == palette->timeSelectorUnselectedContainerColor();
        button->background()->setBorder(outline ? 2 : 0, palette->selectorColor());
    }
}

} // namespace md3e
