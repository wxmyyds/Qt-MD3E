#include "BottomAppBarState.h"

namespace md3e {

BottomAppBarState::BottomAppBarState(QObject *parent) : AppBarScrollState(parent)
{
    connect(this, &AppBarScrollState::initialLimitChanged, this, &BottomAppBarState::initialHeightOffsetLimitChanged);
    connect(this, &AppBarScrollState::initialPositionChanged, this, &BottomAppBarState::initialHeightOffsetChanged);
    connect(this, &AppBarScrollState::limitChanged, this, &BottomAppBarState::heightOffsetLimitChanged);
    connect(this, &AppBarScrollState::positionChanged, this, &BottomAppBarState::heightOffsetChanged);
    connect(this, &AppBarScrollState::fractionChanged, this, &BottomAppBarState::collapsedFractionChanged);
}

} // namespace md3e
