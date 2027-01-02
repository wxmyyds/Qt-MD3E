#pragma once

#include "../Style/StyleValues.h"

namespace md3e {

class ButtonColors : public QObject {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(QColor containerColor READ containerColor WRITE setContainerColor NOTIFY containerColorChanged FINAL)
    Q_PROPERTY(QColor contentColor READ contentColor WRITE setContentColor NOTIFY contentColorChanged FINAL)
    Q_PROPERTY(QColor disabledContainerColor READ disabledContainerColor WRITE setDisabledContainerColor NOTIFY disabledContainerColorChanged FINAL)
    Q_PROPERTY(QColor disabledContentColor READ disabledContentColor WRITE setDisabledContentColor NOTIFY disabledContentColorChanged FINAL)

  public:
    explicit ButtonColors(QObject *parent = nullptr);
    QColor containerColor() const { return m_containerColor.get(); }
    void setContainerColor(QColor value);
    QColor contentColor() const { return m_contentColor.get(); }
    void setContentColor(QColor value);
    QColor disabledContainerColor() const { return m_disabledContainerColor.get(); }
    void setDisabledContainerColor(QColor value);
    QColor disabledContentColor() const { return m_disabledContentColor.get(); }
    void setDisabledContentColor(QColor value);
    Q_INVOKABLE ButtonColors *copy(const QVariantMap &overrides = {}) const;

  signals:
    void containerColorChanged();
    void contentColorChanged();
    void disabledContainerColorChanged();
    void disabledContentColorChanged();

  private:
    friend class ButtonDefaults;
    enum class Variant { Filled, Elevated, Tonal, Outlined, Text };
    explicit ButtonColors(Variant variant, QObject *parent = nullptr);
    void refresh();
    const Variant m_variant;
    style::Value<QColor> m_containerColor;
    style::Value<QColor> m_contentColor;
    style::Value<QColor> m_disabledContainerColor;
    style::Value<QColor> m_disabledContentColor;
};

} // namespace md3e
