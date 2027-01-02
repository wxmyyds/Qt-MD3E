#include "ListItemColors.h"

namespace md3e {

ListItemColors::ListItemColors(QObject *parent) : QObject(parent)
{
    connect(Appearance::instance(), &Appearance::tokensChanged, this, &ListItemColors::refresh);
    refresh();
}

void ListItemColors::refresh()
{
    if (m__disabledInk.followsTheme() && m__disabledInk.update(ColorPalette::applyAlpha(ThemeController::instance()->colors()->onSurface(), Appearance::token("list.disabledOpacity").toReal())))
        emit _disabledInkChanged();
    if (m_containerColor.followsTheme() && m_containerColor.update(Appearance::token("list.containerColor").value<QColor>()))
        emit containerColorChanged();
    if (m_contentColor.followsTheme() && m_contentColor.update(Appearance::token("list.labelColor").value<QColor>()))
        emit contentColorChanged();
    if (m_leadingContentColor.followsTheme() && m_leadingContentColor.update(Appearance::token("list.supportingColor").value<QColor>()))
        emit leadingContentColorChanged();
    if (m_trailingContentColor.followsTheme() && m_trailingContentColor.update(Appearance::token("list.supportingColor").value<QColor>()))
        emit trailingContentColorChanged();
    if (m_overlineContentColor.followsTheme() && m_overlineContentColor.update(Appearance::token("list.supportingColor").value<QColor>()))
        emit overlineContentColorChanged();
    if (m_supportingContentColor.followsTheme() && m_supportingContentColor.update(Appearance::token("list.supportingColor").value<QColor>()))
        emit supportingContentColorChanged();
    if (m_disabledContainerColor.followsTheme() && m_disabledContainerColor.update(Appearance::token("list.containerColor").value<QColor>()))
        emit disabledContainerColorChanged();
    if (m_disabledContentColor.followsTheme() && m_disabledContentColor.update(_disabledInk()))
        emit disabledContentColorChanged();
    if (m_disabledLeadingContentColor.followsTheme() && m_disabledLeadingContentColor.update(_disabledInk()))
        emit disabledLeadingContentColorChanged();
    if (m_disabledTrailingContentColor.followsTheme() && m_disabledTrailingContentColor.update(_disabledInk()))
        emit disabledTrailingContentColorChanged();
    if (m_disabledOverlineContentColor.followsTheme() && m_disabledOverlineContentColor.update(_disabledInk()))
        emit disabledOverlineContentColorChanged();
    if (m_disabledSupportingContentColor.followsTheme() && m_disabledSupportingContentColor.update(_disabledInk()))
        emit disabledSupportingContentColorChanged();
    if (m_selectedContainerColor.followsTheme() && m_selectedContainerColor.update(Appearance::token("list.selectedColor").value<QColor>()))
        emit selectedContainerColorChanged();
    if (m_selectedContentColor.followsTheme() && m_selectedContentColor.update(Appearance::token("list.selectedContentColor").value<QColor>()))
        emit selectedContentColorChanged();
    if (m_selectedLeadingContentColor.followsTheme() && m_selectedLeadingContentColor.update(Appearance::token("list.selectedContentColor").value<QColor>()))
        emit selectedLeadingContentColorChanged();
    if (m_selectedTrailingContentColor.followsTheme() && m_selectedTrailingContentColor.update(Appearance::token("list.selectedContentColor").value<QColor>()))
        emit selectedTrailingContentColorChanged();
    if (m_selectedOverlineContentColor.followsTheme() && m_selectedOverlineContentColor.update(Appearance::token("list.selectedContentColor").value<QColor>()))
        emit selectedOverlineContentColorChanged();
    if (m_selectedSupportingContentColor.followsTheme() && m_selectedSupportingContentColor.update(Appearance::token("list.selectedContentColor").value<QColor>()))
        emit selectedSupportingContentColorChanged();
    if (m_draggedContainerColor.followsTheme() && m_draggedContainerColor.update(ThemeController::instance()->colors()->tertiaryContainer()))
        emit draggedContainerColorChanged();
    if (m_draggedContentColor.followsTheme() && m_draggedContentColor.update(ThemeController::instance()->colors()->onTertiaryContainer()))
        emit draggedContentColorChanged();
    if (m_draggedLeadingContentColor.followsTheme() && m_draggedLeadingContentColor.update(ThemeController::instance()->colors()->onTertiaryContainer()))
        emit draggedLeadingContentColorChanged();
    if (m_draggedTrailingContentColor.followsTheme() && m_draggedTrailingContentColor.update(ThemeController::instance()->colors()->onTertiaryContainer()))
        emit draggedTrailingContentColorChanged();
    if (m_draggedOverlineContentColor.followsTheme() && m_draggedOverlineContentColor.update(ThemeController::instance()->colors()->onTertiaryContainer()))
        emit draggedOverlineContentColorChanged();
    if (m_draggedSupportingContentColor.followsTheme() && m_draggedSupportingContentColor.update(ThemeController::instance()->colors()->onTertiaryContainer()))
        emit draggedSupportingContentColorChanged();
}

void ListItemColors::setContainerColor(QColor value)
{
    if (!m_containerColor.assign(value))
        return;
    emit containerColorChanged();
}

void ListItemColors::setContentColor(QColor value)
{
    if (!m_contentColor.assign(value))
        return;
    emit contentColorChanged();
}

void ListItemColors::setLeadingContentColor(QColor value)
{
    if (!m_leadingContentColor.assign(value))
        return;
    emit leadingContentColorChanged();
}

void ListItemColors::setTrailingContentColor(QColor value)
{
    if (!m_trailingContentColor.assign(value))
        return;
    emit trailingContentColorChanged();
}

void ListItemColors::setOverlineContentColor(QColor value)
{
    if (!m_overlineContentColor.assign(value))
        return;
    emit overlineContentColorChanged();
}

void ListItemColors::setSupportingContentColor(QColor value)
{
    if (!m_supportingContentColor.assign(value))
        return;
    emit supportingContentColorChanged();
}

void ListItemColors::setDisabledContainerColor(QColor value)
{
    if (!m_disabledContainerColor.assign(value))
        return;
    emit disabledContainerColorChanged();
}

void ListItemColors::setDisabledContentColor(QColor value)
{
    if (!m_disabledContentColor.assign(value))
        return;
    emit disabledContentColorChanged();
}

void ListItemColors::setDisabledLeadingContentColor(QColor value)
{
    if (!m_disabledLeadingContentColor.assign(value))
        return;
    emit disabledLeadingContentColorChanged();
}

void ListItemColors::setDisabledTrailingContentColor(QColor value)
{
    if (!m_disabledTrailingContentColor.assign(value))
        return;
    emit disabledTrailingContentColorChanged();
}

void ListItemColors::setDisabledOverlineContentColor(QColor value)
{
    if (!m_disabledOverlineContentColor.assign(value))
        return;
    emit disabledOverlineContentColorChanged();
}

void ListItemColors::setDisabledSupportingContentColor(QColor value)
{
    if (!m_disabledSupportingContentColor.assign(value))
        return;
    emit disabledSupportingContentColorChanged();
}

void ListItemColors::setSelectedContainerColor(QColor value)
{
    if (!m_selectedContainerColor.assign(value))
        return;
    emit selectedContainerColorChanged();
}

void ListItemColors::setSelectedContentColor(QColor value)
{
    if (!m_selectedContentColor.assign(value))
        return;
    emit selectedContentColorChanged();
}

void ListItemColors::setSelectedLeadingContentColor(QColor value)
{
    if (!m_selectedLeadingContentColor.assign(value))
        return;
    emit selectedLeadingContentColorChanged();
}

void ListItemColors::setSelectedTrailingContentColor(QColor value)
{
    if (!m_selectedTrailingContentColor.assign(value))
        return;
    emit selectedTrailingContentColorChanged();
}

void ListItemColors::setSelectedOverlineContentColor(QColor value)
{
    if (!m_selectedOverlineContentColor.assign(value))
        return;
    emit selectedOverlineContentColorChanged();
}

void ListItemColors::setSelectedSupportingContentColor(QColor value)
{
    if (!m_selectedSupportingContentColor.assign(value))
        return;
    emit selectedSupportingContentColorChanged();
}

void ListItemColors::setDraggedContainerColor(QColor value)
{
    if (!m_draggedContainerColor.assign(value))
        return;
    emit draggedContainerColorChanged();
}

void ListItemColors::setDraggedContentColor(QColor value)
{
    if (!m_draggedContentColor.assign(value))
        return;
    emit draggedContentColorChanged();
}

void ListItemColors::setDraggedLeadingContentColor(QColor value)
{
    if (!m_draggedLeadingContentColor.assign(value))
        return;
    emit draggedLeadingContentColorChanged();
}

void ListItemColors::setDraggedTrailingContentColor(QColor value)
{
    if (!m_draggedTrailingContentColor.assign(value))
        return;
    emit draggedTrailingContentColorChanged();
}

void ListItemColors::setDraggedOverlineContentColor(QColor value)
{
    if (!m_draggedOverlineContentColor.assign(value))
        return;
    emit draggedOverlineContentColorChanged();
}

void ListItemColors::setDraggedSupportingContentColor(QColor value)
{
    if (!m_draggedSupportingContentColor.assign(value))
        return;
    emit draggedSupportingContentColorChanged();
}

QColor ListItemColors::resolveContainer(bool enabled, bool selected, bool dragged) const
{
    if (!enabled) return disabledContainerColor();
    if (dragged) return draggedContainerColor();
    if (selected) return selectedContainerColor();
    return containerColor();
}

QColor ListItemColors::resolveRole(const QString &role, bool enabled, bool selected, bool dragged) const
{
    QString key = role;
    const QString prefix = !enabled ? QStringLiteral("disabled") : dragged ? QStringLiteral("dragged")
        : selected ? QStringLiteral("selected") : QString();
    if (!prefix.isEmpty() && !key.isEmpty())
        key[0] = key[0].toUpper();
    return property((prefix + key + QStringLiteral("Color")).toLatin1().constData()).value<QColor>();
}

ListItemColors *ListItemColors::copy(const QVariantMap &overrides) const
{
    auto *result = new ListItemColors;
    style::copyProperties(this, result, overrides);
    return result;
}

} // namespace md3e
