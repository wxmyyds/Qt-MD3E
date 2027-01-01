#include "SliderColors.h"

namespace md3e {

SliderColors::SliderColors(QObject *parent) : QObject(parent)
{
    connect(Appearance::instance(), &Appearance::tokensChanged, this, &SliderColors::refresh);
    refresh();
}

void SliderColors::refresh()
{
    if (m_thumbColor.followsTheme() && m_thumbColor.update(Appearance::token("slider.handleColor").value<QColor>()))
        emit thumbColorChanged();
    if (m_activeTrackColor.followsTheme() && m_activeTrackColor.update(Appearance::token("slider.activeTrackColor").value<QColor>()))
        emit activeTrackColorChanged();
    if (m_activeTickColor.followsTheme() && m_activeTickColor.update(Appearance::token("slider.activeTickColor").value<QColor>()))
        emit activeTickColorChanged();
    if (m_inactiveTrackColor.followsTheme() && m_inactiveTrackColor.update(Appearance::token("slider.inactiveTrackColor").value<QColor>()))
        emit inactiveTrackColorChanged();
    if (m_inactiveTickColor.followsTheme() && m_inactiveTickColor.update(Appearance::token("slider.inactiveTickColor").value<QColor>()))
        emit inactiveTickColorChanged();
    if (m__disabledThumbRaw.followsTheme() && m__disabledThumbRaw.update(ColorPalette::applyAlpha(Appearance::token("slider.disabledColor").value<QColor>(), Appearance::token("slider.disabledHandleOpacity").toReal())))
        emit _disabledThumbRawChanged();
    if (m_disabledThumbColor.followsTheme() && m_disabledThumbColor.update(style::tint(ThemeController::instance()->colors()->surface(), _disabledThumbRaw())))
        emit disabledThumbColorChanged();
    if (m_disabledActiveTrackColor.followsTheme() && m_disabledActiveTrackColor.update(ColorPalette::applyAlpha(Appearance::token("slider.disabledColor").value<QColor>(), Appearance::token("slider.disabledActiveOpacity").toReal())))
        emit disabledActiveTrackColorChanged();
    if (m_disabledActiveTickColor.followsTheme() && m_disabledActiveTickColor.update(ColorPalette::applyAlpha(Appearance::token("slider.disabledColor").value<QColor>(), Appearance::token("slider.disabledInactiveOpacity").toReal())))
        emit disabledActiveTickColorChanged();
    if (m_disabledInactiveTrackColor.followsTheme() && m_disabledInactiveTrackColor.update(ColorPalette::applyAlpha(Appearance::token("slider.disabledColor").value<QColor>(), Appearance::token("slider.disabledInactiveOpacity").toReal())))
        emit disabledInactiveTrackColorChanged();
    if (m_disabledInactiveTickColor.followsTheme() && m_disabledInactiveTickColor.update(ColorPalette::applyAlpha(Appearance::token("slider.disabledColor").value<QColor>(), Appearance::token("slider.disabledActiveOpacity").toReal())))
        emit disabledInactiveTickColorChanged();
}

void SliderColors::setThumbColor(QColor value)
{
    if (!m_thumbColor.assign(value))
        return;
    emit thumbColorChanged();
}

void SliderColors::setActiveTrackColor(QColor value)
{
    if (!m_activeTrackColor.assign(value))
        return;
    emit activeTrackColorChanged();
}

void SliderColors::setActiveTickColor(QColor value)
{
    if (!m_activeTickColor.assign(value))
        return;
    emit activeTickColorChanged();
}

void SliderColors::setInactiveTrackColor(QColor value)
{
    if (!m_inactiveTrackColor.assign(value))
        return;
    emit inactiveTrackColorChanged();
}

void SliderColors::setInactiveTickColor(QColor value)
{
    if (!m_inactiveTickColor.assign(value))
        return;
    emit inactiveTickColorChanged();
}

void SliderColors::setDisabledThumbColor(QColor value)
{
    if (!m_disabledThumbColor.assign(value))
        return;
    emit disabledThumbColorChanged();
}

void SliderColors::setDisabledActiveTrackColor(QColor value)
{
    if (!m_disabledActiveTrackColor.assign(value))
        return;
    emit disabledActiveTrackColorChanged();
}

void SliderColors::setDisabledActiveTickColor(QColor value)
{
    if (!m_disabledActiveTickColor.assign(value))
        return;
    emit disabledActiveTickColorChanged();
}

void SliderColors::setDisabledInactiveTrackColor(QColor value)
{
    if (!m_disabledInactiveTrackColor.assign(value))
        return;
    emit disabledInactiveTrackColorChanged();
}

void SliderColors::setDisabledInactiveTickColor(QColor value)
{
    if (!m_disabledInactiveTickColor.assign(value))
        return;
    emit disabledInactiveTickColorChanged();
}

QColor SliderColors::resolvedThumbColor(bool enabled) const
{
    return enabled ? thumbColor() : disabledThumbColor();
}

QColor SliderColors::resolvedTrackColor(bool enabled, bool active) const
{
    if (enabled) return active ? activeTrackColor() : inactiveTrackColor();
    return active ? disabledActiveTrackColor() : disabledInactiveTrackColor();
}

QColor SliderColors::resolvedTickColor(bool enabled, bool active) const
{
    if (enabled) return active ? activeTickColor() : inactiveTickColor();
    return active ? disabledActiveTickColor() : disabledInactiveTickColor();
}

SliderColors *SliderColors::copy(const QVariantMap &overrides) const
{
    auto *result = new SliderColors;
    style::copyProperties(this, result, overrides);
    return result;
}

} // namespace md3e
