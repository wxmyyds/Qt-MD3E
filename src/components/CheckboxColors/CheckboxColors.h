#pragma once

#include "../Style/StyleValues.h"

namespace md3e {

class CheckboxColors : public QObject {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(QColor _disabledInk READ _disabledInk NOTIFY _disabledInkChanged FINAL)
    Q_PROPERTY(QColor checkedCheckmarkColor READ checkedCheckmarkColor WRITE setCheckedCheckmarkColor NOTIFY checkedCheckmarkColorChanged FINAL)
    Q_PROPERTY(QColor uncheckedCheckmarkColor READ uncheckedCheckmarkColor WRITE setUncheckedCheckmarkColor NOTIFY uncheckedCheckmarkColorChanged FINAL)
    Q_PROPERTY(QColor checkedBoxColor READ checkedBoxColor WRITE setCheckedBoxColor NOTIFY checkedBoxColorChanged FINAL)
    Q_PROPERTY(QColor uncheckedBoxColor READ uncheckedBoxColor WRITE setUncheckedBoxColor NOTIFY uncheckedBoxColorChanged FINAL)
    Q_PROPERTY(QColor disabledCheckedBoxColor READ disabledCheckedBoxColor WRITE setDisabledCheckedBoxColor NOTIFY disabledCheckedBoxColorChanged FINAL)
    Q_PROPERTY(QColor disabledUncheckedBoxColor READ disabledUncheckedBoxColor WRITE setDisabledUncheckedBoxColor NOTIFY disabledUncheckedBoxColorChanged FINAL)
    Q_PROPERTY(QColor disabledIndeterminateBoxColor READ disabledIndeterminateBoxColor WRITE setDisabledIndeterminateBoxColor NOTIFY disabledIndeterminateBoxColorChanged FINAL)
    Q_PROPERTY(QColor checkedBorderColor READ checkedBorderColor WRITE setCheckedBorderColor NOTIFY checkedBorderColorChanged FINAL)
    Q_PROPERTY(QColor uncheckedBorderColor READ uncheckedBorderColor WRITE setUncheckedBorderColor NOTIFY uncheckedBorderColorChanged FINAL)
    Q_PROPERTY(QColor disabledBorderColor READ disabledBorderColor WRITE setDisabledBorderColor NOTIFY disabledBorderColorChanged FINAL)
    Q_PROPERTY(QColor disabledUncheckedBorderColor READ disabledUncheckedBorderColor WRITE setDisabledUncheckedBorderColor NOTIFY disabledUncheckedBorderColorChanged FINAL)
    Q_PROPERTY(QColor disabledIndeterminateBorderColor READ disabledIndeterminateBorderColor WRITE setDisabledIndeterminateBorderColor NOTIFY disabledIndeterminateBorderColorChanged FINAL)

  public:
    explicit CheckboxColors(QObject *parent = nullptr);
    QColor _disabledInk() const { return m__disabledInk.get(); }
    QColor checkedCheckmarkColor() const { return m_checkedCheckmarkColor.get(); }
    void setCheckedCheckmarkColor(QColor value);
    QColor uncheckedCheckmarkColor() const { return m_uncheckedCheckmarkColor.get(); }
    void setUncheckedCheckmarkColor(QColor value);
    QColor checkedBoxColor() const { return m_checkedBoxColor.get(); }
    void setCheckedBoxColor(QColor value);
    QColor uncheckedBoxColor() const { return m_uncheckedBoxColor.get(); }
    void setUncheckedBoxColor(QColor value);
    QColor disabledCheckedBoxColor() const { return m_disabledCheckedBoxColor.get(); }
    void setDisabledCheckedBoxColor(QColor value);
    QColor disabledUncheckedBoxColor() const { return m_disabledUncheckedBoxColor.get(); }
    void setDisabledUncheckedBoxColor(QColor value);
    QColor disabledIndeterminateBoxColor() const { return m_disabledIndeterminateBoxColor.get(); }
    void setDisabledIndeterminateBoxColor(QColor value);
    QColor checkedBorderColor() const { return m_checkedBorderColor.get(); }
    void setCheckedBorderColor(QColor value);
    QColor uncheckedBorderColor() const { return m_uncheckedBorderColor.get(); }
    void setUncheckedBorderColor(QColor value);
    QColor disabledBorderColor() const { return m_disabledBorderColor.get(); }
    void setDisabledBorderColor(QColor value);
    QColor disabledUncheckedBorderColor() const { return m_disabledUncheckedBorderColor.get(); }
    void setDisabledUncheckedBorderColor(QColor value);
    QColor disabledIndeterminateBorderColor() const { return m_disabledIndeterminateBorderColor.get(); }
    void setDisabledIndeterminateBorderColor(QColor value);
    Q_INVOKABLE CheckboxColors *copy(const QVariantMap &overrides = {}) const;

  signals:
    void _disabledInkChanged();
    void checkedCheckmarkColorChanged();
    void uncheckedCheckmarkColorChanged();
    void checkedBoxColorChanged();
    void uncheckedBoxColorChanged();
    void disabledCheckedBoxColorChanged();
    void disabledUncheckedBoxColorChanged();
    void disabledIndeterminateBoxColorChanged();
    void checkedBorderColorChanged();
    void uncheckedBorderColorChanged();
    void disabledBorderColorChanged();
    void disabledUncheckedBorderColorChanged();
    void disabledIndeterminateBorderColorChanged();

  private:
    void refresh();
    style::Value<QColor> m__disabledInk;
    style::Value<QColor> m_checkedCheckmarkColor;
    style::Value<QColor> m_uncheckedCheckmarkColor;
    style::Value<QColor> m_checkedBoxColor;
    style::Value<QColor> m_uncheckedBoxColor;
    style::Value<QColor> m_disabledCheckedBoxColor;
    style::Value<QColor> m_disabledUncheckedBoxColor;
    style::Value<QColor> m_disabledIndeterminateBoxColor;
    style::Value<QColor> m_checkedBorderColor;
    style::Value<QColor> m_uncheckedBorderColor;
    style::Value<QColor> m_disabledBorderColor;
    style::Value<QColor> m_disabledUncheckedBorderColor;
    style::Value<QColor> m_disabledIndeterminateBorderColor;
};

} // namespace md3e
