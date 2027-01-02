#pragma once

#include "../Style/StyleValues.h"

namespace md3e {

class ScrollFieldColors : public QObject {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(QColor containerColor READ containerColor WRITE setContainerColor NOTIFY containerColorChanged FINAL)
    Q_PROPERTY(QColor contentColor READ contentColor WRITE setContentColor NOTIFY contentColorChanged FINAL)
    Q_PROPERTY(QColor selectedContentColor READ selectedContentColor WRITE setSelectedContentColor NOTIFY selectedContentColorChanged FINAL)
    Q_PROPERTY(QColor disabledContainerColor READ disabledContainerColor WRITE setDisabledContainerColor NOTIFY disabledContainerColorChanged FINAL)
    Q_PROPERTY(QColor disabledContentColor READ disabledContentColor WRITE setDisabledContentColor NOTIFY disabledContentColorChanged FINAL)
    Q_PROPERTY(QColor disabledSelectedContentColor READ disabledSelectedContentColor WRITE setDisabledSelectedContentColor NOTIFY disabledSelectedContentColorChanged FINAL)

  public:
    explicit ScrollFieldColors(QObject *parent = nullptr);
    QColor containerColor() const { return m_containerColor.get(); }
    void setContainerColor(QColor value);
    QColor contentColor() const { return m_contentColor.get(); }
    void setContentColor(QColor value);
    QColor selectedContentColor() const { return m_selectedContentColor.get(); }
    void setSelectedContentColor(QColor value);
    QColor disabledContainerColor() const { return m_disabledContainerColor.get(); }
    void setDisabledContainerColor(QColor value);
    QColor disabledContentColor() const { return m_disabledContentColor.get(); }
    void setDisabledContentColor(QColor value);
    QColor disabledSelectedContentColor() const { return m_disabledSelectedContentColor.get(); }
    void setDisabledSelectedContentColor(QColor value);
    Q_INVOKABLE ScrollFieldColors *copy(const QVariantMap &overrides = {}) const;

  signals:
    void containerColorChanged();
    void contentColorChanged();
    void selectedContentColorChanged();
    void disabledContainerColorChanged();
    void disabledContentColorChanged();
    void disabledSelectedContentColorChanged();

  private:
    void refresh();
    style::Value<QColor> m_containerColor;
    style::Value<QColor> m_contentColor;
    style::Value<QColor> m_selectedContentColor;
    style::Value<QColor> m_disabledContainerColor;
    style::Value<QColor> m_disabledContentColor;
    style::Value<QColor> m_disabledSelectedContentColor;
};

} // namespace md3e
