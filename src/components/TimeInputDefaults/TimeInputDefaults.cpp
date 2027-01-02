#include "TimeInputDefaults.h"

namespace md3e {

TimeInputColors * TimeInputDefaults::colors(const QVariantMap &overrides) const
{
    return style::make<TimeInputColors>(overrides);
}

TimeInputColors * TimeInputDefaults::vibrantColors(const QVariantMap &overrides) const
{
    auto *value = new TimeInputColors(TimeInputColors::Variant::Vibrant);
    style::apply(value, overrides);
    return value;
}

} // namespace md3e
