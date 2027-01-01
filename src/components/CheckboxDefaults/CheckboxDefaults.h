#pragma once

#include "../CheckboxColors/CheckboxColors.h"
#include "../Style/Defaults.h"

namespace md3e {

class CheckboxDefaults : public style::Defaults {
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    Q_PROPERTY(qreal strokeWidth READ strokeWidth NOTIFY tokensChanged FINAL)

  public:
    using style::Defaults::Defaults;
    static CheckboxDefaults *instance()
    {
        static CheckboxDefaults defaults;
        return &defaults;
    }
    qreal strokeWidth() const { return 2; }
    Q_INVOKABLE CheckboxColors * colors(const QVariantMap &overrides = {}) const;
};

} // namespace md3e
