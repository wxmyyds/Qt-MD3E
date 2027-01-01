#pragma once

#include "../Button/ButtonReference.h"

#include "../DropdownMenuItem/MenuItemBase.h"
#include "../MenuItemColors/MenuItemColors.h"
#include <QtQml/qqmlregistration.h>

namespace md3e {
class DropdownMenuItem : public MenuItemBase {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(QJSValue onClick READ onClick WRITE setOnClick NOTIFY onClickChanged REQUIRED FINAL)
    Q_PROPERTY(QVariant shape READ shape WRITE setShape NOTIFY shapeChanged FINAL)
    Q_PROPERTY(QQmlComponent *trailingIcon READ trailingIcon WRITE setTrailingIcon NOTIFY trailingIconChanged FINAL)
    Q_PROPERTY(MenuItemColors *colors READ colors WRITE setColors NOTIFY colorsChanged FINAL)
  public:
    explicit DropdownMenuItem(QQuickItem *parent = nullptr);
    QJSValue onClick() const { return m_onClick; }
    void setOnClick(const QJSValue &value)
    {
        if (m_onClick.strictlyEquals(value))
            return;
        m_onClick = value;
        refresh();
        emit onClickChanged();
    }
    QVariant shape() const { return m_shape; }
    void setShape(const QVariant &value)
    {
        if (m_shape == value)
            return;
        m_shape = value;
        refresh();
        emit shapeChanged();
    }
    QQmlComponent *trailingIcon() const { return m_trailingIcon; }
    void setTrailingIcon(QQmlComponent* value)
    {
        if (m_trailingIcon == value)
            return;
        m_trailingIcon = value;
        refresh();
        emit trailingIconChanged();
    }
    MenuItemColors *colors() const { return m_colors; }
    void setColors(MenuItemColors* value);
  signals:
    void onClickChanged();
    void shapeChanged();
    void trailingIconChanged();
    void colorsChanged();
  private:
    void arrange() override;
    void activate() override;
    QJSValue m_onClick;
    QVariant m_shape;
    QPointer<QQmlComponent> m_trailingIcon;
    button::Reference<MenuItemColors> m_colors;
};
} // namespace md3e
