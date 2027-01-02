#include "TimeControl.h"
#include "TimePeriodSelector.h"
#include "../Badge/ComponentSlot.h"
#include "../TimeInputDefaults/TimeInputDefaults.h"
#include "../TimePickerDefaults/TimePickerDefaults.h"
#include "../TooltipBox/MessageItems.h"

#include <QAccessible>
#include <QQmlContext>
#include <QScopedValueRollback>

namespace md3e {

TimeControl::TimeControl(bool input, QQuickItem *parent)
    : QQuickItem(parent), m_colon(new TimeLabel(this)), m_period(new TimePeriodSelector(this)),
      m_input(input), m_direction(new message::Direction(this)), m_defaults(vibrantColors())
{
    setFlag(ItemIsFocusScope);
    m_defaults->setParent(this);
    auto *shape = TimePickerDefaults::instance()->shapes();
    shape->setParent(this);
    m_shapes.set(this, shape);
    m_colors.set(this, m_defaults);
    message::observe(shape, this, "refresh()");
    message::observe(m_defaults, this, "refresh()");
    connect(m_direction, &message::Direction::changed, this, &TimeControl::refresh);
    connect(Appearance::instance(), &Appearance::tokensChanged, this, &TimeControl::refresh);
}

TimeControl::~TimeControl()
{
    disconnect(m_direction, nullptr, this, nullptr);
    if (state()) disconnect(state(), nullptr, this, nullptr);
    if (shapes()) disconnect(shapes(), nullptr, this, nullptr);
    if (colorObject()) disconnect(colorObject(), nullptr, this, nullptr);
}

QObject *TimeControl::vibrantColors() const
{
    if (m_input) return TimeInputDefaults::instance()->vibrantColors();
    return TimePickerDefaults::instance()->vibrantColors();
}

void TimeControl::setState(TimePickerState *value)
{
    if (state() == value) return;
    if (state()) disconnect(state(), nullptr, this, nullptr);
    m_state.set(this, value);
    if (value) {
        message::observe(value, this, "refresh()");
        connect(value, &QObject::destroyed, this, [this] { refresh(); emit stateChanged(); });
    }
    refresh();
    emit stateChanged();
}

void TimeControl::setShapes(TimePickerShapes *value)
{
    if (shapes() == value) return;
    if (shapes()) disconnect(shapes(), nullptr, this, nullptr);
    m_shapes.set(this, value);
    if (value) {
        message::observe(value, this, "refresh()");
        connect(value, &QObject::destroyed, this, [this] { refresh(); emit shapesChanged(); });
    }
    refresh();
    emit shapesChanged();
}

void TimeControl::setColorObject(QObject *value)
{
    if (colorObject() == value) return;
    if (colorObject()) disconnect(colorObject(), nullptr, this, nullptr);
    m_colors.set(this, value);
    if (value) {
        message::observe(value, this, "refresh()");
        connect(value, &QObject::destroyed, this, [this] { refresh(); emit colorsChanged(); });
    }
    refresh();
    emit colorsChanged();
}

void TimeControl::classBegin()
{
    QQuickItem::classBegin();
    m_initialized = false;
}

void TimeControl::componentComplete()
{
    QQuickItem::componentComplete();
    auto *context = qmlContext(this);
    if (context && context->isValid()) {
        message::attached(this, "Accessible.role", int(QAccessible::Grouping));
        message::attached(this, "LayoutMirroring.childrenInherit", true);
        message::attached(m_colon, "Accessible.ignored", true, this);
        m_direction->bind();
        m_period->bind(context);
    }
    refresh();
}

bool TimeControl::event(QEvent *event)
{
    if (event->type() == QEvent::LanguageChange) refresh();
    return QQuickItem::event(event);
}

qreal TimeControl::rowX(qreal width, qreal x, qreal itemWidth) const
{
    return m_direction->rtl() ? width - x - itemWidth : x;
}

qreal TimeControl::fieldRadius() const
{
    return shapes() ? shapes()->timeFieldShape() : (m_input ? 12 : 16);
}

void TimeControl::preparePeriod(bool horizontal, qreal height)
{
    m_period->setVisible(is12h());
    m_period->configure(state(), effectiveColors(), horizontal, height, fieldRadius(),
                        shapes() ? shapes()->periodSelectorShape() : 9999, animate());
}

void TimeControl::geometryChange(const QRectF &now, const QRectF &old)
{
    QQuickItem::geometryChange(now, old);
    if (!m_arranging && now.size() != old.size()) refresh();
}

void TimeControl::refresh()
{
    if (!isComponentComplete()) return;
    if (m_arranging) {
        polish();
        return;
    }
    QScopedValueRollback guard(m_arranging, true);
    arrange();
    m_initialized = true;
}

TimeFieldControl::TimeFieldControl(bool input, QQuickItem *parent)
    : TimeControl(input, parent), m_slot(new ComponentSlot(this))
{
    connect(m_slot, &QQuickItem::widthChanged, this, &TimeFieldControl::refresh);
    connect(m_slot, &QQuickItem::heightChanged, this, &TimeFieldControl::refresh);
}

TimeFieldControl::~TimeFieldControl()
{
    disconnect(m_slot, nullptr, this, nullptr);
    if (toggle()) disconnect(toggle(), nullptr, this, nullptr);
}

void TimeFieldControl::setToggle(QQmlComponent *value)
{
    if (value == toggle()) return;
    if (toggle()) disconnect(toggle(), nullptr, this, nullptr);
    m_toggle.set(this, value);
    if (value)
        connect(value, &QObject::destroyed, this, [this] { refresh(); emit toggleChanged(); });
    if (isComponentComplete()) m_slot->setSource(value);
    refresh();
    emit toggleChanged();
}

void TimeFieldControl::componentComplete()
{
    TimeControl::componentComplete();
    m_slot->setSource(toggle());
    refresh();
}

} // namespace md3e
