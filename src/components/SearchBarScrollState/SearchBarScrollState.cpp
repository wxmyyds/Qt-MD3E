#include "SearchBarScrollState.h"

namespace md3e {

SearchBarScrollState::SearchBarScrollState(QObject *parent) : AppBarScrollState(parent)
{
    connect(this, &AppBarScrollState::initialLimitChanged, this, &SearchBarScrollState::initialScrollOffsetLimitChanged);
    connect(this, &AppBarScrollState::initialPositionChanged, this, &SearchBarScrollState::initialScrollOffsetChanged);
    connect(this, &AppBarScrollState::limitChanged, this, &SearchBarScrollState::scrollOffsetLimitChanged);
    connect(this, &AppBarScrollState::positionChanged, this, &SearchBarScrollState::scrollOffsetChanged);
}

} // namespace md3e
