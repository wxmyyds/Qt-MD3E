#include "TopAppBarScrollBehavior.h"
#include "Appearance.h"

namespace md3e {

TopAppBarScrollBehavior::TopAppBarScrollBehavior(Mode mode, QObject *parent)
    : AppBarScrollBehavior(mode, mode == Pinned ? nullptr : Appearance::token("animation.expressiveEffects").value<QObject *>(),
                           false, parent)
{
    setState(new TopAppBarState(this));
    connect(this, &AppBarScrollBehavior::barStateChanged, this, &TopAppBarScrollBehavior::stateChanged);
}

} // namespace md3e
