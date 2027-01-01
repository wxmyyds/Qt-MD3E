#pragma once

#include "../Style/StyleValues.h"

namespace md3e {

class RadioButtonColors : public QObject {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(QColor _disabled READ _disabled NOTIFY _disabledChanged FINAL)
    Q_PROPERTY(QColor selectedColor READ selectedColor WRITE setSelectedColor NOTIFY selectedColorChanged FINAL)
    Q_PROPERTY(QColor unselectedColor READ unselectedColor WRITE setUnselectedColor NOTIFY unselectedColorChanged FINAL)
    Q_PROPERTY(QColor disabledSelectedColor READ disabledSelectedColor WRITE setDisabledSelectedColor NOTIFY disabledSelectedColorChanged FINAL)
    Q_PROPERTY(QColor disabledUnselectedColor READ disabledUnselectedColor WRITE setDisabledUnselectedColor NOTIFY disabledUnselectedColorChanged FINAL)

  public:
    explicit RadioButtonColors(QObject *parent = nullptr);
    QColor _disabled() const { return m__disabled.get(); }
    QColor selectedColor() const { return m_selectedColor.get(); }
    void setSelectedColor(QColor value);
    QColor unselectedColor() const { return m_unselectedColor.get(); }
    void setUnselectedColor(QColor value);
    QColor disabledSelectedColor() const { return m_disabledSelectedColor.get(); }
    void setDisabledSelectedColor(QColor value);
    QColor disabledUnselectedColor() const { return m_disabledUnselectedColor.get(); }
    void setDisabledUnselectedColor(QColor value);
    Q_INVOKABLE RadioButtonColors *copy(const QVariantMap &overrides = {}) const;

  signals:
    void _disabledChanged();
    void selectedColorChanged();
    void unselectedColorChanged();
    void disabledSelectedColorChanged();
    void disabledUnselectedColorChanged();

  private:
    void refresh();
    style::Value<QColor> m__disabled;
    style::Value<QColor> m_selectedColor;
    style::Value<QColor> m_unselectedColor;
    style::Value<QColor> m_disabledSelectedColor;
    style::Value<QColor> m_disabledUnselectedColor;
};

} // namespace md3e
