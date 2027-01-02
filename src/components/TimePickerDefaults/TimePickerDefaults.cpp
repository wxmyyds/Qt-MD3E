#include "TimePickerDefaults.h"

namespace md3e {

TimePickerColors * TimePickerDefaults::colors(const QVariantMap &overrides) const
{
    return style::make<TimePickerColors>(overrides);
}

TimePickerColors * TimePickerDefaults::vibrantColors(const QVariantMap &overrides) const
{
    auto *value = new TimePickerColors(TimePickerColors::Variant::Vibrant);
    style::apply(value, overrides);
    return value;
}

int TimePickerDefaults::layoutType() const
{
    return TimePickerLayoutType::Vertical;
}

TimePickerShapes * TimePickerDefaults::shapes(const QVariantMap &overrides) const
{
    return style::make<TimePickerShapes>(overrides);
}

} // namespace md3e
