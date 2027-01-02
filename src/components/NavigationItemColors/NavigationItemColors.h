#pragma once

#include "../Style/StyleValues.h"

namespace md3e {

class NavigationItemColors : public QObject {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(QColor _disabledInk READ _disabledInk NOTIFY _disabledInkChanged FINAL)
    Q_PROPERTY(QColor selectedIconColor READ selectedIconColor WRITE setSelectedIconColor NOTIFY selectedIconColorChanged FINAL)
    Q_PROPERTY(QColor selectedTextColor READ selectedTextColor WRITE setSelectedTextColor NOTIFY selectedTextColorChanged FINAL)
    Q_PROPERTY(QColor selectedTextColorStartIconPosition READ selectedTextColorStartIconPosition WRITE setSelectedTextColorStartIconPosition NOTIFY selectedTextColorStartIconPositionChanged FINAL)
    Q_PROPERTY(QColor selectedIndicatorColor READ selectedIndicatorColor WRITE setSelectedIndicatorColor NOTIFY selectedIndicatorColorChanged FINAL)
    Q_PROPERTY(QColor unselectedIconColor READ unselectedIconColor WRITE setUnselectedIconColor NOTIFY unselectedIconColorChanged FINAL)
    Q_PROPERTY(QColor unselectedTextColor READ unselectedTextColor WRITE setUnselectedTextColor NOTIFY unselectedTextColorChanged FINAL)
    Q_PROPERTY(QColor disabledIconColor READ disabledIconColor WRITE setDisabledIconColor NOTIFY disabledIconColorChanged FINAL)
    Q_PROPERTY(QColor disabledTextColor READ disabledTextColor WRITE setDisabledTextColor NOTIFY disabledTextColorChanged FINAL)

  public:
    explicit NavigationItemColors(QObject *parent = nullptr);
    QColor _disabledInk() const { return m__disabledInk.get(); }
    QColor selectedIconColor() const { return m_selectedIconColor.get(); }
    void setSelectedIconColor(QColor value);
    QColor selectedTextColor() const { return m_selectedTextColor.get(); }
    void setSelectedTextColor(QColor value);
    QColor selectedTextColorStartIconPosition() const { return m_selectedTextColorStartIconPosition.get(); }
    void setSelectedTextColorStartIconPosition(QColor value);
    QColor selectedIndicatorColor() const { return m_selectedIndicatorColor.get(); }
    void setSelectedIndicatorColor(QColor value);
    QColor unselectedIconColor() const { return m_unselectedIconColor.get(); }
    void setUnselectedIconColor(QColor value);
    QColor unselectedTextColor() const { return m_unselectedTextColor.get(); }
    void setUnselectedTextColor(QColor value);
    QColor disabledIconColor() const { return m_disabledIconColor.get(); }
    void setDisabledIconColor(QColor value);
    QColor disabledTextColor() const { return m_disabledTextColor.get(); }
    void setDisabledTextColor(QColor value);
    Q_INVOKABLE QColor resolveIcon(bool enabled, bool selected) const;
    Q_INVOKABLE QColor resolveText(bool enabled, bool selected, bool startPosition = false) const;
    Q_INVOKABLE NavigationItemColors *copy(const QVariantMap &overrides = {}) const;

  signals:
    void _disabledInkChanged();
    void selectedIconColorChanged();
    void selectedTextColorChanged();
    void selectedTextColorStartIconPositionChanged();
    void selectedIndicatorColorChanged();
    void unselectedIconColorChanged();
    void unselectedTextColorChanged();
    void disabledIconColorChanged();
    void disabledTextColorChanged();

  private:
    void refresh();
    style::Value<QColor> m__disabledInk;
    style::Value<QColor> m_selectedIconColor;
    style::Value<QColor> m_selectedTextColor;
    style::Value<QColor> m_selectedTextColorStartIconPosition;
    style::Value<QColor> m_selectedIndicatorColor;
    style::Value<QColor> m_unselectedIconColor;
    style::Value<QColor> m_unselectedTextColor;
    style::Value<QColor> m_disabledIconColor;
    style::Value<QColor> m_disabledTextColor;
};

} // namespace md3e
