#include "Checkbox.h"

namespace md3e {

Checkbox::Checkbox(QQuickItem *parent) : CheckboxBase(parent) {}

void Checkbox::setChecked(bool value)
{
    if (value == checked())
        return;
    setToggleState(value ? ToggleableState::On : ToggleableState::Off);
    emit checkedChanged();
}

void Checkbox::setOnCheckedChange(const QJSValue &value)
{
    if (m_callback.strictlyEquals(value))
        return;
    m_callback = value;
    setInteractive(value.isCallable());
    emit onCheckedChangeChanged();
}

void Checkbox::activate() { invoke(m_callback, {!checked()}); }

} // namespace md3e
