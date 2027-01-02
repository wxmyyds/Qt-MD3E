#pragma once

#include "../Style/StyleValues.h"

namespace md3e {

class SelectableMenuItemColors : public QObject {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(QColor textColor READ textColor WRITE setTextColor NOTIFY textColorChanged FINAL REQUIRED)
    Q_PROPERTY(QColor containerColor READ containerColor WRITE setContainerColor NOTIFY containerColorChanged FINAL REQUIRED)
    Q_PROPERTY(QColor leadingIconColor READ leadingIconColor WRITE setLeadingIconColor NOTIFY leadingIconColorChanged FINAL REQUIRED)
    Q_PROPERTY(QColor trailingContentColor READ trailingContentColor WRITE setTrailingContentColor NOTIFY trailingContentColorChanged FINAL REQUIRED)
    Q_PROPERTY(QColor disabledTextColor READ disabledTextColor WRITE setDisabledTextColor NOTIFY disabledTextColorChanged FINAL REQUIRED)
    Q_PROPERTY(QColor disabledContainerColor READ disabledContainerColor WRITE setDisabledContainerColor NOTIFY disabledContainerColorChanged FINAL REQUIRED)
    Q_PROPERTY(QColor disabledLeadingIconColor READ disabledLeadingIconColor WRITE setDisabledLeadingIconColor NOTIFY disabledLeadingIconColorChanged FINAL REQUIRED)
    Q_PROPERTY(QColor disabledTrailingContentColor READ disabledTrailingContentColor WRITE setDisabledTrailingContentColor NOTIFY disabledTrailingContentColorChanged FINAL REQUIRED)
    Q_PROPERTY(QColor selectedTextColor READ selectedTextColor WRITE setSelectedTextColor NOTIFY selectedTextColorChanged FINAL REQUIRED)
    Q_PROPERTY(QColor selectedContainerColor READ selectedContainerColor WRITE setSelectedContainerColor NOTIFY selectedContainerColorChanged FINAL REQUIRED)
    Q_PROPERTY(QColor selectedLeadingIconColor READ selectedLeadingIconColor WRITE setSelectedLeadingIconColor NOTIFY selectedLeadingIconColorChanged FINAL REQUIRED)
    Q_PROPERTY(QColor selectedTrailingContentColor READ selectedTrailingContentColor WRITE setSelectedTrailingContentColor NOTIFY selectedTrailingContentColorChanged FINAL REQUIRED)

  public:
    explicit SelectableMenuItemColors(QObject *parent = nullptr);
    QColor textColor() const { return m_textColor.get(); }
    void setTextColor(QColor value);
    QColor containerColor() const { return m_containerColor.get(); }
    void setContainerColor(QColor value);
    QColor leadingIconColor() const { return m_leadingIconColor.get(); }
    void setLeadingIconColor(QColor value);
    QColor trailingContentColor() const { return m_trailingContentColor.get(); }
    void setTrailingContentColor(QColor value);
    QColor disabledTextColor() const { return m_disabledTextColor.get(); }
    void setDisabledTextColor(QColor value);
    QColor disabledContainerColor() const { return m_disabledContainerColor.get(); }
    void setDisabledContainerColor(QColor value);
    QColor disabledLeadingIconColor() const { return m_disabledLeadingIconColor.get(); }
    void setDisabledLeadingIconColor(QColor value);
    QColor disabledTrailingContentColor() const { return m_disabledTrailingContentColor.get(); }
    void setDisabledTrailingContentColor(QColor value);
    QColor selectedTextColor() const { return m_selectedTextColor.get(); }
    void setSelectedTextColor(QColor value);
    QColor selectedContainerColor() const { return m_selectedContainerColor.get(); }
    void setSelectedContainerColor(QColor value);
    QColor selectedLeadingIconColor() const { return m_selectedLeadingIconColor.get(); }
    void setSelectedLeadingIconColor(QColor value);
    QColor selectedTrailingContentColor() const { return m_selectedTrailingContentColor.get(); }
    void setSelectedTrailingContentColor(QColor value);
    Q_INVOKABLE SelectableMenuItemColors *copy(const QVariantMap &overrides = {}) const;

  signals:
    void textColorChanged();
    void containerColorChanged();
    void leadingIconColorChanged();
    void trailingContentColorChanged();
    void disabledTextColorChanged();
    void disabledContainerColorChanged();
    void disabledLeadingIconColorChanged();
    void disabledTrailingContentColorChanged();
    void selectedTextColorChanged();
    void selectedContainerColorChanged();
    void selectedLeadingIconColorChanged();
    void selectedTrailingContentColorChanged();

  private:
    friend class MenuDefaults;
    void refresh();
    bool m_vibrant = false;
    style::Value<QColor> m_textColor;
    style::Value<QColor> m_containerColor;
    style::Value<QColor> m_leadingIconColor;
    style::Value<QColor> m_trailingContentColor;
    style::Value<QColor> m_disabledTextColor;
    style::Value<QColor> m_disabledContainerColor;
    style::Value<QColor> m_disabledLeadingIconColor;
    style::Value<QColor> m_disabledTrailingContentColor;
    style::Value<QColor> m_selectedTextColor;
    style::Value<QColor> m_selectedContainerColor;
    style::Value<QColor> m_selectedLeadingIconColor;
    style::Value<QColor> m_selectedTrailingContentColor;
};

} // namespace md3e
