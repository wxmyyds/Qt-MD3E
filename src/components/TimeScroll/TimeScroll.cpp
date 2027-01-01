#include "TimeScroll.h"
#include "../Badge/ComponentSlot.h"
#include "../ScrollField/ScrollField.h"
#include "../TimePicker/TimePeriodSelector.h"
#include "ThemeController.h"
#include "Typography.h"

#include <QQmlContext>
#include <QScopedValueRollback>

namespace md3e {

TimeScroll::TimeScroll(QQuickItem *parent)
    : TimeFieldControl(false, parent), m_wheelColors(new ScrollFieldColors(this)),
      m_hours(new ScrollField(this)), m_minutes(new ScrollField(this))
{
    m_hours->setObjectName(QStringLiteral("timeScrollHour"));
    m_minutes->setObjectName(QStringLiteral("timeScrollMinute"));
    for (auto *wheel : {m_hours, m_minutes}) {
        wheel->setState(new ScrollFieldState(wheel));
        wheel->setColors(m_wheelColors);
    }
    m_minutes->state()->setItemCount(60);
    m_period->stackAfter(m_minutes);
    m_slot->stackAfter(m_period);
    connect(m_hours->state(), &ScrollFieldState::selectedOptionChanged, this, [this] {
        if (m_updating || !state()) return;
        const int index = m_hours->state()->selectedOption();
        state()->setHour(is12h() ? (index + 1) % 12 + (state()->isPm() ? 12 : 0) : index);
    });
    connect(m_minutes->state(), &ScrollFieldState::selectedOptionChanged, this, [this] {
        if (!m_updating && state())
            state()->setMinute(m_minutes->state()->selectedOption());
    });
    refresh();
}

void TimeScroll::componentComplete()
{
    if (auto *context = qmlContext(this); context && context->isValid()) {
        for (auto *wheel : {m_hours, m_minutes}) {
            QQmlEngine::setContextForObject(wheel, context);
            wheel->componentComplete();
        }
    }
    TimeFieldControl::componentComplete();
}

void TimeScroll::arrange()
{
    QScopedValueRollback guard(m_updating, true);
    m_hours->setNumberOffset(is12h() ? 1 : 0);
    auto *hours = m_hours->state();
    auto *minutes = m_minutes->state();
    hours->setItemCount(is12h() ? 12 : 24);
    if (state()) {
        const int hour = is12h() ? (state()->hour() + 11) % 12 : state()->hour();
        if (!hours->isScrollInProgress() && hours->selectedOption() != hour)
            hours->scrollToOption(hour);
        if (!minutes->isScrollInProgress() && minutes->selectedOption() != state()->minute())
            minutes->scrollToOption(state()->minute());
    }
    const auto *palette = ThemeController::instance()->colors();
    m_wheelColors->setContainerColor(static_cast<TimePickerColors *>(effectiveColors())->timeSelectorUnselectedContainerColor());
    m_wheelColors->setSelectedContentColor(palette->onSurface());
    m_wheelColors->setContentColor(palette->outline());
    m_hours->setContentDescription(tr("Hour"));
    m_minutes->setContentDescription(tr("Minute"));
    const qreal h = toggle() ? 136 : 120;
    preparePeriod(false, toggle() ? 92 : h);
    const qreal column = qMax(is12h() ? m_period->width() : 0, m_slot->width());
    const qreal columnHeight = (is12h() ? m_period->height() + (toggle() ? 4 : 0) : 0) + m_slot->height();
    const qreal w = 216 + (is12h() || toggle() ? 12 + column : 0);
    setImplicitSize(w, qMax(h, columnHeight));
    for (auto *wheel : {m_hours, m_minutes}) {
        wheel->setShape(fieldRadius());
        wheel->setSize({100, h});
        wheel->setX(rowX(w, wheel == m_hours ? 0 : 116, 100));
    }
    m_colon->setSize({16, h});
    m_colon->setX(rowX(w, 100, 16));
    m_colon->format(QStringLiteral(":"), timeFont(Typography::instance()->displayLarge(), 45), palette->onSurface());
    const qreal y = (implicitHeight() - columnHeight) / 2;
    m_period->setPosition({rowX(w, 228, m_period->width()), y});
    m_slot->setPosition({rowX(w, 228 + (column - m_slot->width()) / 2, m_slot->width()), y + columnHeight - m_slot->height()});
}

} // namespace md3e
