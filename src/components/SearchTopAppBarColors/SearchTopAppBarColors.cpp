#include "SearchTopAppBarColors.h"

namespace md3e {

SearchTopAppBarColors::SearchTopAppBarColors(QObject *parent) : QObject(parent)
{
    m_searchBarColors.set(this, new SearchBarColors(SearchBarColors::Variant::AppBar, this));
    connect(Appearance::instance(), &Appearance::tokensChanged, this, &SearchTopAppBarColors::refresh);
    refresh();
}

void SearchTopAppBarColors::refresh()
{
    if (m_scrolledSearchBarContainerColor.followsTheme() && m_scrolledSearchBarContainerColor.update(Appearance::token("appBar.scrolledSearchContainerColor").value<QColor>()))
        emit scrolledSearchBarContainerColorChanged();
    if (m_appBarContainerColor.followsTheme() && m_appBarContainerColor.update(Appearance::token("appBar.containerColor").value<QColor>()))
        emit appBarContainerColorChanged();
    if (m_scrolledAppBarContainerColor.followsTheme() && m_scrolledAppBarContainerColor.update(Appearance::token("appBar.scrolledContainerColor").value<QColor>()))
        emit scrolledAppBarContainerColorChanged();
    if (m_appBarNavigationIconColor.followsTheme() && m_appBarNavigationIconColor.update(Appearance::token("appBar.navigationIconColor").value<QColor>()))
        emit appBarNavigationIconColorChanged();
    if (m_appBarActionIconColor.followsTheme() && m_appBarActionIconColor.update(Appearance::token("appBar.actionIconColor").value<QColor>()))
        emit appBarActionIconColorChanged();
}

void SearchTopAppBarColors::setSearchBarColors(SearchBarColors *value)
{
    if (value == m_searchBarColors)
        return;
    m_searchBarColors.set(this, value);
    emit searchBarColorsChanged();
}

void SearchTopAppBarColors::setScrolledSearchBarContainerColor(QColor value)
{
    if (!m_scrolledSearchBarContainerColor.assign(value))
        return;
    emit scrolledSearchBarContainerColorChanged();
}

void SearchTopAppBarColors::setAppBarContainerColor(QColor value)
{
    if (!m_appBarContainerColor.assign(value))
        return;
    emit appBarContainerColorChanged();
}

void SearchTopAppBarColors::setScrolledAppBarContainerColor(QColor value)
{
    if (!m_scrolledAppBarContainerColor.assign(value))
        return;
    emit scrolledAppBarContainerColorChanged();
}

void SearchTopAppBarColors::setAppBarNavigationIconColor(QColor value)
{
    if (!m_appBarNavigationIconColor.assign(value))
        return;
    emit appBarNavigationIconColorChanged();
}

void SearchTopAppBarColors::setAppBarActionIconColor(QColor value)
{
    if (!m_appBarActionIconColor.assign(value))
        return;
    emit appBarActionIconColorChanged();
}

SearchTopAppBarColors *SearchTopAppBarColors::copy(const QVariantMap &overrides) const
{
    auto *result = new SearchTopAppBarColors;
    style::copyProperties(this, result, overrides);
    return result;
}

} // namespace md3e
