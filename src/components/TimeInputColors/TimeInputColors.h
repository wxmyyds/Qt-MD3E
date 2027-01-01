#pragma once

#include "../Style/StyleValues.h"

namespace md3e {

class TimeInputColors : public QObject {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(QColor containerColor READ containerColor WRITE setContainerColor NOTIFY containerColorChanged FINAL)
    Q_PROPERTY(QColor contentColor READ contentColor WRITE setContentColor NOTIFY contentColorChanged FINAL)
    Q_PROPERTY(QColor periodSelectorBorderColor READ periodSelectorBorderColor WRITE setPeriodSelectorBorderColor NOTIFY periodSelectorBorderColorChanged FINAL)
    Q_PROPERTY(QColor periodSelectorSelectedContainerColor READ periodSelectorSelectedContainerColor WRITE setPeriodSelectorSelectedContainerColor NOTIFY periodSelectorSelectedContainerColorChanged FINAL)
    Q_PROPERTY(QColor periodSelectorUnselectedContainerColor READ periodSelectorUnselectedContainerColor WRITE setPeriodSelectorUnselectedContainerColor NOTIFY periodSelectorUnselectedContainerColorChanged FINAL)
    Q_PROPERTY(QColor periodSelectorSelectedContentColor READ periodSelectorSelectedContentColor WRITE setPeriodSelectorSelectedContentColor NOTIFY periodSelectorSelectedContentColorChanged FINAL)
    Q_PROPERTY(QColor periodSelectorUnselectedContentColor READ periodSelectorUnselectedContentColor WRITE setPeriodSelectorUnselectedContentColor NOTIFY periodSelectorUnselectedContentColorChanged FINAL)

  public:
    explicit TimeInputColors(QObject *parent = nullptr);
    QColor containerColor() const { return m_containerColor.get(); }
    void setContainerColor(QColor value);
    QColor contentColor() const { return m_contentColor.get(); }
    void setContentColor(QColor value);
    QColor periodSelectorBorderColor() const { return m_periodSelectorBorderColor.get(); }
    void setPeriodSelectorBorderColor(QColor value);
    QColor periodSelectorSelectedContainerColor() const { return m_periodSelectorSelectedContainerColor.get(); }
    void setPeriodSelectorSelectedContainerColor(QColor value);
    QColor periodSelectorUnselectedContainerColor() const { return m_periodSelectorUnselectedContainerColor.get(); }
    void setPeriodSelectorUnselectedContainerColor(QColor value);
    QColor periodSelectorSelectedContentColor() const { return m_periodSelectorSelectedContentColor.get(); }
    void setPeriodSelectorSelectedContentColor(QColor value);
    QColor periodSelectorUnselectedContentColor() const { return m_periodSelectorUnselectedContentColor.get(); }
    void setPeriodSelectorUnselectedContentColor(QColor value);
    Q_INVOKABLE TimeInputColors *copy(const QVariantMap &overrides = {}) const;

  signals:
    void containerColorChanged();
    void contentColorChanged();
    void periodSelectorBorderColorChanged();
    void periodSelectorSelectedContainerColorChanged();
    void periodSelectorUnselectedContainerColorChanged();
    void periodSelectorSelectedContentColorChanged();
    void periodSelectorUnselectedContentColorChanged();

  private:
    friend class TimeInputDefaults;
    enum class Variant { Standard, Vibrant };
    explicit TimeInputColors(Variant variant, QObject *parent = nullptr);
    void refresh();
    const Variant m_variant;
    style::Value<QColor> m_containerColor;
    style::Value<QColor> m_contentColor;
    style::Value<QColor> m_periodSelectorBorderColor;
    style::Value<QColor> m_periodSelectorSelectedContainerColor;
    style::Value<QColor> m_periodSelectorUnselectedContainerColor;
    style::Value<QColor> m_periodSelectorSelectedContentColor;
    style::Value<QColor> m_periodSelectorUnselectedContentColor;
};

} // namespace md3e
