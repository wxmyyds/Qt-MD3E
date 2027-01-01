#include "CircularProgressIndicator.h"

namespace md3e {

CircularProgressIndicator::CircularProgressIndicator(QQuickItem *parent)
    : ProgressIndicatorBase(Shape::Circular, Wave::Flat, parent)
{
}

} // namespace md3e
