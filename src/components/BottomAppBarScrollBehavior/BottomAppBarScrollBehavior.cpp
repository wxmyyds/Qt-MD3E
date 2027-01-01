#include "BottomAppBarScrollBehavior.h"
#include "Appearance.h"

namespace md3e {

BottomAppBarScrollBehavior::BottomAppBarScrollBehavior(QObject *parent)
    : AppBarScrollBehavior(EnterAlways, Appearance::token("animation.expressiveFastSpatial").value<QObject *>(),
                           false, parent)
{
    setState(new BottomAppBarState(this));
    connect(this, &AppBarScrollBehavior::barStateChanged, this, &BottomAppBarScrollBehavior::stateChanged);
}

} // namespace md3e
