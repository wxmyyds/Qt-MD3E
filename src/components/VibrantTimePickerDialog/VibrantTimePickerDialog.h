#pragma once

#include "../TimePickerDialog/TimePickerDialog.h"

namespace md3e {

class VibrantTimePickerDialog : public TimePickerDialogBase {
    Q_OBJECT
    QML_ELEMENT
  public:
    explicit VibrantTimePickerDialog(QQuickItem *parent = nullptr);
};

} // namespace md3e
