#pragma once

#include "../Style/StyleValues.h"

namespace md3e {

class WideNavigationRailColors : public QObject {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(QColor containerColor READ containerColor WRITE setContainerColor NOTIFY containerColorChanged FINAL)
    Q_PROPERTY(QColor contentColor READ contentColor WRITE setContentColor NOTIFY contentColorChanged FINAL)
    Q_PROPERTY(QColor modalContainerColor READ modalContainerColor WRITE setModalContainerColor NOTIFY modalContainerColorChanged FINAL)
    Q_PROPERTY(QColor modalScrimColor READ modalScrimColor WRITE setModalScrimColor NOTIFY modalScrimColorChanged FINAL)
    Q_PROPERTY(QColor modalContentColor READ modalContentColor WRITE setModalContentColor NOTIFY modalContentColorChanged FINAL)

  public:
    explicit WideNavigationRailColors(QObject *parent = nullptr);
    QColor containerColor() const { return m_containerColor.get(); }
    void setContainerColor(QColor value);
    QColor contentColor() const { return m_contentColor.get(); }
    void setContentColor(QColor value);
    QColor modalContainerColor() const { return m_modalContainerColor.get(); }
    void setModalContainerColor(QColor value);
    QColor modalScrimColor() const { return m_modalScrimColor.get(); }
    void setModalScrimColor(QColor value);
    QColor modalContentColor() const { return m_modalContentColor.get(); }
    void setModalContentColor(QColor value);
    Q_INVOKABLE WideNavigationRailColors *copy(const QVariantMap &overrides = {}) const;

  signals:
    void containerColorChanged();
    void contentColorChanged();
    void modalContainerColorChanged();
    void modalScrimColorChanged();
    void modalContentColorChanged();

  private:
    void refresh();
    style::Value<QColor> m_containerColor;
    style::Value<QColor> m_contentColor;
    style::Value<QColor> m_modalContainerColor;
    style::Value<QColor> m_modalScrimColor;
    style::Value<QColor> m_modalContentColor;
};

} // namespace md3e
