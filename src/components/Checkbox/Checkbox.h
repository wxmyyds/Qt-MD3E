#pragma once

#include "CheckboxBase.h"

namespace md3e {

class Checkbox : public CheckboxBase {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(bool checked READ checked WRITE setChecked NOTIFY checkedChanged REQUIRED FINAL)
    Q_PROPERTY(QJSValue onCheckedChange READ onCheckedChange WRITE setOnCheckedChange NOTIFY onCheckedChangeChanged REQUIRED FINAL)

  public:
    explicit Checkbox(QQuickItem *parent = nullptr);
    bool checked() const { return toggleState() == ToggleableState::On; }
    void setChecked(bool value);
    QJSValue onCheckedChange() const { return m_callback; }
    void setOnCheckedChange(const QJSValue &value);

  signals:
    void checkedChanged();
    void onCheckedChangeChanged();

  private:
    void activate() override;
    QJSValue m_callback;
};

} // namespace md3e
