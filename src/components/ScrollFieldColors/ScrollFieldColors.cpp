#include "ScrollFieldColors.h"

namespace md3e {

ScrollFieldColors::ScrollFieldColors(QObject *parent) : QObject(parent)
{
    connect(Appearance::instance(), &Appearance::tokensChanged, this, &ScrollFieldColors::refresh);
    refresh();
}

void ScrollFieldColors::refresh()
{
    if (m_containerColor.followsTheme() && m_containerColor.update(Appearance::token("scrollField.containerColor").value<QColor>()))
        emit containerColorChanged();
    if (m_contentColor.followsTheme() && m_contentColor.update(Appearance::token("scrollField.contentColor").value<QColor>()))
        emit contentColorChanged();
    if (m_selectedContentColor.followsTheme() && m_selectedContentColor.update(Appearance::token("scrollField.selectedContentColor").value<QColor>()))
        emit selectedContentColorChanged();
    if (m_disabledContainerColor.followsTheme() && m_disabledContainerColor.update(ColorPalette::applyAlpha(Appearance::token("scrollField.containerColor").value<QColor>(), Appearance::token("scrollField.disabledOpacity").toReal())))
        emit disabledContainerColorChanged();
    if (m_disabledContentColor.followsTheme() && m_disabledContentColor.update(ColorPalette::applyAlpha(Appearance::token("scrollField.disabledColor").value<QColor>(), Appearance::token("scrollField.disabledOpacity").toReal())))
        emit disabledContentColorChanged();
    if (m_disabledSelectedContentColor.followsTheme() && m_disabledSelectedContentColor.update(ColorPalette::applyAlpha(Appearance::token("scrollField.disabledColor").value<QColor>(), Appearance::token("scrollField.disabledOpacity").toReal())))
        emit disabledSelectedContentColorChanged();
}

void ScrollFieldColors::setContainerColor(QColor value)
{
    if (!m_containerColor.assign(value))
        return;
    emit containerColorChanged();
}

void ScrollFieldColors::setContentColor(QColor value)
{
    if (!m_contentColor.assign(value))
        return;
    emit contentColorChanged();
}

void ScrollFieldColors::setSelectedContentColor(QColor value)
{
    if (!m_selectedContentColor.assign(value))
        return;
    emit selectedContentColorChanged();
}

void ScrollFieldColors::setDisabledContainerColor(QColor value)
{
    if (!m_disabledContainerColor.assign(value))
        return;
    emit disabledContainerColorChanged();
}

void ScrollFieldColors::setDisabledContentColor(QColor value)
{
    if (!m_disabledContentColor.assign(value))
        return;
    emit disabledContentColorChanged();
}

void ScrollFieldColors::setDisabledSelectedContentColor(QColor value)
{
    if (!m_disabledSelectedContentColor.assign(value))
        return;
    emit disabledSelectedContentColorChanged();
}

ScrollFieldColors *ScrollFieldColors::copy(const QVariantMap &overrides) const
{
    auto *result = new ScrollFieldColors;
    style::copyProperties(this, result, overrides);
    return result;
}

} // namespace md3e
