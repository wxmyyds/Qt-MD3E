#include "ModalWideNavigationRail.h"

namespace md3e {
using namespace message;

ModalWideNavigationRail::ModalWideNavigationRail(QQuickItem *parent)
    : RailBase(parent), m_popup(new Popup(this, QStringLiteral("modalWideRailPopup"))),
      m_inline(new Surface(this, QStringLiteral("modalWideRailInline"))),
      m_expandedProperties(new ModalWideNavigationRailProperties(this))
{
    m_collapsedShape.update(0);
    connect(this, &ModalWideNavigationRail::collapsedShapeChanged, this, &ModalWideNavigationRail::refresh);
    connect(this, &ModalWideNavigationRail::expandedShapeChanged, this, &ModalWideNavigationRail::refresh);
    m_inline->setZ(-1);
    m_panel->setObjectName(QStringLiteral("modalWideRailSheet"));
    m_popup->scrim()->setObjectName(QStringLiteral("modalWideRailScrim"));
    connect(this, &QQuickItem::windowChanged, this, &ModalWideNavigationRail::refresh);
    connect(this, &QQuickItem::visibleChanged, this, &ModalWideNavigationRail::refresh);
    connect(m_popup, &Popup::reposition, this, &ModalWideNavigationRail::refresh);
    connect(m_popup, &Popup::backPress, this, [this] {
        if (state() && (!m_expandedProperties || m_expandedProperties->shouldDismissOnBackPress()))
            state()->collapse();
    });
    connect(m_popup, &Popup::outsidePress, this, [this] {
        if (state() && (!m_expandedProperties || m_expandedProperties->shouldDismissOnClickOutside()))
            state()->collapse();
    });
    refresh();
}

void ModalWideNavigationRail::arrange()
{
    const qreal radius = metric("shapes.large");
    const QVariantMap shape{{QStringLiteral("topStart"), 0}, {QStringLiteral("bottomStart"), 0},
                            {QStringLiteral("topEnd"), radius}, {QStringLiteral("bottomEnd"), radius}};
    if (m_expandedShape.followsTheme() && m_expandedShape.update(shape))
        emit expandedShapeChanged();
    const bool open = state() && (expanded() || state()->currentValue() == WideNavigationRailValue::Expanded || state()->isAnimating());
    const bool modal = open && window() && isVisible();
    const auto collapsed = m_hideOnCollapse ? 0 : metric("navigationRail.collapsedWidth");
    setImplicitWidth(collapsed);
    m_inline->setVisible(modal && !m_hideOnCollapse);
    m_inline->setSize({collapsed, height()});
    m_inline->setFill(colors()->containerColor());
    m_inline->setCorners(corners(collapsedShape(), m_direction->rtl()));
    m_panel->setVisible(modal || !m_hideOnCollapse);
    // Move the panel as a unit: delegates, header, and per-item state survive
    // transitions and Repeater still has exactly one visual insertion point.
    if (modal) {
        m_popup->show(true, true);
        m_panel->setParentItem(m_popup->contentItem());
        layoutPanel(expandedShape(), PanelMode::Modal, m_expandedHeaderTopPadding);
        m_popup->setSize(m_panel->size());
        m_popup->setX(m_direction->rtl() ? window()->width() - m_panel->width() : 0);
        m_popup->scrim()->setFill(colors()->modalScrimColor());
        m_popup->scrim()->setOpacity(progress());
        m_popup->setOpened(true);
    } else {
        m_panel->setParentItem(this);
        m_popup->hide();
        layoutPanel(collapsedShape(), PanelMode::Inline);
    }
    if (m_open != open) {
        m_open = open;
        emit modalOpenChanged();
    }
}
} // namespace md3e
