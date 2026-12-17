#pragma once

#include "McuColorEngine.h"

namespace md3e {

// Factory used by the Theme module when MD3E_WITH_MCU is enabled. Kept as a
// free function so the MCU library itself is not a QML module.
McuColorEngine *createMcuColorEngine(QObject *parent = nullptr);

} // namespace md3e
