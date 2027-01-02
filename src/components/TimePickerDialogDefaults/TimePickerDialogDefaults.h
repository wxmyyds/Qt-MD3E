#pragma once

#include "../Style/Defaults.h"

namespace md3e {

class TimePickerDialogDefaults : public style::Defaults {
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    Q_PROPERTY(QColor containerColor READ containerColor NOTIFY tokensChanged FINAL)
    Q_PROPERTY(QColor vibrantContainerColor READ vibrantContainerColor NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal shape READ shape NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal minHeightForTimePicker READ minHeightForTimePicker CONSTANT FINAL)

  public:
    using style::Defaults::Defaults;
    static TimePickerDialogDefaults *instance()
    {
        static TimePickerDialogDefaults defaults;
        return &defaults;
    }
    QColor containerColor() const { return ThemeController::instance()->colors()->surfaceContainerHigh(); }
    QColor vibrantContainerColor() const { return ThemeController::instance()->colors()->surfaceContainer(); }
    qreal shape() const { return Appearance::token("shapes.extraLarge").toReal(); }
    qreal minHeightForTimePicker() const { return 300; }
};

} // namespace md3e
