#include "SwitchColors.h"

namespace md3e {

SwitchColors::SwitchColors(QObject *parent) : QObject(parent)
{
    connect(Appearance::instance(), &Appearance::tokensChanged, this, &SwitchColors::refresh);
    refresh();
}

void SwitchColors::refresh()
{
    if (m_checkedThumbColor.followsTheme() && m_checkedThumbColor.update(Appearance::token("switchControl.checkedThumbColor").value<QColor>()))
        emit checkedThumbColorChanged();
    if (m_checkedTrackColor.followsTheme() && m_checkedTrackColor.update(Appearance::token("switchControl.checkedTrackColor").value<QColor>()))
        emit checkedTrackColorChanged();
    if (m_checkedBorderColor.followsTheme() && m_checkedBorderColor.update(Appearance::token("switchControl.checkedBorderColor").value<QColor>()))
        emit checkedBorderColorChanged();
    if (m_checkedIconColor.followsTheme() && m_checkedIconColor.update(Appearance::token("switchControl.checkedIconColor").value<QColor>()))
        emit checkedIconColorChanged();
    if (m_uncheckedThumbColor.followsTheme() && m_uncheckedThumbColor.update(Appearance::token("switchControl.uncheckedThumbColor").value<QColor>()))
        emit uncheckedThumbColorChanged();
    if (m_uncheckedTrackColor.followsTheme() && m_uncheckedTrackColor.update(Appearance::token("switchControl.uncheckedTrackColor").value<QColor>()))
        emit uncheckedTrackColorChanged();
    if (m_uncheckedBorderColor.followsTheme() && m_uncheckedBorderColor.update(Appearance::token("switchControl.uncheckedBorderColor").value<QColor>()))
        emit uncheckedBorderColorChanged();
    if (m_uncheckedIconColor.followsTheme() && m_uncheckedIconColor.update(Appearance::token("switchControl.uncheckedIconColor").value<QColor>()))
        emit uncheckedIconColorChanged();
    if (m_disabledCheckedThumbColor.followsTheme() && m_disabledCheckedThumbColor.update(Appearance::token("switchControl.surfaceColor").value<QColor>()))
        emit disabledCheckedThumbColorChanged();
    if (m_disabledCheckedTrackColor.followsTheme() && m_disabledCheckedTrackColor.update(_overSurface(Appearance::token("switchControl.disabledColor").value<QColor>(), Appearance::token("switchControl.disabledTrackOpacity").toReal())))
        emit disabledCheckedTrackColorChanged();
    if (m_disabledCheckedBorderColor.followsTheme() && m_disabledCheckedBorderColor.update(QColor(Qt::transparent)))
        emit disabledCheckedBorderColorChanged();
    if (m_disabledCheckedIconColor.followsTheme() && m_disabledCheckedIconColor.update(_overSurface(Appearance::token("switchControl.disabledColor").value<QColor>(), Appearance::token("switchControl.disabledContentOpacity").toReal())))
        emit disabledCheckedIconColorChanged();
    if (m_disabledUncheckedThumbColor.followsTheme() && m_disabledUncheckedThumbColor.update(_overSurface(Appearance::token("switchControl.disabledColor").value<QColor>(), Appearance::token("switchControl.disabledContentOpacity").toReal())))
        emit disabledUncheckedThumbColorChanged();
    if (m_disabledUncheckedTrackColor.followsTheme() && m_disabledUncheckedTrackColor.update(_overSurface(Appearance::token("switchControl.disabledContainerColor").value<QColor>(), Appearance::token("switchControl.disabledTrackOpacity").toReal())))
        emit disabledUncheckedTrackColorChanged();
    if (m_disabledUncheckedBorderColor.followsTheme() && m_disabledUncheckedBorderColor.update(_overSurface(Appearance::token("switchControl.disabledColor").value<QColor>(), Appearance::token("switchControl.disabledTrackOpacity").toReal())))
        emit disabledUncheckedBorderColorChanged();
    if (m_disabledUncheckedIconColor.followsTheme() && m_disabledUncheckedIconColor.update(_overSurface(Appearance::token("switchControl.disabledContainerColor").value<QColor>(), Appearance::token("switchControl.disabledContentOpacity").toReal())))
        emit disabledUncheckedIconColorChanged();
}

void SwitchColors::setCheckedThumbColor(QColor value)
{
    if (!m_checkedThumbColor.assign(value))
        return;
    emit checkedThumbColorChanged();
}

void SwitchColors::setCheckedTrackColor(QColor value)
{
    if (!m_checkedTrackColor.assign(value))
        return;
    emit checkedTrackColorChanged();
}

void SwitchColors::setCheckedBorderColor(QColor value)
{
    if (!m_checkedBorderColor.assign(value))
        return;
    emit checkedBorderColorChanged();
}

void SwitchColors::setCheckedIconColor(QColor value)
{
    if (!m_checkedIconColor.assign(value))
        return;
    emit checkedIconColorChanged();
}

void SwitchColors::setUncheckedThumbColor(QColor value)
{
    if (!m_uncheckedThumbColor.assign(value))
        return;
    emit uncheckedThumbColorChanged();
}

void SwitchColors::setUncheckedTrackColor(QColor value)
{
    if (!m_uncheckedTrackColor.assign(value))
        return;
    emit uncheckedTrackColorChanged();
}

void SwitchColors::setUncheckedBorderColor(QColor value)
{
    if (!m_uncheckedBorderColor.assign(value))
        return;
    emit uncheckedBorderColorChanged();
}

void SwitchColors::setUncheckedIconColor(QColor value)
{
    if (!m_uncheckedIconColor.assign(value))
        return;
    emit uncheckedIconColorChanged();
}

void SwitchColors::setDisabledCheckedThumbColor(QColor value)
{
    if (!m_disabledCheckedThumbColor.assign(value))
        return;
    emit disabledCheckedThumbColorChanged();
}

void SwitchColors::setDisabledCheckedTrackColor(QColor value)
{
    if (!m_disabledCheckedTrackColor.assign(value))
        return;
    emit disabledCheckedTrackColorChanged();
}

void SwitchColors::setDisabledCheckedBorderColor(QColor value)
{
    if (!m_disabledCheckedBorderColor.assign(value))
        return;
    emit disabledCheckedBorderColorChanged();
}

void SwitchColors::setDisabledCheckedIconColor(QColor value)
{
    if (!m_disabledCheckedIconColor.assign(value))
        return;
    emit disabledCheckedIconColorChanged();
}

void SwitchColors::setDisabledUncheckedThumbColor(QColor value)
{
    if (!m_disabledUncheckedThumbColor.assign(value))
        return;
    emit disabledUncheckedThumbColorChanged();
}

void SwitchColors::setDisabledUncheckedTrackColor(QColor value)
{
    if (!m_disabledUncheckedTrackColor.assign(value))
        return;
    emit disabledUncheckedTrackColorChanged();
}

void SwitchColors::setDisabledUncheckedBorderColor(QColor value)
{
    if (!m_disabledUncheckedBorderColor.assign(value))
        return;
    emit disabledUncheckedBorderColorChanged();
}

void SwitchColors::setDisabledUncheckedIconColor(QColor value)
{
    if (!m_disabledUncheckedIconColor.assign(value))
        return;
    emit disabledUncheckedIconColorChanged();
}

QColor SwitchColors::_overSurface(const QColor &color, qreal opacity) const
{
    return style::tint(Appearance::token("switchControl.surfaceColor").value<QColor>(),
                       ColorPalette::applyAlpha(color, opacity));
}

SwitchColors *SwitchColors::copy(const QVariantMap &overrides) const
{
    auto *result = new SwitchColors;
    style::copyProperties(this, result, overrides);
    return result;
}

} // namespace md3e
