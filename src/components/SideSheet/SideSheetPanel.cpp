#include "SideSheetPanel.h"

#include "../HorizontalDivider/HorizontalDivider.h"
#include "../IconButton/IconButton.h"
#include "../SheetState/SheetScroll.h"
#include "../SheetState/SheetSurface.h"
#include "../TopAppBar/AppBarLabel.h"
#include "../VerticalDivider/VerticalDivider.h"
#include "Appearance.h"
#include "MaterialSymbol.h"

#include <QAccessible>
#include <QQmlContext>
#include <QQmlEngine>
#include <QQmlProperty>
#include <QQuickWindow>

namespace md3e {

SideSheetPanel::SideSheetPanel(bool modal, QQuickItem *parent)
    : SheetHost(true, modal, parent), m_nav(new ComponentSlot(m_panel)),
      m_title(new AppBarLabel(m_panel, true, false)), m_close(new IconButton(m_panel)),
      m_divider(new HorizontalDivider(m_panel)), m_buttons(new ComponentSlot(m_panel)),
      m_edge(new VerticalDivider(m_panel))
{
    m_nav->setObjectName(QStringLiteral("sideSheetNavigation"));
    m_title->setObjectName(QStringLiteral("sideSheetHeadline"));
    m_close->setObjectName(QStringLiteral("sideSheetClose"));
    m_divider->setObjectName(QStringLiteral("sideSheetActionDivider"));
    m_buttons->setObjectName(QStringLiteral("sideSheetActions"));
    m_edge->setObjectName(QStringLiteral("sideSheetEdge"));
    auto *symbol = new MaterialSymbol;
    symbol->setParent(m_close);
    symbol->setText(QStringLiteral("close"));
    auto children = m_close->content();
    children.append(&children, symbol);
    m_close->colors()->set_followHostContentColor(false);
    connect(m_close, &IconButton::clicked, this, [this] {
        if (sheetState()) sheetState()->dismiss();
    });
    connect(m_title, &AppBarLabel::metricsChanged, this, [this] { updateName(); layout(); });
    for (QQuickItem *item : QList<QQuickItem *>{m_nav, m_close, m_buttons}) {
        connect(item, &QQuickItem::widthChanged, this, [this] { layout(); });
        connect(item, &QQuickItem::heightChanged, this, [this] { layout(); });
    }
    auto *scroll = new SheetScroll(m_panel);
    scroll->stackBefore(m_divider);
    initialize(scroll);
}

void SideSheetPanel::completeSlots()
{
    auto *context = qmlContext(this);
    if (!context || !context->isValid()) return;
    QQmlEngine::setContextForObject(m_close, context);
    QQmlProperty::write(m_close, QStringLiteral("Accessible.role"), int(QAccessible::Button), context);
    QQmlProperty::write(m_close, QStringLiteral("Accessible.name"), tr("关闭"), context);
    QQmlProperty::write(m_panel, QStringLiteral("Accessible.role"), int(QAccessible::Dialog), context);
    QQmlProperty(this, QStringLiteral("Accessible.name"), context).connectNotifySignal(this, SLOT(updateName()));
    updateName();
}

void SideSheetPanel::updateName()
{
    auto *context = qmlContext(this);
    if (!context || !context->isValid()) return;
    auto name = QQmlProperty::read(this, QStringLiteral("Accessible.name"), context).toString();
    if (name.isEmpty() && m_title->item()) name = m_title->item()->property("text").toString();
    QQmlProperty::write(m_panel, QStringLiteral("Accessible.name"), name.isEmpty() ? tr("侧边面板") : name, context);
}

void SideSheetPanel::setHeadline(QQmlComponent *value)
{
    if (m_headline == value) return;
    m_headline = value;
    layout();
    emit headlineChanged();
}

void SideSheetPanel::setNavigationIcon(QQmlComponent *value)
{
    if (m_navigationIcon == value) return;
    m_navigationIcon = value;
    layout();
    emit navigationIconChanged();
}


void SideSheetPanel::setActions(QQmlComponent *value)
{
    if (m_actions == value) return;
    m_actions = value;
    layout();
    emit actionsChanged();
}

void SideSheetPanel::setSheetWidth(qreal value)
{
    m_sheetWidthOverride = value;
    refresh();
}

void SideSheetPanel::setDetached(bool value)
{
    if (m_detached == value) return;
    m_detached = value;
    refresh();
    emit detachedChanged();
}

void SideSheetPanel::setShowDivider(bool value)
{
    if (m_showDivider == value) return;
    m_showDivider = value;
    layout();
    emit showDividerChanged();
}

void SideSheetPanel::setHeadlineColor(QColor value)
{
    m_headlineColorOverride = value;
    refresh();
}

void SideSheetPanel::setIconColor(QColor value)
{
    m_iconColorOverride = value;
    refresh();
}

void SideSheetPanel::setDividerColor(QColor value)
{
    m_dividerColorOverride = value;
    refresh();
}

void SideSheetPanel::resolveVariant()
{
    const auto sheetWidth = m_sheetWidthOverride.value_or(metric("width"));
    if (m_sheetWidth != sheetWidth) {
        m_sheetWidth = sheetWidth;
        emit sheetWidthChanged();
    }
    const auto headlineColor = m_headlineColorOverride.value_or(ink("headlineColor"));
    if (m_headlineColor != headlineColor) {
        m_headlineColor = headlineColor;
        emit headlineColorChanged();
    }
    const auto iconColor = m_iconColorOverride.value_or(ink("iconColor"));
    if (m_iconColor != iconColor) {
        m_iconColor = iconColor;
        emit iconColorChanged();
    }
    const auto dividerColor = m_dividerColorOverride.value_or(ink("dividerColor"));
    if (m_dividerColor != dividerColor) {
        m_dividerColor = dividerColor;
        emit dividerColorChanged();
    }
    m_close->colors()->setContentColor(m_iconColor);
    m_nav->setContentColor(m_iconColor);
    m_divider->setColor(m_dividerColor);
    m_edge->setColor(m_dividerColor);
    m_title->setStyle(spec()->property("headline").value<QObject *>(), metric("headlineLineHeight"), m_headlineColor, false);
}

void SideSheetPanel::layoutPanel(qreal viewport, qreal height)
{
    const qreal room = modal() ? viewport : parentItem() ? parentItem()->width() : 0;
    const qreal margin = m_detached ? std::min({metric("margin"), room / 2, height / 2}) : 0;
    const qreal w = qMax<qreal>(0, std::min({m_sheetWidth, metric("maxWidth"), room - 2 * margin}));
    const qreal h = qMax<qreal>(0, height - 2 * margin);
    const qreal maximum = w + 2 * margin;
    if (sheetState()) sheetState()->measure(maximum, maximum);
    const qreal extent = sheetState() ? sheetState()->extent() : 0;
    if (!modal()) setImplicitWidth(extent);
    const qreal inset = maximum > 0 ? margin * extent / maximum : 0;
    m_panel->setSize({w, h});
    m_panel->setPosition({rtl() ? extent - w - inset : viewport - extent + inset, margin});
    const qreal radius = qMax<qreal>(0, std::min({shape(), w / 2, h / 2}));
    const qreal left = m_detached || !rtl() ? radius : 0, right = m_detached || rtl() ? radius : 0;
    m_panel->updateSurface(extent, {left, right, right, left});

    const qreal pad = metric("padding"), icon = metric("iconSize"), navPad = metric("navigationPadding");
    const auto start = [this, w](qreal offset, qreal width) { return rtl() ? w - offset - width : offset; };
    const bool fits = w >= Appearance::token("iconButton.minimumTarget").toReal() + m_close->width() + 2 * navPad;
    m_nav->setSource(fits ? navigationIcon() : nullptr);
    m_title->setSource(headline());
    m_buttons->setSource(actions());
    const qreal header = qMin(h, std::max({metric("headerHeight"), m_nav->height(), m_close->height()}));
    const qreal actionBias = metric("actionsBottom") - metric("actionsTop");
    const qreal footer = actions() ? qMin(h - header, qMax(metric("actionsHeight"), m_buttons->height() + actionBias)) : 0;
    const qreal leading = m_nav->item() ? navPad + icon + metric("gap") : pad;
    m_title->measure(qMax<qreal>(0, w - leading - pad - icon - metric("gap")));
    m_title->setPosition({start(leading, m_title->width()), (header - m_title->height()) / 2});
    m_nav->setPosition({start(navPad - (m_nav->width() - icon) / 2, m_nav->width()), (header - m_nav->height()) / 2});
    const qreal edge = qMax<qreal>(0, qMin(pad - (m_close->width() - icon) / 2, w - m_close->width()));
    m_close->setPosition({rtl() ? edge : w - m_close->width() - edge, (header - m_close->height()) / 2});
    m_scroll->setY(header);
    m_scroll->setHeight(h - header - footer);
    // Hiding the viewport clears activeFocus before the host can redirect it.
    if (m_scroll->height() <= 0 && window() && m_scroll->containsItem(window()->activeFocusItem()))
        m_panel->focusFirst(Qt::TabFocusReason);
    m_scroll->setVisible(m_scroll->height() > 0);
    m_scroll->configure(content(), contentColor(), w, pad);
    m_divider->setVisible(m_showDivider && footer > 0);
    m_divider->setWidth(w);
    m_divider->setY(h - footer);
    m_buttons->setVisible(footer >= m_buttons->height());
    m_buttons->setPosition({start(pad, m_buttons->width()), h - (footer + m_buttons->height() + actionBias) / 2});
    m_edge->setVisible(m_showDivider && !modal() && !m_detached);
    m_edge->setX(rtl() ? w - m_edge->width() : 0);
    m_edge->setHeight(h);
}

} // namespace md3e
