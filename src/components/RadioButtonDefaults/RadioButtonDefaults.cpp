#include "RadioButtonDefaults.h"

namespace md3e {

RadioButtonColors * RadioButtonDefaults::colors(const QVariantMap &overrides) const
{
    return style::make<RadioButtonColors>(overrides);
}

} // namespace md3e
