#include "MenuItemBase.h"
#include "../Button/ButtonStyle.h"

namespace md3e {
using namespace message;

MenuItemBase::MenuItemBase(QQuickItem *parent)
    : ActionItem(true, parent), m_iconBox(new QQuickItem(this)),
      m_leading(new Slot(m_iconBox, QStringLiteral("menuItemLeading"))), m_label(new Slot(this, QStringLiteral("menuItemText"))),
      m_support(new Slot(this, QStringLiteral("menuItemSupporting"))), m_trailing(new Slot(this, QStringLiteral("menuItemTrailing")))
{
    connect(this, &MenuItemBase::horizontalArrangementChanged, this, &MenuItemBase::refresh);
    connect(this, &MenuItemBase::contentPaddingChanged, this, &MenuItemBase::refresh);
    for (auto *slot : {m_leading, m_label, m_support, m_trailing})
        connect(slot, &Slot::measureChanged, this, &MenuItemBase::refresh);
    connect(&m_expand, &QVariantAnimation::valueChanged, this, [this](const QVariant &v) { m_expansion = v.toReal(); refresh(); });
    connect(&m_opacity, &QVariantAnimation::valueChanged, this, [this](const QVariant &v) { m_leading->setOpacity(v.toReal()); });
    connect(&m_opacity, &QVariantAnimation::finished, this, &MenuItemBase::refresh);
    connect(&m_color, &QVariantAnimation::valueChanged, this, [this](const QVariant &v) { m_surface->setColor(v.value<QColor>()); });
    connect(&m_shape, &QVariantAnimation::valueChanged, this, [this](const QVariant &v) { applyShape(v.toReal()); });
}

void MenuItemBase::applyShape(qreal fraction)
{
    const auto corner = [&](int i) { return m_from[i] + fraction * (m_to[i] - m_from[i]); };
    m_surface->setTargetShape(QVariantMap{{QStringLiteral("topLeft"), corner(0)}, {QStringLiteral("topRight"), corner(1)},
                                          {QStringLiteral("bottomRight"), corner(2)}, {QStringLiteral("bottomLeft"), corner(3)}});
}

void MenuItemBase::reveal(bool expanded, bool animated)
{
    if (expanded == m_showIcon && animated && m_initialized)
        return;
    m_showIcon = expanded;
    const qreal target = expanded ? 1 : 0;
    if (animated && m_initialized) {
        motion(m_expand, "menu.motion", m_expansion, target);
        motion(m_opacity, "menu.effectsMotion", m_leading->opacity(), target);
        m_expand.start();
        m_opacity.start();
    } else {
        m_expand.stop();
        m_opacity.stop();
        m_expansion = target;
        m_leading->setOpacity(target);
    }
}

void MenuItemBase::styleSlot(Slot *slot, QQmlComponent *component, const QColor &color, const char *path, qreal iconSize)
{
    auto *font = message::style(path);
    slot->load(component);
    slot->setColor(color);
    slot->setStyle(font);
    auto *item = slot->item();
    slot->setVisible(item);
    if (!item)
        return;
    if (isText(item) && font) {
        item->setProperty("lineHeightMode", QStringLiteral("FixedHeight"));
        item->setProperty("lineHeight", font->lineHeight());
        item->setProperty("horizontalAlignment", int(Qt::AlignLeft));
        item->setProperty("verticalAlignment", int(Qt::AlignVCenter));
        if (!item->property("wrapMode").toInt() && item->property("elide").toInt() == Qt::ElideNone)
            item->setProperty("wrapMode", QStringLiteral("Wrap"));
        attached(item, "Accessible.ignored", true, this);
    } else if (item->property("iconSize").isValid()) {
        if (iconSize > 0 && item->property("iconSize").toReal() == 22)
            item->setProperty("iconSize", iconSize);
        attached(item, "Accessible.ignored", true, this);
    }
}

void MenuItemBase::layout(QAccessible::Role role, bool selected, QObject *colors, const QVariant &shape,
                          QQmlComponent *activeIcon, QQmlComponent *trailing)
{
    const bool expressive = role != QAccessible::MenuItem;
    const bool choice = role == QAccessible::CheckBox || role == QAccessible::RadioButton;
    const bool supporting = expressive && m_supportingText;
    const bool hasLeading = m_leadingIcon || activeIcon;
    const bool expand = activeIcon && !m_leadingIcon;
    const qreal p = metric("menu.horizontalPadding"), v = expressive ? metric("menu.itemVerticalPadding") : 0;
    const qreal spacing = metric("menu.spacing");
    const QVariantMap padding{{QStringLiteral("start"), p}, {QStringLiteral("end"), p}, {QStringLiteral("top"), v}, {QStringLiteral("bottom"), v}};
    const QVariantMap arrangement{{QStringLiteral("spacing"), spacing}, {QStringLiteral("leadingSpacing"), spacing}, {QStringLiteral("trailingSpacing"), spacing}};
    if (m_horizontalArrangement.followsTheme() && m_horizontalArrangement.update(arrangement))
        emit horizontalArrangementChanged();
    if (m_contentPadding.followsTheme() && m_contentPadding.update(padding))
        emit contentPaddingChanged();
    if (!colors)
        return;
    const auto resolve = [this, selected, colors](const char *normal, const char *active, const char *disabled) {
        return colors->property(!isEnabled() ? disabled : selected ? active : normal).value<QColor>();
    };
    const QColor label = resolve("textColor", "selectedTextColor", "disabledTextColor");
    const QColor fill = expressive ? resolve("containerColor", "selectedContainerColor", "disabledContainerColor") : QColor(Qt::transparent);
    const QColor leading = resolve("leadingIconColor", "selectedLeadingIconColor", "disabledLeadingIconColor");
    const QColor end = choice ? resolve("trailingContentColor", "selectedTrailingContentColor", "disabledTrailingContentColor")
                              : resolve("trailingIconColor", "trailingIconColor", "disabledTrailingIconColor");
    const bool animate = m_initialized && isVisible() && window();
    const bool changed = m_selected != selected || fill != m_fill || textColor() != label || leadingColor() != leading;
    m_selected = selected;
    m_surface->setStateLayerColor(label);
    m_surface->setRippleColor(label);
    if (m_fill != fill || !animate) {
        m_fill = fill;
        m_color.stop();
        if (animate) {
            motion(m_color, "menu.effectsMotion", m_surface->color(), fill);
            m_color.start();
        } else {
            m_surface->setColor(fill);
        }
    }
    const auto radii = corners(shape, m_direction->rtl());
    if (m_to != radii || !animate) {
        m_shape.stop();
        m_from = m_surface->corners();
        m_to = radii;
        if (animate) {
            motion(m_shape, "menu.motion", 0., 1.);
            m_shape.start();
        } else {
            applyShape(1);
        }
    }
    reveal(!expand || selected, expand && animate);
    const bool show = hasLeading && (!expand || selected || m_expansion != 0 || m_leading->opacity() > 0);
    auto *icon = activeIcon && (selected || expand) ? activeIcon : m_leadingIcon.data();
    const qreal iconSize = metric(expressive ? "menu.iconSize" : "menu.classicIconSize");
    styleSlot(m_leading, show ? icon : nullptr, leading, "menu.label", iconSize);
    styleSlot(m_label, m_text, label, "menu.label", 0);
    styleSlot(m_support, supporting ? m_supportingText.data() : nullptr, label, "menu.supporting", 0);
    styleSlot(m_trailing, trailing, end, "menu.trailing", iconSize);
    if (changed)
        emit appearanceChanged();
    const auto pads = button::padding(button::value(contentPadding()));
    const bool rtl = m_direction->rtl();
    const qreal x = expressive ? metric("menu.padding") : 0;
    const qreal y = supporting ? metric("menu.supportingInset") : 0;
    const auto horizontal = horizontalArrangement();
    const auto gap = [&](const char *key) {
        if (!expressive)
            return p;
        auto value = field(horizontal, key);
        if (!value.isValid())
            value = field(horizontal, "spacing");
        bool numeric = false;
        const auto number = horizontal.toReal(&numeric);
        return numeric ? number : value.isValid() ? value.toReal() : spacing;
    };
    const qreal first = hasLeading ? gap("leadingSpacing") : 0, last = trailing ? gap("trailingSpacing") : 0;
    m_leading->natural();
    const qreal full = qMax(iconSize, m_leading->width());
    const qreal lead = hasLeading ? qMax<qreal>(0, m_expansion * full) : 0;
    const qreal natural = qMax(m_label->implicitWidth(), m_support->implicitWidth());
    const qreal tail = trailing ? qMax(iconSize, m_trailing->implicitWidth()) : 0;
    const qreal preferred = qCeil(pads.left() + lead + first + natural + last + tail + pads.right());
    setImplicitWidth(2 * x + qBound(metric("menu.minimumWidth"), preferred, metric("menu.maximumWidth")));
    const qreal left = x + (rtl ? pads.right() : pads.left());
    const qreal row = qMax<qreal>(0, width() - 2 * x - pads.left() - pads.right());
    const qreal free = qMax<qreal>(0, row - lead - first - last);
    const qreal endWidth = qMin(tail, free - qMin(natural, free / 2));
    m_trailing->constrain(endWidth);
    for (auto *slot : {m_label, m_support, m_trailing}) {
        if (slot != m_trailing)
            slot->constrain(free - endWidth, true);
        if (isText(slot->item()) && slot->textStyle()) {
            const auto h = slot->item()->property("lineCount").toInt() * slot->textStyle()->property("lineHeight").toReal();
            slot->item()->setHeight(h);
            slot->setHeight(h);
        }
    }
    const auto labels = m_label->height() + m_support->height();
    const auto target = metric("menu.targetHeight");
    const auto surface = qMax(expressive ? metric("menu.itemHeight") : target,
                              pads.top() + qMax(labels, qMax(m_leading->height(), m_trailing->height())) + pads.bottom());
    const qreal inset = y + qMax<qreal>(0, (target - surface) / 2);
    setImplicitHeight(qCeil(2 * y + qMax(target, surface)));
    attached(this, "Layout.fillWidth", true);
    attached(this, "Layout.minimumHeight", implicitHeight());
    m_input->setBackgroundInsets({x, inset, x, inset});
    const auto center = (height() + pads.top() - pads.bottom()) / 2;
    m_iconBox->setClip(expand);
    m_iconBox->setSize({lead, m_leading->height()});
    m_iconBox->setPosition({left + (rtl ? row - lead : 0), center - m_leading->height() / 2});
    m_leading->setX((full - m_leading->width()) / 2 + (rtl ? 0 : lead - full));
    m_label->setPosition({left + (rtl ? endWidth + last : lead + first), center - labels / 2});
    m_support->setPosition({m_label->x(), m_label->y() + m_label->height()});
    m_trailing->setPosition({left + (rtl ? 0 : row - endWidth) + (endWidth - m_trailing->width()) / 2,
                             center - m_trailing->height() / 2});
    QStringList descriptions{m_support->label(), m_trailing->label()};
    if (m_trailing->item() && descriptions.last().isEmpty())
        descriptions.last() = m_trailing->item()->property("_description").toString();
    descriptions.removeAll(QString());
    describe(role, selected, m_label->label(), descriptions.join(QStringLiteral(", ")));
}
} // namespace md3e
