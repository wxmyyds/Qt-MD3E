#include "TopAppBarColors.h"

namespace md3e {

TopAppBarColors::TopAppBarColors(QObject *parent) : QObject(parent)
{
    connect(Appearance::instance(), &Appearance::tokensChanged, this, &TopAppBarColors::refresh);
    refresh();
}

void TopAppBarColors::refresh()
{
    if (m_containerColor.followsTheme() && m_containerColor.update(Appearance::token("appBar.containerColor").value<QColor>()))
        emit containerColorChanged();
    if (m_scrolledContainerColor.followsTheme() && m_scrolledContainerColor.update(Appearance::token("appBar.scrolledContainerColor").value<QColor>()))
        emit scrolledContainerColorChanged();
    if (m_navigationIconContentColor.followsTheme() && m_navigationIconContentColor.update(Appearance::token("appBar.navigationIconColor").value<QColor>()))
        emit navigationIconContentColorChanged();
    if (m_titleContentColor.followsTheme() && m_titleContentColor.update(Appearance::token("appBar.titleColor").value<QColor>()))
        emit titleContentColorChanged();
    if (m_actionIconContentColor.followsTheme() && m_actionIconContentColor.update(Appearance::token("appBar.actionIconColor").value<QColor>()))
        emit actionIconContentColorChanged();
    if (m_subtitleContentColor.followsTheme() && m_subtitleContentColor.update(Appearance::token("appBar.subtitleColor").value<QColor>()))
        emit subtitleContentColorChanged();
}

void TopAppBarColors::setContainerColor(QColor value)
{
    if (!m_containerColor.assign(value))
        return;
    emit containerColorChanged();
}

void TopAppBarColors::setScrolledContainerColor(QColor value)
{
    if (!m_scrolledContainerColor.assign(value))
        return;
    emit scrolledContainerColorChanged();
}

void TopAppBarColors::setNavigationIconContentColor(QColor value)
{
    if (!m_navigationIconContentColor.assign(value))
        return;
    emit navigationIconContentColorChanged();
}

void TopAppBarColors::setTitleContentColor(QColor value)
{
    if (!m_titleContentColor.assign(value))
        return;
    emit titleContentColorChanged();
}

void TopAppBarColors::setActionIconContentColor(QColor value)
{
    if (!m_actionIconContentColor.assign(value))
        return;
    emit actionIconContentColorChanged();
}

void TopAppBarColors::setSubtitleContentColor(QColor value)
{
    if (!m_subtitleContentColor.assign(value))
        return;
    emit subtitleContentColorChanged();
}

QColor TopAppBarColors::containerColorFor(qreal colorTransitionFraction) const
{
    return ColorPalette::mix(scrolledContainerColor(), containerColor(), colorTransitionFraction);
}

TopAppBarColors *TopAppBarColors::copy(const QVariantMap &overrides) const
{
    auto *result = new TopAppBarColors;
    style::copyProperties(this, result, overrides);
    return result;
}

} // namespace md3e
