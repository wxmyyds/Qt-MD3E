#pragma once

#include "../Style/StyleValues.h"

namespace md3e {

class MenuItemColors : public QObject {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(QColor textColor READ textColor WRITE setTextColor NOTIFY textColorChanged FINAL REQUIRED)
    Q_PROPERTY(QColor leadingIconColor READ leadingIconColor WRITE setLeadingIconColor NOTIFY leadingIconColorChanged FINAL REQUIRED)
    Q_PROPERTY(QColor trailingIconColor READ trailingIconColor WRITE setTrailingIconColor NOTIFY trailingIconColorChanged FINAL REQUIRED)
    Q_PROPERTY(QColor disabledTextColor READ disabledTextColor WRITE setDisabledTextColor NOTIFY disabledTextColorChanged FINAL REQUIRED)
    Q_PROPERTY(QColor disabledLeadingIconColor READ disabledLeadingIconColor WRITE setDisabledLeadingIconColor NOTIFY disabledLeadingIconColorChanged FINAL REQUIRED)
    Q_PROPERTY(QColor disabledTrailingIconColor READ disabledTrailingIconColor WRITE setDisabledTrailingIconColor NOTIFY disabledTrailingIconColorChanged FINAL REQUIRED)
    Q_PROPERTY(QColor containerColor READ containerColor WRITE setContainerColor NOTIFY containerColorChanged FINAL)
    Q_PROPERTY(QColor disabledContainerColor READ disabledContainerColor WRITE setDisabledContainerColor NOTIFY disabledContainerColorChanged FINAL)

  public:
    explicit MenuItemColors(QObject *parent = nullptr);
    QColor textColor() const { return m_textColor.get(); }
    void setTextColor(QColor value);
    QColor leadingIconColor() const { return m_leadingIconColor.get(); }
    void setLeadingIconColor(QColor value);
    QColor trailingIconColor() const { return m_trailingIconColor.get(); }
    void setTrailingIconColor(QColor value);
    QColor disabledTextColor() const { return m_disabledTextColor.get(); }
    void setDisabledTextColor(QColor value);
    QColor disabledLeadingIconColor() const { return m_disabledLeadingIconColor.get(); }
    void setDisabledLeadingIconColor(QColor value);
    QColor disabledTrailingIconColor() const { return m_disabledTrailingIconColor.get(); }
    void setDisabledTrailingIconColor(QColor value);
    QColor containerColor() const { return m_containerColor.get(); }
    void setContainerColor(QColor value);
    QColor disabledContainerColor() const { return m_disabledContainerColor.get(); }
    void setDisabledContainerColor(QColor value);
    Q_INVOKABLE MenuItemColors *copy(const QVariantMap &overrides = {}) const;

  signals:
    void textColorChanged();
    void leadingIconColorChanged();
    void trailingIconColorChanged();
    void disabledTextColorChanged();
    void disabledLeadingIconColorChanged();
    void disabledTrailingIconColorChanged();
    void containerColorChanged();
    void disabledContainerColorChanged();

  private:
    friend class MenuDefaults;
    void refresh();
    bool m_vibrant = false;
    style::Value<QColor> m_textColor;
    style::Value<QColor> m_leadingIconColor;
    style::Value<QColor> m_trailingIconColor;
    style::Value<QColor> m_disabledTextColor;
    style::Value<QColor> m_disabledLeadingIconColor;
    style::Value<QColor> m_disabledTrailingIconColor;
    style::Value<QColor> m_containerColor;
    style::Value<QColor> m_disabledContainerColor;
};

} // namespace md3e
