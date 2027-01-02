#include "ButtonToggle.h"

#include "ButtonSurface.h"
#include "ButtonStyle.h"

#include <QQmlContext>
#include <QQmlEngine>
#include <QQmlProperty>

namespace md3e {

ButtonToggle::ButtonToggle(const QString &inputName, QQuickItem *parent) : QQuickItem(parent)
{
    setFlag(ItemIsFocusScope);
    m_input = new ButtonInput(this);
    m_input->setObjectName(inputName);
    m_input->setFocus(true);
    m_input->setAccessibleRole(QAccessible::CheckBox);
    connect(m_input, &ButtonInput::interactionSourceChanged, this, &ButtonToggle::interactionSourceChanged);
    connect(m_input, &ButtonInput::hoveredChanged, this, &ButtonToggle::hoveredChanged);
    connect(m_input, &ButtonInput::downChanged, this, &ButtonToggle::downChanged);
    connect(m_input, &ButtonInput::visualFocusChanged, this, &ButtonToggle::visualFocusChanged);
    connect(m_input, &ButtonInput::mirroredChanged, this, &ButtonToggle::mirroredChanged);
    connect(m_input, &ButtonInput::clicked, this, [this] {
        button::invoke(this, m_callback, {QJSValue(!m_checked)});
    });
    connect(this, &QQuickItem::visibleChanged, this, [this] { m_input->setEnabled(isVisible()); });
    m_input->setEnabled(isVisible());
}

ButtonToggle::~ButtonToggle()
{
    // Detaching the focus scope sends focusOut to the still-live input.
    // Do not forward that event into an already destructed toggle variant.
    disconnect(m_input, nullptr, this, nullptr);
    disconnect(this, nullptr, this, nullptr);
}

void ButtonToggle::classBegin()
{
    QQuickItem::classBegin();
    background()->setReady(false);
}

void ButtonToggle::componentComplete()
{
    QQuickItem::componentComplete();
    if (auto *context = qmlContext(this)) {
        QQmlEngine::setContextForObject(m_input, context);
        QQmlProperty::write(this, QStringLiteral("Accessible.ignored"), true, context);
        QQmlProperty::write(this, QStringLiteral("LayoutMirroring.childrenInherit"), true, context);
        QQmlProperty(this, QStringLiteral("Accessible.name"), context)
            .connectNotifySignal(this, SLOT(updateAccessibleName()));
        QQmlProperty::write(m_input, QStringLiteral("Accessible.checkable"), true, context);
        QQmlProperty::write(m_input, QStringLiteral("Accessible.checked"), m_checked, context);
        updateAccessibleName();
        updateMinimum();
    }
    m_input->initializeAttached();
}

void ButtonToggle::setChecked(bool value)
{
    if (m_checked == value)
        return;
    m_checked = value;
    if (auto *context = qmlContext(m_input))
        QQmlProperty::write(m_input, QStringLiteral("Accessible.checked"), value, context);
    emit checkedChanged();
}

void ButtonToggle::setOnCheckedChange(const QJSValue &value)
{
    if (m_callback.strictlyEquals(value))
        return;
    m_callback = value;
    emit onCheckedChangeChanged();
}

void ButtonToggle::setInferredName(const QString &name)
{
    if (m_name == name)
        return;
    m_name = name;
    updateAccessibleName();
}

void ButtonToggle::updateAccessibleName()
{
    auto *context = qmlContext(this);
    const auto name = context && context->isValid() ? QQmlProperty::read(this, QStringLiteral("Accessible.name"), context).toString()
                              : QString();
    m_input->setAccessibleName(name.isEmpty() ? m_name : name);
}

void ButtonToggle::updateMinimum()
{
    if (isComponentComplete()) {
        if (auto *context = qmlContext(this); context && context->isValid()) {
            QQmlProperty::write(this, QStringLiteral("Layout.minimumWidth"), implicitWidth(), context);
            QQmlProperty::write(this, QStringLiteral("Layout.minimumHeight"), implicitHeight(), context);
        }
    }
}

void ButtonToggle::geometryChange(const QRectF &geometry, const QRectF &oldGeometry)
{
    QQuickItem::geometryChange(geometry, oldGeometry);
    if (geometry.size() != oldGeometry.size())
        m_input->setSize(size());
}

} // namespace md3e
