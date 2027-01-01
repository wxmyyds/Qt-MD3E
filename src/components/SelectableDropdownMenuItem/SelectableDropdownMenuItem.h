#pragma once

#include "../Button/ButtonReference.h"

#include "../DropdownMenuItem/MenuItemBase.h"
#include "../SelectableMenuItemColors/SelectableMenuItemColors.h"
#include "../MenuItemShapes/MenuItemShapes.h"
#include <QtQml/qqmlregistration.h>

namespace md3e {
class SelectableDropdownMenuItem : public MenuItemBase {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(bool selected READ selected WRITE setSelected NOTIFY selectedChanged REQUIRED FINAL)
    Q_PROPERTY(QJSValue onClick READ onClick WRITE setOnClick NOTIFY onClickChanged REQUIRED FINAL)
    Q_PROPERTY(MenuItemShapes *shapes READ shapes WRITE setShapes NOTIFY shapesChanged REQUIRED FINAL)
    Q_PROPERTY(QQmlComponent *selectedLeadingIcon READ selectedLeadingIcon WRITE setSelectedLeadingIcon NOTIFY selectedLeadingIconChanged FINAL)
    Q_PROPERTY(SelectableMenuItemColors *colors READ colors WRITE setColors NOTIFY colorsChanged FINAL)
  public:
    explicit SelectableDropdownMenuItem(QQuickItem *parent = nullptr);
    bool selected() const { return m_selected; }
    void setSelected(bool value)
    {
        if (m_selected == value)
            return;
        m_selected = value;
        refresh();
        emit selectedChanged();
    }
    QJSValue onClick() const { return m_onClick; }
    void setOnClick(const QJSValue &value)
    {
        if (m_onClick.strictlyEquals(value))
            return;
        m_onClick = value;
        refresh();
        emit onClickChanged();
    }
    MenuItemShapes *shapes() const { return m_shapes; }
    void setShapes(MenuItemShapes* value);
    QQmlComponent *selectedLeadingIcon() const { return m_selectedLeadingIcon; }
    void setSelectedLeadingIcon(QQmlComponent* value)
    {
        if (m_selectedLeadingIcon == value)
            return;
        m_selectedLeadingIcon = value;
        refresh();
        emit selectedLeadingIconChanged();
    }
    SelectableMenuItemColors *colors() const { return m_colors; }
    void setColors(SelectableMenuItemColors* value);
  signals:
    void selectedChanged();
    void onClickChanged();
    void shapesChanged();
    void selectedLeadingIconChanged();
    void colorsChanged();
  private:
    void arrange() override;
    void activate() override;
    bool m_selected = false;
    QJSValue m_onClick;
    button::Reference<MenuItemShapes> m_shapes;
    QPointer<QQmlComponent> m_selectedLeadingIcon;
    button::Reference<SelectableMenuItemColors> m_colors;
};
} // namespace md3e
