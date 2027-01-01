#include "BottomSheet.h"

namespace md3e {

BottomSheet::BottomSheet(QQuickItem *parent) : SheetPanel(false, parent)
{
    connect(this, &SheetPanel::widthLimitChanged, this, &BottomSheet::maxWidthChanged);
    connect(this, &SheetPanel::gesturePolicyChanged, this, &BottomSheet::gesturesEnabledChanged);
}

} // namespace md3e
