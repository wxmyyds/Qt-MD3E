#include "RadioButtonColors.h"

namespace md3e {

RadioButtonColors::RadioButtonColors(QObject *parent) : QObject(parent)
{
    connect(Appearance::instance(), &Appearance::tokensChanged, this, &RadioButtonColors::refresh);
    refresh();
}

void RadioButtonColors::refresh()
{
    if (m__disabled.followsTheme() && m__disabled.update(ColorPalette::applyAlpha(Appearance::token("radioButton.disabledColor").value<QColor>(), Appearance::token("radioButton.disabledOpacity").toReal())))
        emit _disabledChanged();
    if (m_selectedColor.followsTheme() && m_selectedColor.update(Appearance::token("radioButton.selectedColor").value<QColor>()))
        emit selectedColorChanged();
    if (m_unselectedColor.followsTheme() && m_unselectedColor.update(Appearance::token("radioButton.unselectedColor").value<QColor>()))
        emit unselectedColorChanged();
    if (m_disabledSelectedColor.followsTheme() && m_disabledSelectedColor.update(_disabled()))
        emit disabledSelectedColorChanged();
    if (m_disabledUnselectedColor.followsTheme() && m_disabledUnselectedColor.update(_disabled()))
        emit disabledUnselectedColorChanged();
}

void RadioButtonColors::setSelectedColor(QColor value)
{
    if (!m_selectedColor.assign(value))
        return;
    emit selectedColorChanged();
}

void RadioButtonColors::setUnselectedColor(QColor value)
{
    if (!m_unselectedColor.assign(value))
        return;
    emit unselectedColorChanged();
}

void RadioButtonColors::setDisabledSelectedColor(QColor value)
{
    if (!m_disabledSelectedColor.assign(value))
        return;
    emit disabledSelectedColorChanged();
}

void RadioButtonColors::setDisabledUnselectedColor(QColor value)
{
    if (!m_disabledUnselectedColor.assign(value))
        return;
    emit disabledUnselectedColorChanged();
}

RadioButtonColors *RadioButtonColors::copy(const QVariantMap &overrides) const
{
    auto *result = new RadioButtonColors;
    style::copyProperties(this, result, overrides);
    return result;
}

} // namespace md3e
