#pragma once

#include "../Button/ButtonReference.h"

#include "../Style/StyleValues.h"
#include "../SearchBarColors/SearchBarColors.h"

namespace md3e {

class SearchTopAppBarColors : public QObject {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(SearchBarColors * searchBarColors READ searchBarColors WRITE setSearchBarColors NOTIFY searchBarColorsChanged FINAL)
    Q_PROPERTY(QColor scrolledSearchBarContainerColor READ scrolledSearchBarContainerColor WRITE setScrolledSearchBarContainerColor NOTIFY scrolledSearchBarContainerColorChanged FINAL)
    Q_PROPERTY(QColor appBarContainerColor READ appBarContainerColor WRITE setAppBarContainerColor NOTIFY appBarContainerColorChanged FINAL)
    Q_PROPERTY(QColor scrolledAppBarContainerColor READ scrolledAppBarContainerColor WRITE setScrolledAppBarContainerColor NOTIFY scrolledAppBarContainerColorChanged FINAL)
    Q_PROPERTY(QColor appBarNavigationIconColor READ appBarNavigationIconColor WRITE setAppBarNavigationIconColor NOTIFY appBarNavigationIconColorChanged FINAL)
    Q_PROPERTY(QColor appBarActionIconColor READ appBarActionIconColor WRITE setAppBarActionIconColor NOTIFY appBarActionIconColorChanged FINAL)

  public:
    explicit SearchTopAppBarColors(QObject *parent = nullptr);
    SearchBarColors *searchBarColors() const { return m_searchBarColors; }
    void setSearchBarColors(SearchBarColors *value);
    QColor scrolledSearchBarContainerColor() const { return m_scrolledSearchBarContainerColor.get(); }
    void setScrolledSearchBarContainerColor(QColor value);
    QColor appBarContainerColor() const { return m_appBarContainerColor.get(); }
    void setAppBarContainerColor(QColor value);
    QColor scrolledAppBarContainerColor() const { return m_scrolledAppBarContainerColor.get(); }
    void setScrolledAppBarContainerColor(QColor value);
    QColor appBarNavigationIconColor() const { return m_appBarNavigationIconColor.get(); }
    void setAppBarNavigationIconColor(QColor value);
    QColor appBarActionIconColor() const { return m_appBarActionIconColor.get(); }
    void setAppBarActionIconColor(QColor value);
    Q_INVOKABLE SearchTopAppBarColors *copy(const QVariantMap &overrides = {}) const;

  signals:
    void searchBarColorsChanged();
    void scrolledSearchBarContainerColorChanged();
    void appBarContainerColorChanged();
    void scrolledAppBarContainerColorChanged();
    void appBarNavigationIconColorChanged();
    void appBarActionIconColorChanged();

  private:
    void refresh();
    button::Reference<SearchBarColors> m_searchBarColors;
    style::Value<QColor> m_scrolledSearchBarContainerColor;
    style::Value<QColor> m_appBarContainerColor;
    style::Value<QColor> m_scrolledAppBarContainerColor;
    style::Value<QColor> m_appBarNavigationIconColor;
    style::Value<QColor> m_appBarActionIconColor;
};

} // namespace md3e
