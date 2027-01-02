#include "FloatingToolbarColors.h"

namespace md3e {

FloatingToolbarColors::FloatingToolbarColors(QObject *parent) : QObject(parent)
{
    connect(Appearance::instance(), &Appearance::tokensChanged, this, &FloatingToolbarColors::refresh);
    refresh();
}

void FloatingToolbarColors::refresh()
{
    if (m_toolbarContainerColor.followsTheme() && m_toolbarContainerColor.update(_vibrant() ? Appearance::token("toolbar.vibrantContainerColor").value<QColor>() : Appearance::token("toolbar.standardContainerColor").value<QColor>()))
        emit toolbarContainerColorChanged();
    if (m_toolbarContentColor.followsTheme() && m_toolbarContentColor.update(_vibrant() ? Appearance::token("toolbar.vibrantContentColor").value<QColor>() : Appearance::token("toolbar.standardContentColor").value<QColor>()))
        emit toolbarContentColorChanged();
    if (m_fabContainerColor.followsTheme() && m_fabContainerColor.update(_vibrant() ? Appearance::token("toolbar.vibrantFabContainerColor").value<QColor>() : Appearance::token("toolbar.standardFabContainerColor").value<QColor>()))
        emit fabContainerColorChanged();
    if (m_fabContentColor.followsTheme() && m_fabContentColor.update(_vibrant() ? Appearance::token("toolbar.vibrantFabContentColor").value<QColor>() : Appearance::token("toolbar.standardFabContentColor").value<QColor>()))
        emit fabContentColorChanged();
}

void FloatingToolbarColors::set_vibrant(bool value)
{
    if (!m__vibrant.assign(value))
        return;
    refresh();
    emit _vibrantChanged();
}

void FloatingToolbarColors::setToolbarContainerColor(QColor value)
{
    if (!m_toolbarContainerColor.assign(value))
        return;
    emit toolbarContainerColorChanged();
}

void FloatingToolbarColors::setToolbarContentColor(QColor value)
{
    if (!m_toolbarContentColor.assign(value))
        return;
    emit toolbarContentColorChanged();
}

void FloatingToolbarColors::setFabContainerColor(QColor value)
{
    if (!m_fabContainerColor.assign(value))
        return;
    emit fabContainerColorChanged();
}

void FloatingToolbarColors::setFabContentColor(QColor value)
{
    if (!m_fabContentColor.assign(value))
        return;
    emit fabContentColorChanged();
}

FloatingToolbarColors *FloatingToolbarColors::copy(const QVariantMap &overrides) const
{
    auto *result = new FloatingToolbarColors;
    style::copyProperties(this, result, overrides);
    return result;
}

} // namespace md3e
