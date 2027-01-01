#include "SearchBarColors.h"

namespace md3e {

SearchBarColors::SearchBarColors(QObject *parent) : SearchBarColors(Variant::Standard, parent) {}

SearchBarColors::SearchBarColors(Variant variant, QObject *parent) : QObject(parent), m_variant(variant)
{
    m_inputFieldColors.set(this, new TextFieldColors(this));
    m_inputFieldColors->setFocusedContainerColor(Qt::transparent);
    m_inputFieldColors->setUnfocusedContainerColor(Qt::transparent);
    m_inputFieldColors->setDisabledContainerColor(Qt::transparent);
    m_inputFieldColors->setErrorContainerColor(Qt::transparent);
    m_inputFieldColors->setFocusedIndicatorColor(Qt::transparent);
    m_inputFieldColors->setUnfocusedIndicatorColor(Qt::transparent);
    m_inputFieldColors->setDisabledIndicatorColor(Qt::transparent);
    m_inputFieldColors->setErrorIndicatorColor(Qt::transparent);
    connect(Appearance::instance(), &Appearance::tokensChanged, this, &SearchBarColors::refresh);
    refresh();
}

void SearchBarColors::refresh()
{
    const char *role = m_variant == Variant::Contained ? "search.fullScreenColor"
        : m_variant == Variant::AppBar ? "appBar.searchContainerColor" : "search.containerColor";
    if (m_containerColor.followsTheme() && m_containerColor.update(Appearance::token(role).value<QColor>()))
        emit containerColorChanged();
    if (m_dividerColor.followsTheme() && m_dividerColor.update(Appearance::token("dividerColor").value<QColor>()))
        emit dividerColorChanged();
}

void SearchBarColors::setContainerColor(QColor value)
{
    if (!m_containerColor.assign(value))
        return;
    emit containerColorChanged();
}

void SearchBarColors::setDividerColor(QColor value)
{
    if (!m_dividerColor.assign(value))
        return;
    emit dividerColorChanged();
}

void SearchBarColors::setInputFieldColors(TextFieldColors *value)
{
    if (value == m_inputFieldColors)
        return;
    m_inputFieldColors.set(this, value);
    emit inputFieldColorsChanged();
}

SearchBarColors *SearchBarColors::copy(const QVariantMap &overrides) const
{
    auto *result = new SearchBarColors;
    style::copyProperties(this, result, overrides);
    return result;
}

} // namespace md3e
