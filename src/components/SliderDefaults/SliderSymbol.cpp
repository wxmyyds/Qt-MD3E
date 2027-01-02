#include "SliderTrack.h"
#include "MaterialSymbol.h"

namespace md3e {

QQuickItem *SliderTrack::makeSymbol()
{
    auto *symbol = new MaterialSymbol;
    symbol->setParent(this);
    symbol->setParentItem(this);
    return symbol;
}

} // namespace md3e
