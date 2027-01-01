#pragma once

#include "../Checkbox/CheckboxBase.h"

namespace md3e {

class TriStateCheckbox : public CheckboxBase {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(int state READ state WRITE setState NOTIFY stateChanged REQUIRED FINAL)
    Q_PROPERTY(QJSValue onClick READ onClick WRITE setOnClick NOTIFY onClickChanged REQUIRED FINAL)

  public:
    explicit TriStateCheckbox(QQuickItem *parent = nullptr);
    int state() const { return toggleState(); }
    void setState(int value);
    QJSValue onClick() const { return m_callback; }
    void setOnClick(const QJSValue &value);

  signals:
    void stateChanged();
    void onClickChanged();

  private:
    void activate() override;
    QJSValue m_callback;
};

} // namespace md3e
