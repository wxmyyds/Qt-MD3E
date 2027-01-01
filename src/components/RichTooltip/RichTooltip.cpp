#include "RichTooltip.h"
#include "../TextButton/TextButton.h"

namespace md3e {
using namespace message;
RichTooltip::RichTooltip(QQuickItem *parent) : TooltipBubble(true, parent)
{
    setColors(new RichTooltipColors(this));
}

void RichTooltip::setColors(RichTooltipColors *colors)
{
    if (m_colors == colors)
        return;
    if (m_colors)
        disconnect(m_colors, nullptr, this, nullptr);
    m_colors.set(this, colors);
    observe(colors, this, "refresh()");
    refresh();
    emit colorsChanged();
}

void RichTooltip::sync()
{
    if (!m_colors || !isComponentComplete())
        return;
    m_titleSlot->load(m_title);
    m_titleSlot->setColor(m_colors->titleContentColor());
    m_titleSlot->setStyle(message::style("tooltip.titleTypography"));
    m_actionSlot->load(m_action);
    m_actionSlot->setColor(m_colors->actionContentColor());
    m_actionSlot->setStyle(Typography::instance()->labelLarge());
    if (auto *button = qobject_cast<TextButton *>(m_actionSlot->item())) {
        if (auto *colors = button->property("colors").value<QObject *>())
            colors->setProperty("contentColor", m_colors->actionContentColor());
    }
    layout(m_text, m_colors->containerColor(), m_colors->contentColor());
}
} // namespace md3e
