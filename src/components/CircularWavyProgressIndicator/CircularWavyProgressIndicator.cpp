#include "CircularWavyProgressIndicator.h"

namespace md3e {

CircularWavyProgressIndicator::CircularWavyProgressIndicator(QQuickItem *parent)
    : ProgressIndicatorBase(Shape::Circular, Wave::Wavy, parent)
{
}

} // namespace md3e
