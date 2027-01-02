#pragma once

#include "../Style/StyleValues.h"

namespace md3e {

class IconButtonColors : public QObject {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(QColor containerColor READ containerColor WRITE setContainerColor NOTIFY containerColorChanged FINAL)
    Q_PROPERTY(QColor contentColor READ contentColor WRITE setContentColor NOTIFY contentColorChanged FINAL)
    Q_PROPERTY(QColor disabledContainerColor READ disabledContainerColor WRITE setDisabledContainerColor NOTIFY disabledContainerColorChanged FINAL)
    Q_PROPERTY(QColor disabledContentColor READ disabledContentColor WRITE setDisabledContentColor NOTIFY disabledContentColorChanged FINAL)
    Q_PROPERTY(bool _followHostContentColor READ _followHostContentColor WRITE set_followHostContentColor NOTIFY _followHostContentColorChanged FINAL)

  public:
    explicit IconButtonColors(QObject *parent = nullptr);
    QColor containerColor() const { return m_containerColor.get(); }
    void setContainerColor(QColor value);
    QColor contentColor() const { return m_contentColor.get(); }
    void setContentColor(QColor value);
    QColor disabledContainerColor() const { return m_disabledContainerColor.get(); }
    void setDisabledContainerColor(QColor value);
    QColor disabledContentColor() const { return m_disabledContentColor.get(); }
    void setDisabledContentColor(QColor value);
    bool _followHostContentColor() const { return m__followHostContentColor.get(); }
    void set_followHostContentColor(bool value);
    Q_INVOKABLE IconButtonColors *copy(const QVariantMap &overrides = {}) const;

  signals:
    void containerColorChanged();
    void contentColorChanged();
    void disabledContainerColorChanged();
    void disabledContentColorChanged();
    void _followHostContentColorChanged();

  private:
    friend class IconButtonDefaults;
    enum class Variant { Standard, Vibrant, Filled, Tonal, Outlined };
    explicit IconButtonColors(Variant variant, QObject *parent = nullptr);
    void refresh();
    const Variant m_variant;
    style::Value<QColor> m_containerColor;
    style::Value<QColor> m_contentColor;
    style::Value<QColor> m_disabledContainerColor;
    style::Value<QColor> m_disabledContentColor;
    style::Value<bool> m__followHostContentColor;
};

} // namespace md3e
