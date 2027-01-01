#include "FloatingToolbarState.h"

namespace md3e {

FloatingToolbarState::FloatingToolbarState(QObject *parent) : AppBarScrollState(parent)
{
    connect(this, &AppBarScrollState::initialLimitChanged, this, &FloatingToolbarState::initialOffsetLimitChanged);
    connect(this, &AppBarScrollState::initialPositionChanged, this, &FloatingToolbarState::initialOffsetChanged);
    connect(this, &AppBarScrollState::limitChanged, this, &FloatingToolbarState::offsetLimitChanged);
    connect(this, &AppBarScrollState::positionChanged, this, &FloatingToolbarState::offsetChanged);
}

} // namespace md3e
