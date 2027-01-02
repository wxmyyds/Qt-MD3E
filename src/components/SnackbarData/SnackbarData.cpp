#include "SnackbarData.h"

#include <utility>

namespace md3e {

void SnackbarData::setVisuals(SnackbarVisuals *visuals)
{
    if (m_visuals == visuals)
        return;
    disconnect(m_visualsDestroyed);
    m_visuals = visuals;
    if (visuals)
        m_visualsDestroyed = connect(visuals, &QObject::destroyed, this, &SnackbarData::visualsChanged);
    emit visualsChanged();
}

void SnackbarData::finish(bool actionPerformed)
{
    // Completion can synchronously change the queue and reenter this same request.
    if (auto complete = std::exchange(m_complete, {}))
        complete(actionPerformed);
}

} // namespace md3e
