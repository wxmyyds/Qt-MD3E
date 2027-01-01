#pragma once

#include "../Style/Defaults.h"

namespace md3e {

class AlertDialogDefaults : public style::Defaults {
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    Q_PROPERTY(qreal shape READ shape NOTIFY tokensChanged FINAL)
    Q_PROPERTY(QColor containerColor READ containerColor NOTIFY tokensChanged FINAL)
    Q_PROPERTY(QColor iconContentColor READ iconContentColor NOTIFY tokensChanged FINAL)
    Q_PROPERTY(QColor titleContentColor READ titleContentColor NOTIFY tokensChanged FINAL)
    Q_PROPERTY(QColor textContentColor READ textContentColor NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal tonalElevation READ tonalElevation NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal iconSize READ iconSize NOTIFY tokensChanged FINAL)

  public:
    using style::Defaults::Defaults;
    static AlertDialogDefaults *instance()
    {
        static AlertDialogDefaults defaults;
        return &defaults;
    }
    qreal shape() const { return Appearance::token("dialog.radius").toReal(); }
    QColor containerColor() const { return ThemeController::instance()->colors()->surfaceContainerHigh(); }
    QColor iconContentColor() const { return ThemeController::instance()->colors()->secondary(); }
    QColor titleContentColor() const { return ThemeController::instance()->colors()->onSurface(); }
    QColor textContentColor() const { return ThemeController::instance()->colors()->onSurfaceVariant(); }
    qreal tonalElevation() const { return 0; }
    qreal iconSize() const { return Appearance::token("dialog.iconSize").toReal(); }
};

} // namespace md3e
