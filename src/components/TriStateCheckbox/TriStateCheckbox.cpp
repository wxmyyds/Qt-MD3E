#include "TriStateCheckbox.h"

namespace md3e {

TriStateCheckbox::TriStateCheckbox(QQuickItem *parent) : CheckboxBase(parent) {}

void TriStateCheckbox::setState(int value)
{
    if (value == toggleState())
        return;
    setToggleState(value);
    emit stateChanged();
}

void TriStateCheckbox::setOnClick(const QJSValue &value)
{
    if (m_callback.strictlyEquals(value))
        return;
    m_callback = value;
    setInteractive(value.isCallable());
    emit onClickChanged();
}

void TriStateCheckbox::activate() { invoke(m_callback); }

} // namespace md3e
