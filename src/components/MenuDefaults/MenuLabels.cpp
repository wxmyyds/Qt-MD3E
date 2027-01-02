#include "MenuLabels.h"
#include "MenuDefaults.h"

#include <QAccessible>
#include <QScopedValueRollback>
#include <cmath>

namespace md3e {
using namespace message;

MenuLabel::MenuLabel(bool group, QQuickItem *parent)
    : QQuickItem(parent), m_group(group), m_direction(this), m_slot(new Slot(this))
{
    m_padding.update({});
    connect(this, &MenuLabel::paddingChanged, this, &MenuLabel::refresh);
    connect(&m_direction, &Direction::changed, this, &MenuLabel::refresh);
    connect(m_slot, &Slot::measureChanged, this, &MenuLabel::refresh);
    connect(this, &QQuickItem::parentChanged, this, &MenuLabel::observeParent);
    connect(Appearance::instance(), &Appearance::tokensChanged, this, [this] {
        if (!m_padding.get().isValid()) emit paddingChanged();
        else refresh();
    });
    observeParent();
}

void MenuLabel::componentComplete()
{
    QQuickItem::componentComplete();
    m_direction.bind();
    attached(this, "LayoutMirroring.childrenInherit", true);
    if (m_group) {
        attached(this, "Layout.fillWidth", true);
        attached(this, "Accessible.role", int(QAccessible::Heading));
    } else {
        attached(this, "Accessible.ignored", true);
    }
    observeParent();
    m_slot->load(m_content);
    refresh();
}

void MenuLabel::observeParent()
{
    if (m_colorSource)
        disconnect(m_colorSource, nullptr, this, nullptr);
    m_colorSource = parentItem();
    if (m_group) {
        while (m_colorSource && !m_colorSource->property("_isMenuGroup").toBool())
            m_colorSource = m_colorSource->parentItem();
    }
    if (m_colorSource)
        QQmlProperty(m_colorSource, m_group ? QStringLiteral("containerColor") : QStringLiteral("contentColor"))
            .connectNotifySignal(this, SLOT(refresh()));
    refresh();
}

void MenuLabel::setContent(QQmlComponent *source)
{
    if (m_content == source) return;
    m_content = source;
    if (isComponentComplete()) m_slot->load(source);
    emit contentChanged();
}

void MenuLabel::setContentItem(QQuickItem *item)
{
    m_slot->install(item);
}

QVariant MenuLabel::padding() const
{
    if (const auto value = m_padding.get(); value.isValid()) return value;
    const auto *defaults = MenuDefaults::instance();
    return m_group ? defaults->dropdownMenuGroupLabelHorizontalPadding()
                   : defaults->dropdownMenuItemTrailingLabelHorizontalPadding();
}

void MenuLabel::setPadding(const QVariant &padding)
{
    if (m_padding.assign(this, padding, &MenuLabel::paddingChanged))
        emit paddingChanged();
}

void DropdownMenuGroupLabel::setContentAlignment(int value)
{
    if (m_alignment == value) return;
    m_alignment = value;
    refresh();
    emit contentAlignmentChanged();
}

void MenuLabel::geometryChange(const QRectF &now, const QRectF &old)
{
    QQuickItem::geometryChange(now, old);
    if (now.size() != old.size()) refresh();
}

void MenuLabel::refresh()
{
    if (m_busy || !isComponentComplete()) return;
    QScopedValueRollback guard(m_busy, true);
    const QVariant pad = padding();
    const qreal start = field(pad, "start").toReal(), end = field(pad, "end").toReal();
    const qreal top = field(pad, "top").toReal(), bottom = field(pad, "bottom").toReal();
    auto *font = message::style(m_group ? "menu.label" : "menu.trailing");
    QColor ink = m_group ? palette()->onSurface() : palette()->onSurfaceVariant();
    if (m_colorSource) {
        const auto color = m_colorSource->property(m_group ? "containerColor" : "contentColor").value<QColor>();
        if (color.isValid()) ink = m_group ? Appearance::instance()->contentColorFor(color) : color;
    }
    m_slot->setColor(ink);
    m_slot->setStyle(font);
    auto *item = m_slot->item();
    if (isText(item) && font) {
        item->setProperty("lineHeightMode", QStringLiteral("FixedHeight"));
        item->setProperty("lineHeight", font->lineHeight());
        item->setProperty("horizontalAlignment", int(Qt::AlignLeft));
        item->setProperty("verticalAlignment", int(Qt::AlignVCenter));
        if (!item->property("wrapMode").toInt() && item->property("elide").toInt() == Qt::ElideNone)
            item->setProperty("wrapMode", QStringLiteral("Wrap"));
        attached(item, "Accessible.ignored", true, this);
    }
    qreal naturalWidth = std::ceil(start + m_slot->implicitWidth() + end);
    if (m_group) naturalWidth = qBound(metric("menu.minimumWidth"), naturalWidth, metric("menu.maximumWidth"));
    setImplicitWidth(naturalWidth);
    const qreal available = qMax<qreal>(0, width() - start - end);
    m_slot->constrain(available, !m_group);
    if (isText(item) && font) {
        item->setHeight(item->property("lineCount").toInt() * font->lineHeight());
        m_slot->setHeight(item->height());
    }
    setImplicitHeight(qMax(m_group ? metric("menu.groupLabelHeight") : 0., top + m_slot->height() + bottom));
    const qreal freeX = available - m_slot->width(), freeY = height() - top - bottom - m_slot->height();
    const qreal x = start + (m_alignment & Qt::AlignHCenter ? freeX / 2 : m_alignment & Qt::AlignRight ? freeX : 0);
    const qreal y = top + (!m_group ? 0 : m_alignment & Qt::AlignVCenter ? freeY / 2 : m_alignment & Qt::AlignBottom ? freeY : 0);
    m_slot->setPosition({m_direction.rtl() ? width() - x - m_slot->width() : x, y});
    if (m_description != m_slot->label()) {
        m_description = m_slot->label();
        if (m_group) attached(this, "Accessible.name", m_description);
        emit descriptionChanged();
    }
}

} // namespace md3e
