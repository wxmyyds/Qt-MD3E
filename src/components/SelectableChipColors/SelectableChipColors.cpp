#include "SelectableChipColors.h"

namespace md3e {

SelectableChipColors::SelectableChipColors(QObject *parent) : SelectableChipColors(Variant::Standard, parent) {}

SelectableChipColors::SelectableChipColors(Variant variant, QObject *parent) : QObject(parent), m_variant(variant)
{
    connect(Appearance::instance(), &Appearance::tokensChanged, this, &SelectableChipColors::refresh);
    refresh();
}

void SelectableChipColors::refresh()
{
    const bool elevated = m_variant == Variant::Elevated || m_variant == Variant::ElevatedTonal;
    const bool tonal = m_variant == Variant::Tonal || m_variant == Variant::ElevatedTonal;
    if (m__disabledInk.followsTheme() && m__disabledInk.update(ColorPalette::applyAlpha(ThemeController::instance()->colors()->onSurface(), Appearance::token("chip.disabledContentOpacity").toReal())))
        emit _disabledInkChanged();
    if (m__disabledFill.followsTheme() && m__disabledFill.update(ColorPalette::applyAlpha(ThemeController::instance()->colors()->onSurface(), Appearance::token("chip.disabledContainerOpacity").toReal())))
        emit _disabledFillChanged();
    if (m_containerColor.followsTheme() && m_containerColor.update(elevated ? ThemeController::instance()->colors()->surfaceContainerLow() : QColor(Qt::transparent)))
        emit containerColorChanged();
    if (m_labelColor.followsTheme() && m_labelColor.update(ThemeController::instance()->colors()->onSurfaceVariant()))
        emit labelColorChanged();
    if (m_leadingIconColor.followsTheme() && m_leadingIconColor.update(tonal ? ThemeController::instance()->colors()->onSurfaceVariant() : ThemeController::instance()->colors()->primary()))
        emit leadingIconColorChanged();
    if (m_trailingIconColor.followsTheme() && m_trailingIconColor.update(ThemeController::instance()->colors()->onSurfaceVariant()))
        emit trailingIconColorChanged();
    if (m_disabledContainerColor.followsTheme() && m_disabledContainerColor.update(elevated ? _disabledFill() : QColor(Qt::transparent)))
        emit disabledContainerColorChanged();
    if (m_disabledLabelColor.followsTheme() && m_disabledLabelColor.update(_disabledInk()))
        emit disabledLabelColorChanged();
    if (m_disabledLeadingIconColor.followsTheme() && m_disabledLeadingIconColor.update(_disabledInk()))
        emit disabledLeadingIconColorChanged();
    if (m_disabledTrailingIconColor.followsTheme() && m_disabledTrailingIconColor.update(_disabledInk()))
        emit disabledTrailingIconColorChanged();
    if (m_selectedContainerColor.followsTheme() && m_selectedContainerColor.update(ThemeController::instance()->colors()->secondaryContainer()))
        emit selectedContainerColorChanged();
    if (m_disabledSelectedContainerColor.followsTheme() && m_disabledSelectedContainerColor.update(_disabledFill()))
        emit disabledSelectedContainerColorChanged();
    if (m_selectedLabelColor.followsTheme() && m_selectedLabelColor.update(ThemeController::instance()->colors()->onSecondaryContainer()))
        emit selectedLabelColorChanged();
    if (m_selectedLeadingIconColor.followsTheme() && m_selectedLeadingIconColor.update(ThemeController::instance()->colors()->onSecondaryContainer()))
        emit selectedLeadingIconColorChanged();
    if (m_selectedTrailingIconColor.followsTheme() && m_selectedTrailingIconColor.update(ThemeController::instance()->colors()->onSecondaryContainer()))
        emit selectedTrailingIconColorChanged();
}

void SelectableChipColors::setContainerColor(QColor value)
{
    if (!m_containerColor.assign(value))
        return;
    emit containerColorChanged();
}

void SelectableChipColors::setLabelColor(QColor value)
{
    if (!m_labelColor.assign(value))
        return;
    emit labelColorChanged();
}

void SelectableChipColors::setLeadingIconColor(QColor value)
{
    if (!m_leadingIconColor.assign(value))
        return;
    emit leadingIconColorChanged();
}

void SelectableChipColors::setTrailingIconColor(QColor value)
{
    if (!m_trailingIconColor.assign(value))
        return;
    emit trailingIconColorChanged();
}

void SelectableChipColors::setDisabledContainerColor(QColor value)
{
    if (!m_disabledContainerColor.assign(value))
        return;
    emit disabledContainerColorChanged();
}

void SelectableChipColors::setDisabledLabelColor(QColor value)
{
    if (!m_disabledLabelColor.assign(value))
        return;
    emit disabledLabelColorChanged();
}

void SelectableChipColors::setDisabledLeadingIconColor(QColor value)
{
    if (!m_disabledLeadingIconColor.assign(value))
        return;
    emit disabledLeadingIconColorChanged();
}

void SelectableChipColors::setDisabledTrailingIconColor(QColor value)
{
    if (!m_disabledTrailingIconColor.assign(value))
        return;
    emit disabledTrailingIconColorChanged();
}

void SelectableChipColors::setSelectedContainerColor(QColor value)
{
    if (!m_selectedContainerColor.assign(value))
        return;
    emit selectedContainerColorChanged();
}

void SelectableChipColors::setDisabledSelectedContainerColor(QColor value)
{
    if (!m_disabledSelectedContainerColor.assign(value))
        return;
    emit disabledSelectedContainerColorChanged();
}

void SelectableChipColors::setSelectedLabelColor(QColor value)
{
    if (!m_selectedLabelColor.assign(value))
        return;
    emit selectedLabelColorChanged();
}

void SelectableChipColors::setSelectedLeadingIconColor(QColor value)
{
    if (!m_selectedLeadingIconColor.assign(value))
        return;
    emit selectedLeadingIconColorChanged();
}

void SelectableChipColors::setSelectedTrailingIconColor(QColor value)
{
    if (!m_selectedTrailingIconColor.assign(value))
        return;
    emit selectedTrailingIconColorChanged();
}

QColor SelectableChipColors::resolveContainer(bool enabled, bool selected) const
{
    if (!enabled) return selected ? disabledSelectedContainerColor() : disabledContainerColor();
    return selected ? selectedContainerColor() : containerColor();
}

QColor SelectableChipColors::resolveLabel(bool enabled, bool selected) const
{
    if (!enabled) return disabledLabelColor();
    return selected ? selectedLabelColor() : labelColor();
}

QColor SelectableChipColors::resolveLeading(bool enabled, bool selected) const
{
    if (!enabled) return disabledLeadingIconColor();
    return selected ? selectedLeadingIconColor() : leadingIconColor();
}

QColor SelectableChipColors::resolveTrailing(bool enabled, bool selected) const
{
    if (!enabled) return disabledTrailingIconColor();
    return selected ? selectedTrailingIconColor() : trailingIconColor();
}

SelectableChipColors *SelectableChipColors::copy(const QVariantMap &overrides) const
{
    auto *result = new SelectableChipColors;
    style::copyProperties(this, result, overrides);
    return result;
}

} // namespace md3e
