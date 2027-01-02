#include "FloatingToolbarScrollBehavior.h"
#include "Appearance.h"

namespace md3e {

FloatingToolbarScrollBehavior::FloatingToolbarScrollBehavior(QObject *parent)
    : AppBarScrollBehavior(EnterAlways, Appearance::token("animation.expressiveEffects").value<QObject *>(),
                           true, parent)
{
    setState(new FloatingToolbarState(this));
    connect(this, &AppBarScrollBehavior::barStateChanged, this, &FloatingToolbarScrollBehavior::stateChanged);
}

void FloatingToolbarScrollBehavior::setExitDirection(int value)
{
    if (m_direction == value)
        return;
    m_direction = value;
    emit exitDirectionChanged();
}

} // namespace md3e
