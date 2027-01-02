#include "LinearWavyProgressIndicator.h"

namespace md3e {

LinearWavyProgressIndicator::LinearWavyProgressIndicator(QQuickItem *parent)
    : ProgressIndicatorBase(Shape::Linear, Wave::Wavy, parent)
{
}

} // namespace md3e
