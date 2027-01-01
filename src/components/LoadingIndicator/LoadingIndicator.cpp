#include "LoadingIndicator.h"

namespace md3e {

LoadingIndicator::LoadingIndicator(QQuickItem *parent)
    : LoadingIndicatorBase(false, parent)
{
    connect(this, &LoadingIndicatorBase::indicatorColorChanged, this, &LoadingIndicator::colorChanged);
}

} // namespace md3e
