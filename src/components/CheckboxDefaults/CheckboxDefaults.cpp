#include "CheckboxDefaults.h"

namespace md3e {

CheckboxColors * CheckboxDefaults::colors(const QVariantMap &overrides) const
{
    return style::make<CheckboxColors>(overrides);
}

} // namespace md3e
