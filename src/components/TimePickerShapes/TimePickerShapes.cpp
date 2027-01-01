#include "TimePickerShapes.h"

namespace md3e {

TimePickerShapes::TimePickerShapes(QObject *parent) : QObject(parent)
{
    connect(Appearance::instance(), &Appearance::tokensChanged, this, &TimePickerShapes::refresh);
    refresh();
}

void TimePickerShapes::refresh()
{
    if (m_timeFieldShape.followsTheme() && m_timeFieldShape.update(Appearance::token("shapes.large").toReal()))
        emit timeFieldShapeChanged();
    if (m_periodSelectorShape.followsTheme() && m_periodSelectorShape.update(Appearance::token("shapes.full").toReal()))
        emit periodSelectorShapeChanged();
}

void TimePickerShapes::setTimeFieldShape(qreal value)
{
    if (!m_timeFieldShape.assign(value))
        return;
    emit timeFieldShapeChanged();
}

void TimePickerShapes::setPeriodSelectorShape(qreal value)
{
    if (!m_periodSelectorShape.assign(value))
        return;
    emit periodSelectorShapeChanged();
}

TimePickerShapes *TimePickerShapes::copy(const QVariantMap &overrides) const
{
    auto *result = new TimePickerShapes;
    style::copyProperties(this, result, overrides);
    return result;
}

} // namespace md3e
