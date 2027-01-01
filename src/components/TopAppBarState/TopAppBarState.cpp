#include "TopAppBarState.h"

namespace md3e {

TopAppBarState::TopAppBarState(QObject *parent) : AppBarScrollState(parent)
{
    connect(this, &AppBarScrollState::initialLimitChanged, this, &TopAppBarState::initialHeightOffsetLimitChanged);
    connect(this, &AppBarScrollState::initialPositionChanged, this, &TopAppBarState::initialHeightOffsetChanged);
    connect(this, &AppBarScrollState::limitChanged, this, &TopAppBarState::heightOffsetLimitChanged);
    connect(this, &AppBarScrollState::positionChanged, this, &TopAppBarState::heightOffsetChanged);
    connect(this, &AppBarScrollState::fractionChanged, this, &TopAppBarState::collapsedFractionChanged);
    connect(this, &AppBarScrollState::overlapChanged, this, &TopAppBarState::overlappedFractionChanged);
}

} // namespace md3e
