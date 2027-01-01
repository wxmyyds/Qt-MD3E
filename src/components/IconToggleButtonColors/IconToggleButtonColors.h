#pragma once

#include "../Style/StyleValues.h"

namespace md3e {

class IconToggleButtonColors : public QObject {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(QColor containerColor READ containerColor WRITE setContainerColor NOTIFY containerColorChanged FINAL)
    Q_PROPERTY(QColor contentColor READ contentColor WRITE setContentColor NOTIFY contentColorChanged FINAL)
    Q_PROPERTY(QColor disabledContainerColor READ disabledContainerColor WRITE setDisabledContainerColor NOTIFY disabledContainerColorChanged FINAL)
    Q_PROPERTY(QColor disabledContentColor READ disabledContentColor WRITE setDisabledContentColor NOTIFY disabledContentColorChanged FINAL)
    Q_PROPERTY(QColor checkedContainerColor READ checkedContainerColor WRITE setCheckedContainerColor NOTIFY checkedContainerColorChanged FINAL)
    Q_PROPERTY(QColor checkedContentColor READ checkedContentColor WRITE setCheckedContentColor NOTIFY checkedContentColorChanged FINAL)
    Q_PROPERTY(bool _followToolbarColors READ _followToolbarColors WRITE set_followToolbarColors NOTIFY _followToolbarColorsChanged FINAL)

  public:
    explicit IconToggleButtonColors(QObject *parent = nullptr);
    QColor containerColor() const { return m_containerColor.get(); }
    void setContainerColor(QColor value);
    QColor contentColor() const { return m_contentColor.get(); }
    void setContentColor(QColor value);
    QColor disabledContainerColor() const { return m_disabledContainerColor.get(); }
    void setDisabledContainerColor(QColor value);
    QColor disabledContentColor() const { return m_disabledContentColor.get(); }
    void setDisabledContentColor(QColor value);
    QColor checkedContainerColor() const { return m_checkedContainerColor.get(); }
    void setCheckedContainerColor(QColor value);
    QColor checkedContentColor() const { return m_checkedContentColor.get(); }
    void setCheckedContentColor(QColor value);
    bool _followToolbarColors() const { return m__followToolbarColors.get(); }
    void set_followToolbarColors(bool value);
    Q_INVOKABLE IconToggleButtonColors *copy(const QVariantMap &overrides = {}) const;

  signals:
    void containerColorChanged();
    void contentColorChanged();
    void disabledContainerColorChanged();
    void disabledContentColorChanged();
    void checkedContainerColorChanged();
    void checkedContentColorChanged();
    void _followToolbarColorsChanged();

  private:
    friend class IconButtonDefaults;
    enum class Variant { Standard, Vibrant, Filled, Tonal, Outlined };
    explicit IconToggleButtonColors(Variant variant, QObject *parent = nullptr);
    void refresh();
    const Variant m_variant;
    style::Value<QColor> m_containerColor;
    style::Value<QColor> m_contentColor;
    style::Value<QColor> m_disabledContainerColor;
    style::Value<QColor> m_disabledContentColor;
    style::Value<QColor> m_checkedContainerColor;
    style::Value<QColor> m_checkedContentColor;
    style::Value<bool> m__followToolbarColors;
};

} // namespace md3e
