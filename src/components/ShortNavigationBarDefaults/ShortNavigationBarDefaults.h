#pragma once

#include "../ShortNavigationBarArrangement/ShortNavigationBarArrangement.h"
#include "../Style/Defaults.h"

namespace md3e {

class ShortNavigationBarDefaults : public style::Defaults {
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    Q_PROPERTY(QColor containerColor READ containerColor NOTIFY tokensChanged FINAL)
    Q_PROPERTY(QColor contentColor READ contentColor NOTIFY tokensChanged FINAL)
    Q_PROPERTY(int arrangement READ arrangement NOTIFY tokensChanged FINAL)
    Q_PROPERTY(QRectF windowInsets READ windowInsets NOTIFY tokensChanged FINAL)

  public:
    using style::Defaults::Defaults;
    static ShortNavigationBarDefaults *instance()
    {
        static ShortNavigationBarDefaults defaults;
        return &defaults;
    }
    QColor containerColor() const { return ThemeController::instance()->colors()->surfaceContainer(); }
    QColor contentColor() const { return ThemeController::instance()->colors()->onSurfaceVariant(); }
    int arrangement() const { return ShortNavigationBarArrangement::EqualWeight; }
    QRectF windowInsets() const { return QRectF(0, 0, 0, 0); }
};

} // namespace md3e
