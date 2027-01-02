#pragma once

#include "../Style/StyleValues.h"

namespace md3e {

class SliderColors : public QObject {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(QColor thumbColor READ thumbColor WRITE setThumbColor NOTIFY thumbColorChanged FINAL)
    Q_PROPERTY(QColor activeTrackColor READ activeTrackColor WRITE setActiveTrackColor NOTIFY activeTrackColorChanged FINAL)
    Q_PROPERTY(QColor activeTickColor READ activeTickColor WRITE setActiveTickColor NOTIFY activeTickColorChanged FINAL)
    Q_PROPERTY(QColor inactiveTrackColor READ inactiveTrackColor WRITE setInactiveTrackColor NOTIFY inactiveTrackColorChanged FINAL)
    Q_PROPERTY(QColor inactiveTickColor READ inactiveTickColor WRITE setInactiveTickColor NOTIFY inactiveTickColorChanged FINAL)
    Q_PROPERTY(QColor _disabledThumbRaw READ _disabledThumbRaw NOTIFY _disabledThumbRawChanged FINAL)
    Q_PROPERTY(QColor disabledThumbColor READ disabledThumbColor WRITE setDisabledThumbColor NOTIFY disabledThumbColorChanged FINAL)
    Q_PROPERTY(QColor disabledActiveTrackColor READ disabledActiveTrackColor WRITE setDisabledActiveTrackColor NOTIFY disabledActiveTrackColorChanged FINAL)
    Q_PROPERTY(QColor disabledActiveTickColor READ disabledActiveTickColor WRITE setDisabledActiveTickColor NOTIFY disabledActiveTickColorChanged FINAL)
    Q_PROPERTY(QColor disabledInactiveTrackColor READ disabledInactiveTrackColor WRITE setDisabledInactiveTrackColor NOTIFY disabledInactiveTrackColorChanged FINAL)
    Q_PROPERTY(QColor disabledInactiveTickColor READ disabledInactiveTickColor WRITE setDisabledInactiveTickColor NOTIFY disabledInactiveTickColorChanged FINAL)

  public:
    explicit SliderColors(QObject *parent = nullptr);
    QColor thumbColor() const { return m_thumbColor.get(); }
    void setThumbColor(QColor value);
    QColor activeTrackColor() const { return m_activeTrackColor.get(); }
    void setActiveTrackColor(QColor value);
    QColor activeTickColor() const { return m_activeTickColor.get(); }
    void setActiveTickColor(QColor value);
    QColor inactiveTrackColor() const { return m_inactiveTrackColor.get(); }
    void setInactiveTrackColor(QColor value);
    QColor inactiveTickColor() const { return m_inactiveTickColor.get(); }
    void setInactiveTickColor(QColor value);
    QColor _disabledThumbRaw() const { return m__disabledThumbRaw.get(); }
    QColor disabledThumbColor() const { return m_disabledThumbColor.get(); }
    void setDisabledThumbColor(QColor value);
    QColor disabledActiveTrackColor() const { return m_disabledActiveTrackColor.get(); }
    void setDisabledActiveTrackColor(QColor value);
    QColor disabledActiveTickColor() const { return m_disabledActiveTickColor.get(); }
    void setDisabledActiveTickColor(QColor value);
    QColor disabledInactiveTrackColor() const { return m_disabledInactiveTrackColor.get(); }
    void setDisabledInactiveTrackColor(QColor value);
    QColor disabledInactiveTickColor() const { return m_disabledInactiveTickColor.get(); }
    void setDisabledInactiveTickColor(QColor value);
    Q_INVOKABLE QColor resolvedThumbColor(bool enabled) const;
    Q_INVOKABLE QColor resolvedTrackColor(bool enabled, bool active) const;
    Q_INVOKABLE QColor resolvedTickColor(bool enabled, bool active) const;
    Q_INVOKABLE SliderColors *copy(const QVariantMap &overrides = {}) const;

  signals:
    void thumbColorChanged();
    void activeTrackColorChanged();
    void activeTickColorChanged();
    void inactiveTrackColorChanged();
    void inactiveTickColorChanged();
    void _disabledThumbRawChanged();
    void disabledThumbColorChanged();
    void disabledActiveTrackColorChanged();
    void disabledActiveTickColorChanged();
    void disabledInactiveTrackColorChanged();
    void disabledInactiveTickColorChanged();

  private:
    void refresh();
    style::Value<QColor> m_thumbColor;
    style::Value<QColor> m_activeTrackColor;
    style::Value<QColor> m_activeTickColor;
    style::Value<QColor> m_inactiveTrackColor;
    style::Value<QColor> m_inactiveTickColor;
    style::Value<QColor> m__disabledThumbRaw;
    style::Value<QColor> m_disabledThumbColor;
    style::Value<QColor> m_disabledActiveTrackColor;
    style::Value<QColor> m_disabledActiveTickColor;
    style::Value<QColor> m_disabledInactiveTrackColor;
    style::Value<QColor> m_disabledInactiveTickColor;
};

} // namespace md3e
