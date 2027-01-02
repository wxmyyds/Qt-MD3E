#pragma once

#include "../Button/ButtonReference.h"

#include "../DropdownMenuItem/MenuItemBase.h"
#include "../SelectableMenuItemColors/SelectableMenuItemColors.h"
#include "../MenuItemShapes/MenuItemShapes.h"
#include <QtQml/qqmlregistration.h>

namespace md3e {
class CheckableDropdownMenuItem : public MenuItemBase {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(bool checked READ checked WRITE setChecked NOTIFY checkedChanged REQUIRED FINAL)
    Q_PROPERTY(QJSValue onCheckedChange READ onCheckedChange WRITE setOnCheckedChange NOTIFY onCheckedChangeChanged REQUIRED FINAL)
    Q_PROPERTY(MenuItemShapes *shapes READ shapes WRITE setShapes NOTIFY shapesChanged REQUIRED FINAL)
    Q_PROPERTY(QQmlComponent *checkedLeadingIcon READ checkedLeadingIcon WRITE setCheckedLeadingIcon NOTIFY checkedLeadingIconChanged FINAL)
    Q_PROPERTY(SelectableMenuItemColors *colors READ colors WRITE setColors NOTIFY colorsChanged FINAL)
  public:
    explicit CheckableDropdownMenuItem(QQuickItem *parent = nullptr);
    bool checked() const { return m_checked; }
    void setChecked(bool value)
    {
        if (m_checked == value)
            return;
        m_checked = value;
        refresh();
        emit checkedChanged();
    }
    QJSValue onCheckedChange() const { return m_onCheckedChange; }
    void setOnCheckedChange(const QJSValue &value)
    {
        if (m_onCheckedChange.strictlyEquals(value))
            return;
        m_onCheckedChange = value;
        refresh();
        emit onCheckedChangeChanged();
    }
    MenuItemShapes *shapes() const { return m_shapes; }
    void setShapes(MenuItemShapes* value);
    QQmlComponent *checkedLeadingIcon() const { return m_checkedLeadingIcon; }
    void setCheckedLeadingIcon(QQmlComponent* value)
    {
        if (m_checkedLeadingIcon == value)
            return;
        m_checkedLeadingIcon = value;
        refresh();
        emit checkedLeadingIconChanged();
    }
    SelectableMenuItemColors *colors() const { return m_colors; }
    void setColors(SelectableMenuItemColors* value);
  signals:
    void checkedChanged();
    void onCheckedChangeChanged();
    void shapesChanged();
    void checkedLeadingIconChanged();
    void colorsChanged();
  private:
    void arrange() override;
    void activate() override;
    bool m_checked = false;
    QJSValue m_onCheckedChange;
    button::Reference<MenuItemShapes> m_shapes;
    QPointer<QQmlComponent> m_checkedLeadingIcon;
    button::Reference<SelectableMenuItemColors> m_colors;
};
} // namespace md3e
