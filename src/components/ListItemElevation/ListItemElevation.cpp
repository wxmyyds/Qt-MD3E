#include "ListItemElevation.h"

namespace md3e {

ListItemElevation::ListItemElevation(QObject *parent) : QObject(parent)
{
    connect(Appearance::instance(), &Appearance::tokensChanged, this, &ListItemElevation::refresh);
    refresh();
}

void ListItemElevation::refresh()
{
    if (m_draggedElevation.followsTheme() && m_draggedElevation.update(Appearance::token("list.draggedElevation").toReal()))
        emit draggedElevationChanged();
}

void ListItemElevation::setElevation(qreal value)
{
    if (!m_elevation.assign(value))
        return;
    emit elevationChanged();
}

void ListItemElevation::setDraggedElevation(qreal value)
{
    if (!m_draggedElevation.assign(value))
        return;
    emit draggedElevationChanged();
}

ListItemElevation *ListItemElevation::copy(const QVariantMap &overrides) const
{
    auto *result = new ListItemElevation;
    style::copyProperties(this, result, overrides);
    return result;
}

} // namespace md3e
