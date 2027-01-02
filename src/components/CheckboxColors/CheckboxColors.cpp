#include "CheckboxColors.h"

namespace md3e {

CheckboxColors::CheckboxColors(QObject *parent) : QObject(parent)
{
    connect(Appearance::instance(), &Appearance::tokensChanged, this, &CheckboxColors::refresh);
    refresh();
}

void CheckboxColors::refresh()
{
    if (m__disabledInk.followsTheme() && m__disabledInk.update(ColorPalette::applyAlpha(ThemeController::instance()->colors()->onSurface(), Appearance::token("checkBox.disabledOpacity").toReal())))
        emit _disabledInkChanged();
    if (m_checkedCheckmarkColor.followsTheme() && m_checkedCheckmarkColor.update(ThemeController::instance()->colors()->onPrimary()))
        emit checkedCheckmarkColorChanged();
    if (m_uncheckedCheckmarkColor.followsTheme() && m_uncheckedCheckmarkColor.update(QColor(Qt::transparent)))
        emit uncheckedCheckmarkColorChanged();
    if (m_checkedBoxColor.followsTheme() && m_checkedBoxColor.update(ThemeController::instance()->colors()->primary()))
        emit checkedBoxColorChanged();
    if (m_uncheckedBoxColor.followsTheme() && m_uncheckedBoxColor.update(QColor(Qt::transparent)))
        emit uncheckedBoxColorChanged();
    if (m_disabledCheckedBoxColor.followsTheme() && m_disabledCheckedBoxColor.update(_disabledInk()))
        emit disabledCheckedBoxColorChanged();
    if (m_disabledUncheckedBoxColor.followsTheme() && m_disabledUncheckedBoxColor.update(QColor(Qt::transparent)))
        emit disabledUncheckedBoxColorChanged();
    if (m_disabledIndeterminateBoxColor.followsTheme() && m_disabledIndeterminateBoxColor.update(_disabledInk()))
        emit disabledIndeterminateBoxColorChanged();
    if (m_checkedBorderColor.followsTheme() && m_checkedBorderColor.update(ThemeController::instance()->colors()->primary()))
        emit checkedBorderColorChanged();
    if (m_uncheckedBorderColor.followsTheme() && m_uncheckedBorderColor.update(ThemeController::instance()->colors()->onSurfaceVariant()))
        emit uncheckedBorderColorChanged();
    if (m_disabledBorderColor.followsTheme() && m_disabledBorderColor.update(_disabledInk()))
        emit disabledBorderColorChanged();
    if (m_disabledUncheckedBorderColor.followsTheme() && m_disabledUncheckedBorderColor.update(_disabledInk()))
        emit disabledUncheckedBorderColorChanged();
    if (m_disabledIndeterminateBorderColor.followsTheme() && m_disabledIndeterminateBorderColor.update(_disabledInk()))
        emit disabledIndeterminateBorderColorChanged();
}

void CheckboxColors::setCheckedCheckmarkColor(QColor value)
{
    if (!m_checkedCheckmarkColor.assign(value))
        return;
    emit checkedCheckmarkColorChanged();
}

void CheckboxColors::setUncheckedCheckmarkColor(QColor value)
{
    if (!m_uncheckedCheckmarkColor.assign(value))
        return;
    emit uncheckedCheckmarkColorChanged();
}

void CheckboxColors::setCheckedBoxColor(QColor value)
{
    if (!m_checkedBoxColor.assign(value))
        return;
    emit checkedBoxColorChanged();
}

void CheckboxColors::setUncheckedBoxColor(QColor value)
{
    if (!m_uncheckedBoxColor.assign(value))
        return;
    emit uncheckedBoxColorChanged();
}

void CheckboxColors::setDisabledCheckedBoxColor(QColor value)
{
    if (!m_disabledCheckedBoxColor.assign(value))
        return;
    emit disabledCheckedBoxColorChanged();
}

void CheckboxColors::setDisabledUncheckedBoxColor(QColor value)
{
    if (!m_disabledUncheckedBoxColor.assign(value))
        return;
    emit disabledUncheckedBoxColorChanged();
}

void CheckboxColors::setDisabledIndeterminateBoxColor(QColor value)
{
    if (!m_disabledIndeterminateBoxColor.assign(value))
        return;
    emit disabledIndeterminateBoxColorChanged();
}

void CheckboxColors::setCheckedBorderColor(QColor value)
{
    if (!m_checkedBorderColor.assign(value))
        return;
    emit checkedBorderColorChanged();
}

void CheckboxColors::setUncheckedBorderColor(QColor value)
{
    if (!m_uncheckedBorderColor.assign(value))
        return;
    emit uncheckedBorderColorChanged();
}

void CheckboxColors::setDisabledBorderColor(QColor value)
{
    if (!m_disabledBorderColor.assign(value))
        return;
    emit disabledBorderColorChanged();
}

void CheckboxColors::setDisabledUncheckedBorderColor(QColor value)
{
    if (!m_disabledUncheckedBorderColor.assign(value))
        return;
    emit disabledUncheckedBorderColorChanged();
}

void CheckboxColors::setDisabledIndeterminateBorderColor(QColor value)
{
    if (!m_disabledIndeterminateBorderColor.assign(value))
        return;
    emit disabledIndeterminateBorderColorChanged();
}

CheckboxColors *CheckboxColors::copy(const QVariantMap &overrides) const
{
    auto *result = new CheckboxColors;
    style::copyProperties(this, result, overrides);
    return result;
}

} // namespace md3e
