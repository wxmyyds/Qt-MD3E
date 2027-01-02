#include "FabMenuButton.h"

#include "../Button/ButtonSurface.h"
#include "../TooltipBox/MessageItems.h"

#include <QQmlContext>

namespace md3e {

FabMenuButton::FabMenuButton(QQuickItem *host, const QString &name) : ButtonInput(host), m_host(host)
{
    setObjectName(name + QStringLiteral("Button"));
    background()->setObjectName(name + QStringLiteral("Surface"));
    background()->setAnimateSurface(false);
}

void FabMenuButton::setSource(QObject *source)
{
    // ButtonInput keeps the JS wrapper of an unparented interaction source.
    if (auto *context = qmlContext(m_host); context && context->isValid() && !qmlContext(this))
        QQmlEngine::setContextForObject(this, context);
    setInteractionSource(source);
}

void FabMenuButton::bind(QAccessible::Role role)
{
    auto *context = qmlContext(m_host);
    if (!context || !context->isValid())
        return;
    message::attached(m_host, "LayoutMirroring.childrenInherit", true);
    message::attached(m_host, "Accessible.ignored", true);
    const QQmlProperty attachedRole(this, QStringLiteral("Accessible.role"), context);
    if (!attachedRole.isValid())
        return;
    attachedRole.write(int(role));
    connect(attachedRole.object(), SIGNAL(pressAction()), this, SLOT(activate()));
    if (role == QAccessible::CheckBox) {
        message::attached(this, "Accessible.checkable", true, m_host);
        connect(attachedRole.object(), SIGNAL(toggleAction()), this, SLOT(activate()));
    }
    for (const auto &key : {QStringLiteral("Accessible.name"), QStringLiteral("Accessible.description")})
        QQmlProperty(m_host, key, context).connectNotifySignal(this, SLOT(updateName()));
    updateName();
}

void FabMenuButton::setChecked(bool checked)
{
    message::attached(this, "Accessible.checked", checked, m_host);
}

void FabMenuButton::setLabel(const QString &label)
{
    if (m_label == label)
        return;
    m_label = label;
    updateName();
}

void FabMenuButton::updateName()
{
    auto *context = qmlContext(m_host);
    if (!context || !context->isValid())
        return;
    const auto name = QQmlProperty::read(m_host, QStringLiteral("Accessible.name"), context).toString();
    message::attached(this, "Accessible.name", name.isEmpty() ? m_label : name, m_host);
    message::attached(this, "Accessible.description",
                      QQmlProperty::read(m_host, QStringLiteral("Accessible.description"), context), m_host);
}

} // namespace md3e
