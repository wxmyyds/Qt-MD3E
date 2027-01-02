#include "ModalBottomSheet.h"

namespace md3e {

ModalBottomSheet::ModalBottomSheet(QQuickItem *parent) : SheetPanel(true, parent)
{
    connect(this, &SheetPanel::widthLimitChanged, this, &ModalBottomSheet::sheetMaxWidthChanged);
    connect(this, &SheetPanel::gesturePolicyChanged, this, &ModalBottomSheet::sheetGesturesEnabledChanged);
}

} // namespace md3e
