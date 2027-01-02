#pragma once

#include "../Style/StyleValues.h"

namespace md3e {

class TimePickerColors : public QObject {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(QColor clockDialColor READ clockDialColor WRITE setClockDialColor NOTIFY clockDialColorChanged FINAL)
    Q_PROPERTY(QColor selectorColor READ selectorColor WRITE setSelectorColor NOTIFY selectorColorChanged FINAL)
    Q_PROPERTY(QColor containerColor READ containerColor WRITE setContainerColor NOTIFY containerColorChanged FINAL)
    Q_PROPERTY(QColor periodSelectorBorderColor READ periodSelectorBorderColor WRITE setPeriodSelectorBorderColor NOTIFY periodSelectorBorderColorChanged FINAL)
    Q_PROPERTY(QColor clockDialSelectedContentColor READ clockDialSelectedContentColor WRITE setClockDialSelectedContentColor NOTIFY clockDialSelectedContentColorChanged FINAL)
    Q_PROPERTY(QColor clockDialUnselectedContentColor READ clockDialUnselectedContentColor WRITE setClockDialUnselectedContentColor NOTIFY clockDialUnselectedContentColorChanged FINAL)
    Q_PROPERTY(QColor periodSelectorSelectedContainerColor READ periodSelectorSelectedContainerColor WRITE setPeriodSelectorSelectedContainerColor NOTIFY periodSelectorSelectedContainerColorChanged FINAL)
    Q_PROPERTY(QColor periodSelectorUnselectedContainerColor READ periodSelectorUnselectedContainerColor WRITE setPeriodSelectorUnselectedContainerColor NOTIFY periodSelectorUnselectedContainerColorChanged FINAL)
    Q_PROPERTY(QColor periodSelectorSelectedContentColor READ periodSelectorSelectedContentColor WRITE setPeriodSelectorSelectedContentColor NOTIFY periodSelectorSelectedContentColorChanged FINAL)
    Q_PROPERTY(QColor periodSelectorUnselectedContentColor READ periodSelectorUnselectedContentColor WRITE setPeriodSelectorUnselectedContentColor NOTIFY periodSelectorUnselectedContentColorChanged FINAL)
    Q_PROPERTY(QColor timeSelectorSelectedContainerColor READ timeSelectorSelectedContainerColor WRITE setTimeSelectorSelectedContainerColor NOTIFY timeSelectorSelectedContainerColorChanged FINAL)
    Q_PROPERTY(QColor timeSelectorUnselectedContainerColor READ timeSelectorUnselectedContainerColor WRITE setTimeSelectorUnselectedContainerColor NOTIFY timeSelectorUnselectedContainerColorChanged FINAL)
    Q_PROPERTY(QColor timeSelectorSelectedContentColor READ timeSelectorSelectedContentColor WRITE setTimeSelectorSelectedContentColor NOTIFY timeSelectorSelectedContentColorChanged FINAL)
    Q_PROPERTY(QColor timeSelectorUnselectedContentColor READ timeSelectorUnselectedContentColor WRITE setTimeSelectorUnselectedContentColor NOTIFY timeSelectorUnselectedContentColorChanged FINAL)

  public:
    explicit TimePickerColors(QObject *parent = nullptr);
    QColor clockDialColor() const { return m_clockDialColor.get(); }
    void setClockDialColor(QColor value);
    QColor selectorColor() const { return m_selectorColor.get(); }
    void setSelectorColor(QColor value);
    QColor containerColor() const { return m_containerColor.get(); }
    void setContainerColor(QColor value);
    QColor periodSelectorBorderColor() const { return m_periodSelectorBorderColor.get(); }
    void setPeriodSelectorBorderColor(QColor value);
    QColor clockDialSelectedContentColor() const { return m_clockDialSelectedContentColor.get(); }
    void setClockDialSelectedContentColor(QColor value);
    QColor clockDialUnselectedContentColor() const { return m_clockDialUnselectedContentColor.get(); }
    void setClockDialUnselectedContentColor(QColor value);
    QColor periodSelectorSelectedContainerColor() const { return m_periodSelectorSelectedContainerColor.get(); }
    void setPeriodSelectorSelectedContainerColor(QColor value);
    QColor periodSelectorUnselectedContainerColor() const { return m_periodSelectorUnselectedContainerColor.get(); }
    void setPeriodSelectorUnselectedContainerColor(QColor value);
    QColor periodSelectorSelectedContentColor() const { return m_periodSelectorSelectedContentColor.get(); }
    void setPeriodSelectorSelectedContentColor(QColor value);
    QColor periodSelectorUnselectedContentColor() const { return m_periodSelectorUnselectedContentColor.get(); }
    void setPeriodSelectorUnselectedContentColor(QColor value);
    QColor timeSelectorSelectedContainerColor() const { return m_timeSelectorSelectedContainerColor.get(); }
    void setTimeSelectorSelectedContainerColor(QColor value);
    QColor timeSelectorUnselectedContainerColor() const { return m_timeSelectorUnselectedContainerColor.get(); }
    void setTimeSelectorUnselectedContainerColor(QColor value);
    QColor timeSelectorSelectedContentColor() const { return m_timeSelectorSelectedContentColor.get(); }
    void setTimeSelectorSelectedContentColor(QColor value);
    QColor timeSelectorUnselectedContentColor() const { return m_timeSelectorUnselectedContentColor.get(); }
    void setTimeSelectorUnselectedContentColor(QColor value);
    Q_INVOKABLE TimePickerColors *copy(const QVariantMap &overrides = {}) const;

  signals:
    void clockDialColorChanged();
    void selectorColorChanged();
    void containerColorChanged();
    void periodSelectorBorderColorChanged();
    void clockDialSelectedContentColorChanged();
    void clockDialUnselectedContentColorChanged();
    void periodSelectorSelectedContainerColorChanged();
    void periodSelectorUnselectedContainerColorChanged();
    void periodSelectorSelectedContentColorChanged();
    void periodSelectorUnselectedContentColorChanged();
    void timeSelectorSelectedContainerColorChanged();
    void timeSelectorUnselectedContainerColorChanged();
    void timeSelectorSelectedContentColorChanged();
    void timeSelectorUnselectedContentColorChanged();

  private:
    friend class TimePickerDefaults;
    enum class Variant { Standard, Vibrant };
    explicit TimePickerColors(Variant variant, QObject *parent = nullptr);
    void refresh();
    const Variant m_variant;
    style::Value<QColor> m_clockDialColor;
    style::Value<QColor> m_selectorColor;
    style::Value<QColor> m_containerColor;
    style::Value<QColor> m_periodSelectorBorderColor;
    style::Value<QColor> m_clockDialSelectedContentColor;
    style::Value<QColor> m_clockDialUnselectedContentColor;
    style::Value<QColor> m_periodSelectorSelectedContainerColor;
    style::Value<QColor> m_periodSelectorUnselectedContainerColor;
    style::Value<QColor> m_periodSelectorSelectedContentColor;
    style::Value<QColor> m_periodSelectorUnselectedContentColor;
    style::Value<QColor> m_timeSelectorSelectedContainerColor;
    style::Value<QColor> m_timeSelectorUnselectedContainerColor;
    style::Value<QColor> m_timeSelectorSelectedContentColor;
    style::Value<QColor> m_timeSelectorUnselectedContentColor;
};

} // namespace md3e
