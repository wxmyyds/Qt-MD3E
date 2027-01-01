#pragma once

#include "../Style/StyleValues.h"

namespace md3e {

class SwitchColors : public QObject {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(QColor checkedThumbColor READ checkedThumbColor WRITE setCheckedThumbColor NOTIFY checkedThumbColorChanged FINAL)
    Q_PROPERTY(QColor checkedTrackColor READ checkedTrackColor WRITE setCheckedTrackColor NOTIFY checkedTrackColorChanged FINAL)
    Q_PROPERTY(QColor checkedBorderColor READ checkedBorderColor WRITE setCheckedBorderColor NOTIFY checkedBorderColorChanged FINAL)
    Q_PROPERTY(QColor checkedIconColor READ checkedIconColor WRITE setCheckedIconColor NOTIFY checkedIconColorChanged FINAL)
    Q_PROPERTY(QColor uncheckedThumbColor READ uncheckedThumbColor WRITE setUncheckedThumbColor NOTIFY uncheckedThumbColorChanged FINAL)
    Q_PROPERTY(QColor uncheckedTrackColor READ uncheckedTrackColor WRITE setUncheckedTrackColor NOTIFY uncheckedTrackColorChanged FINAL)
    Q_PROPERTY(QColor uncheckedBorderColor READ uncheckedBorderColor WRITE setUncheckedBorderColor NOTIFY uncheckedBorderColorChanged FINAL)
    Q_PROPERTY(QColor uncheckedIconColor READ uncheckedIconColor WRITE setUncheckedIconColor NOTIFY uncheckedIconColorChanged FINAL)
    Q_PROPERTY(QColor disabledCheckedThumbColor READ disabledCheckedThumbColor WRITE setDisabledCheckedThumbColor NOTIFY disabledCheckedThumbColorChanged FINAL)
    Q_PROPERTY(QColor disabledCheckedTrackColor READ disabledCheckedTrackColor WRITE setDisabledCheckedTrackColor NOTIFY disabledCheckedTrackColorChanged FINAL)
    Q_PROPERTY(QColor disabledCheckedBorderColor READ disabledCheckedBorderColor WRITE setDisabledCheckedBorderColor NOTIFY disabledCheckedBorderColorChanged FINAL)
    Q_PROPERTY(QColor disabledCheckedIconColor READ disabledCheckedIconColor WRITE setDisabledCheckedIconColor NOTIFY disabledCheckedIconColorChanged FINAL)
    Q_PROPERTY(QColor disabledUncheckedThumbColor READ disabledUncheckedThumbColor WRITE setDisabledUncheckedThumbColor NOTIFY disabledUncheckedThumbColorChanged FINAL)
    Q_PROPERTY(QColor disabledUncheckedTrackColor READ disabledUncheckedTrackColor WRITE setDisabledUncheckedTrackColor NOTIFY disabledUncheckedTrackColorChanged FINAL)
    Q_PROPERTY(QColor disabledUncheckedBorderColor READ disabledUncheckedBorderColor WRITE setDisabledUncheckedBorderColor NOTIFY disabledUncheckedBorderColorChanged FINAL)
    Q_PROPERTY(QColor disabledUncheckedIconColor READ disabledUncheckedIconColor WRITE setDisabledUncheckedIconColor NOTIFY disabledUncheckedIconColorChanged FINAL)

  public:
    explicit SwitchColors(QObject *parent = nullptr);
    QColor checkedThumbColor() const { return m_checkedThumbColor.get(); }
    void setCheckedThumbColor(QColor value);
    QColor checkedTrackColor() const { return m_checkedTrackColor.get(); }
    void setCheckedTrackColor(QColor value);
    QColor checkedBorderColor() const { return m_checkedBorderColor.get(); }
    void setCheckedBorderColor(QColor value);
    QColor checkedIconColor() const { return m_checkedIconColor.get(); }
    void setCheckedIconColor(QColor value);
    QColor uncheckedThumbColor() const { return m_uncheckedThumbColor.get(); }
    void setUncheckedThumbColor(QColor value);
    QColor uncheckedTrackColor() const { return m_uncheckedTrackColor.get(); }
    void setUncheckedTrackColor(QColor value);
    QColor uncheckedBorderColor() const { return m_uncheckedBorderColor.get(); }
    void setUncheckedBorderColor(QColor value);
    QColor uncheckedIconColor() const { return m_uncheckedIconColor.get(); }
    void setUncheckedIconColor(QColor value);
    QColor disabledCheckedThumbColor() const { return m_disabledCheckedThumbColor.get(); }
    void setDisabledCheckedThumbColor(QColor value);
    QColor disabledCheckedTrackColor() const { return m_disabledCheckedTrackColor.get(); }
    void setDisabledCheckedTrackColor(QColor value);
    QColor disabledCheckedBorderColor() const { return m_disabledCheckedBorderColor.get(); }
    void setDisabledCheckedBorderColor(QColor value);
    QColor disabledCheckedIconColor() const { return m_disabledCheckedIconColor.get(); }
    void setDisabledCheckedIconColor(QColor value);
    QColor disabledUncheckedThumbColor() const { return m_disabledUncheckedThumbColor.get(); }
    void setDisabledUncheckedThumbColor(QColor value);
    QColor disabledUncheckedTrackColor() const { return m_disabledUncheckedTrackColor.get(); }
    void setDisabledUncheckedTrackColor(QColor value);
    QColor disabledUncheckedBorderColor() const { return m_disabledUncheckedBorderColor.get(); }
    void setDisabledUncheckedBorderColor(QColor value);
    QColor disabledUncheckedIconColor() const { return m_disabledUncheckedIconColor.get(); }
    void setDisabledUncheckedIconColor(QColor value);
    Q_INVOKABLE QColor _overSurface(const QColor &color, qreal opacity) const;
    Q_INVOKABLE SwitchColors *copy(const QVariantMap &overrides = {}) const;

  signals:
    void checkedThumbColorChanged();
    void checkedTrackColorChanged();
    void checkedBorderColorChanged();
    void checkedIconColorChanged();
    void uncheckedThumbColorChanged();
    void uncheckedTrackColorChanged();
    void uncheckedBorderColorChanged();
    void uncheckedIconColorChanged();
    void disabledCheckedThumbColorChanged();
    void disabledCheckedTrackColorChanged();
    void disabledCheckedBorderColorChanged();
    void disabledCheckedIconColorChanged();
    void disabledUncheckedThumbColorChanged();
    void disabledUncheckedTrackColorChanged();
    void disabledUncheckedBorderColorChanged();
    void disabledUncheckedIconColorChanged();

  private:
    void refresh();
    style::Value<QColor> m_checkedThumbColor;
    style::Value<QColor> m_checkedTrackColor;
    style::Value<QColor> m_checkedBorderColor;
    style::Value<QColor> m_checkedIconColor;
    style::Value<QColor> m_uncheckedThumbColor;
    style::Value<QColor> m_uncheckedTrackColor;
    style::Value<QColor> m_uncheckedBorderColor;
    style::Value<QColor> m_uncheckedIconColor;
    style::Value<QColor> m_disabledCheckedThumbColor;
    style::Value<QColor> m_disabledCheckedTrackColor;
    style::Value<QColor> m_disabledCheckedBorderColor;
    style::Value<QColor> m_disabledCheckedIconColor;
    style::Value<QColor> m_disabledUncheckedThumbColor;
    style::Value<QColor> m_disabledUncheckedTrackColor;
    style::Value<QColor> m_disabledUncheckedBorderColor;
    style::Value<QColor> m_disabledUncheckedIconColor;
};

} // namespace md3e
