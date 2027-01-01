#include "Snackbar.h"
#include "SnackbarText.h"
#include "../IconButton/IconButton.h"
#include "../TextButton/TextButton.h"
#include "../PlainTooltip/PlainTooltip.h"
#include "../TooltipBox/TooltipBox.h"
#include "MaterialSymbol.h"

#include <QQmlContext>
#include <QQmlEngine>

namespace md3e {

QQuickItem *Snackbar::createAction(QQuickItem *parent)
{
    auto *button = new TextButton(parent);
    if (auto *context = qmlContext(this))
        QQmlEngine::setContextForObject(button, context);
    button->setObjectName(QStringLiteral("snackbarAction"));
    m_actionText = new SnackbarText(false);
    m_actionText->setParent(button);
    auto children = button->content();
    children.append(&children, m_actionText);
    connect(button, &TextButton::clicked, this, [this] {
        if (m_data)
            m_data->performAction();
    });
    connect(button, &TextButton::resolvedContentColorChanged, m_actionText, [button, label = m_actionText] {
        label->setColor(button->resolvedContentColor());
    });
    return button;
}

QQuickItem *Snackbar::createDismiss(QQuickItem *parent)
{
    const QString label = tr("Dismiss");
    auto *box = new TooltipBox(parent);
    auto *button = new IconButton(box->anchorHost());
    auto *tooltip = new PlainTooltip;
    if (auto *context = qmlContext(this)) {
        QQmlEngine::setContextForObject(box, context);
        QQmlEngine::setContextForObject(button, context);
        QQmlEngine::setContextForObject(tooltip, context);
    }
    button->setObjectName(QStringLiteral("snackbarDismiss"));
    m_dismissButton = button;
    setAccessible(button, QAccessible::Button, label);
    connect(button, &IconButton::clicked, this, [this] {
        if (m_data)
            m_data->dismiss();
    });
    auto *symbol = new MaterialSymbol;
    m_dismissIcon = symbol;
    symbol->setParent(button);
    symbol->setProperty("text", QStringLiteral("close"));
    symbol->setProperty("iconSize", Appearance::token("snackbar.iconSize"));
    auto children = button->content();
    children.append(&children, symbol);
    m_tooltipText = new SnackbarText(false, tooltip->contentHost());
    m_tooltipText->setText(label);
    m_tooltipText->setColor(tooltip->contentColor());
    connect(tooltip, &PlainTooltip::contentColorChanged, m_tooltipText, [tooltip, text = m_tooltipText] {
        text->setColor(tooltip->contentColor());
    });
    box->installTooltip(tooltip);
    setAccessible(tooltip, QAccessible::ToolTip, label);
    return box;
}

void Snackbar::applyButtonColor(QQuickItem *item, Slot slot, const QColor &color)
{
    if ((slot == Action && qobject_cast<TextButton *>(item)) || (slot == Dismiss && qobject_cast<IconButton *>(item))) {
        if (auto *colors = item->property("colors").value<QObject *>()) {
            if (colors->property("_followHostContentColor").isValid())
                colors->setProperty("_followHostContentColor", false);
            colors->setProperty("contentColor", color);
        }
    }
}

} // namespace md3e
