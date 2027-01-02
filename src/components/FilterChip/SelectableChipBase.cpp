#include "SelectableChipBase.h"
#include "../Badge/ComponentSlot.h"
#include "../Button/ButtonStyle.h"
#include "../Button/ButtonSurface.h"
#include "../Button/SurfaceShadow.h"
#include "Typography.h"
#include <QQmlContext>
#include <QScopedValueRollback>

namespace md3e {

class ChipSlot final : public ComponentSlot {
    Q_OBJECT
    Q_PROPERTY(qreal iconSize READ slotSize NOTIFY slotSizeChanged)
    Q_PROPERTY(qreal avatarSize READ slotSize NOTIFY slotSizeChanged)
  public:
    ChipSlot(QQuickItem *parent, const QString &name) : ComponentSlot(parent)
    {
        setObjectName(name);
        connect(this, &ComponentSlot::itemChanged, this, [this] {
            auto *child = item();
            if (!child)
                return;
            const bool icon = child->property("opticalSize").isValid();
            m_text = !icon && child->property("lineHeightMode").isValid();
            m_resize = icon && child->property("iconSize").toReal() == 22;
            m_tint = (icon || m_text) && child->property("color").value<QColor>() == QColor(Qt::black);
            if (auto *context = qmlContext(child); context && context->isValid() && (icon || m_text))
                QQmlProperty::write(child, QStringLiteral("Accessible.ignored"), true, context);
        });
    }
    qreal slotSize() const { return m_size; }
    void configure(QQmlComponent *component, const QColor &ink, qreal size, const QFont &font)
    {
        if (m_size != size) {
            m_size = size;
            emit slotSizeChanged();
        }
        setContentColor(ink);
        setSource(component);
        setVisible(component);
        if (auto *child = item()) {
            if (m_resize)
                child->setProperty("iconSize", size);
            if (m_tint)
                child->setProperty("color", ink);
            if (m_text) {
                applyFont(font);
                child->setProperty("elide", int(Qt::ElideRight));
            }
        }
    }
  signals:
    void slotSizeChanged();
  private:
    qreal m_size = 0;
    bool m_tint = false, m_text = false, m_resize = false;
};

SelectableChipBase::SelectableChipBase(Variant variant, QQuickItem *parent)
    : ButtonInput(parent), m_variant(variant), m_content(new QQuickItem(this)), m_shadow(new SurfaceShadow(background())),
      m_labelSlot(new ChipSlot(m_content, QStringLiteral("chipLabel"))),
      m_leading(new ChipSlot(m_content, QStringLiteral("chipLeading"))),
      m_trailing(new ChipSlot(m_content, QStringLiteral("chipTrailing"))),
      m_portrait(new ChipSlot(m_content, QStringLiteral("chipAvatar")))
{
    setAccessibleRole(QAccessible::CheckBox);
    background()->setReady(false);
    background()->setTokens(Appearance::instance()->chip());
    background()->setObjectName(QStringLiteral("chipSurface"));
    background()->setShapeMotion(Appearance::token("animation.expressiveFastSpatial").value<QObject *>());
    m_shadow->setObjectName(QStringLiteral("chipShadow"));
    connect(m_shadow, &SurfaceShadow::targetElevationChanged, this, &SelectableChipBase::targetElevationChanged);
    connect(this, &ButtonInput::clicked, this, [this] { button::invoke(this, m_onClick); });
    connect(this, &ButtonInput::interactionSourceChanged, this, [this] {
        disconnect(m_drag);
        auto *source = interactionSource();
        if (source && source->property("dragged").isValid())
            m_drag = connect(source, SIGNAL(draggedChanged()), this, SLOT(refresh()));
        refresh();
    });
    for (auto signal : {&ButtonInput::hoveredChanged, &ButtonInput::downChanged, &ButtonInput::visualFocusChanged,
                        &ButtonInput::mirroredChanged})
        connect(this, signal, this, &SelectableChipBase::refresh);
    connect(this, &QQuickItem::enabledChanged, this, &SelectableChipBase::refresh);
    connect(Appearance::instance(), &Appearance::tokensChanged, this, &SelectableChipBase::refresh);
    for (auto *slot : {m_labelSlot, m_leading, m_trailing, m_portrait}) {
        connect(slot, &ComponentSlot::itemChanged, this, &SelectableChipBase::refresh);
        connect(slot, &QQuickItem::implicitWidthChanged, this, &SelectableChipBase::refresh);
        connect(slot, &QQuickItem::implicitHeightChanged, this, &SelectableChipBase::refresh);
    }
    connect(m_labelSlot, &ComponentSlot::itemChanged, this, [this] {
        if (auto *item = m_labelSlot->item())
            QQmlProperty(item, QStringLiteral("text")).connectNotifySignal(this, SLOT(updateName()));
    });
    setShapes(new ChipShapes(this));
    setColors(new SelectableChipColors(variant == Elevated ? SelectableChipColors::Variant::ElevatedTonal
                                                           : SelectableChipColors::Variant::Tonal, this));
    using E = SelectableChipElevation::Variant;
    setElevation(new SelectableChipElevation(variant == Elevated ? E::Elevated : variant == Input ? E::Input : E::Filter, this));
    m_busy = false;
    refresh();
    background()->setReady(true);
}

void SelectableChipBase::componentComplete()
{
    ButtonInput::componentComplete();
    background()->setReady(false);
    refresh();
    background()->setReady(true);
}

void SelectableChipBase::geometryChange(const QRectF &geometry, const QRectF &old)
{
    ButtonInput::geometryChange(geometry, old);
    if (geometry.size() != old.size())
        refresh();
}

qreal SelectableChipBase::targetElevation() const { return m_shadow->targetElevation(); }

void SelectableChipBase::setSelected(bool value)
{
    if (selected() == value)
        return;
    m_selected = value;
    refresh();
    emit selectedChanged();
}

void SelectableChipBase::setOnClick(QJSValue value)
{
    if (m_onClick.strictlyEquals(value))
        return;
    m_onClick = value;
    emit onClickChanged();
}

void SelectableChipBase::setLabel(QQmlComponent * value)
{
    if (label() == value)
        return;
    m_label = value;
    refresh();
    emit labelChanged();
}

void SelectableChipBase::setLeadingIcon(QQmlComponent * value)
{
    if (leadingIcon() == value)
        return;
    m_leadingIcon = value;
    refresh();
    emit leadingIconChanged();
}

void SelectableChipBase::setTrailingIcon(QQmlComponent * value)
{
    if (trailingIcon() == value)
        return;
    m_trailingIcon = value;
    refresh();
    emit trailingIconChanged();
}

void SelectableChipBase::setShapes(ChipShapes * value)
{
    if (shapes() == value)
        return;
    button::observe(m_shapes, value, {"shape", "selectedShape", "pressedShape"},
                    this, SLOT(refresh()));
    m_shapes.set(this, value);
    refresh();
    emit shapesChanged();
}

void SelectableChipBase::setColors(SelectableChipColors * value)
{
    if (colors() == value)
        return;
    button::observe(m_colors, value, {"containerColor", "labelColor", "leadingIconColor", "trailingIconColor", "disabledContainerColor", "disabledLabelColor", "disabledLeadingIconColor", "disabledTrailingIconColor", "selectedContainerColor", "disabledSelectedContainerColor", "selectedLabelColor", "selectedLeadingIconColor", "selectedTrailingIconColor"},
                    this, SLOT(refresh()));
    m_colors.set(this, value);
    refresh();
    emit colorsChanged();
}

void SelectableChipBase::setElevation(SelectableChipElevation * value)
{
    if (elevation() == value)
        return;
    button::observe(m_elevation, value, {"elevation", "pressedElevation", "focusedElevation", "hoveredElevation", "draggedElevation", "disabledElevation"},
                    this, SLOT(refresh()));
    m_elevation.set(this, value);
    refresh();
    emit elevationChanged();
}

void SelectableChipBase::setBorder(QVariant value)
{
    value = button::value(value);
    m_borderSet = true;
    if (border() == value)
        return;
    button::observe(m_border.object(), value.value<QObject *>(), {"width", "color"},
                    this, SLOT(refresh()));
    m_border.set(this, value);
    refresh();
    emit borderChanged();
}

void SelectableChipBase::setHorizontalArrangement(QVariant value)
{
    value = button::value(value);
    m_horizontalArrangementSet = true;
    if (horizontalArrangement() == value)
        return;
    button::observe(m_horizontalArrangement.object(), value.value<QObject *>(), {"leadingSpacing", "trailingSpacing"},
                    this, SLOT(refresh()));
    m_horizontalArrangement.set(this, value);
    refresh();
    emit horizontalArrangementChanged();
}

void SelectableChipBase::setContentPadding(QVariant value)
{
    value = button::value(value);
    m_contentPaddingSet = true;
    if (contentPadding() == value)
        return;
    button::observe(m_contentPadding.object(), value.value<QObject *>(), {"start", "end", "top", "bottom"},
                    this, SLOT(refresh()));
    m_contentPadding.set(this, value);
    refresh();
    emit contentPaddingChanged();
}

void SelectableChipBase::setText(QString value)
{
    if (text() == value)
        return;
    m_text = value;
    refresh();
    emit textChanged();
}

void SelectableChipBase::setFont(QFont value)
{
    m_fontSet = true;
    if (font() == value)
        return;
    m_font = value;
    refresh();
    emit fontChanged();
}

void SelectableChipBase::setAvatar(QQmlComponent * value)
{
    if (avatar() == value)
        return;
    m_avatar = value;
    refresh();
    emit avatarChanged();
}

void SelectableChipBase::updateName()
{
    auto *label = m_labelSlot->item();
    setAccessibleName(m_text.isEmpty() && label && label->property("lineHeightMode").isValid()
                      ? label->property("text").toString() : m_text);
}

void SelectableChipBase::refresh()
{
    if (m_busy || !isComponentComplete() || !m_colors)
        return;
    auto *context = qmlContext(this);
    if (context && !context->isValid())
        return;
    QScopedValueRollback guard(m_busy, true);
    const auto *tokens = Appearance::instance()->chip();
    const auto metric = [tokens](const char *key) { return tokens->property(key).toReal(); };
    const bool enabled = isEnabled(), lead = m_avatar || m_leadingIcon, trail = m_trailingIcon;
    const bool drag = interactionSource() && interactionSource()->property("dragged").toBool();
    const auto ink = m_colors->resolveLabel(enabled, m_selected);
    const auto leadingInk = m_colors->resolveLeading(enabled, m_selected);
    if (!m_fontSet && m_font != Typography::instance()->labelLarge()->font()) {
        m_font = Typography::instance()->labelLarge()->font();
        emit fontChanged();
    }
    if (!m_borderSet) {
        const QVariant next = m_variant == Elevated ? QVariant::fromValue(nullptr) : QVariant(ChipDefaults::border(enabled, m_selected));
        if (next != border()) {
            m_border.set(this, next);
            emit borderChanged();
        }
    }
    if (!m_contentPaddingSet) {
        const auto next = ChipDefaults::insets(m_variant == Input, m_avatar, m_leadingIcon, trail);
        if (contentPadding() != next) {
            m_contentPadding.set(this, next);
            emit contentPaddingChanged();
        }
    }
    if (!m_horizontalArrangementSet) {
        const auto next = ChipDefaults::arrangement(lead, false, trail);
        if (horizontalArrangement() != next) {
            m_horizontalArrangement.set(this, next);
            emit horizontalArrangementChanged();
        }
    }
    const auto padding = button::padding(contentPadding());
    const qreal first = button::field(horizontalArrangement(), "leadingSpacing").toReal();
    const qreal last = button::field(horizontalArrangement(), "trailingSpacing").toReal();
    const qreal start = padding.left() + (lead ? 0 : first), end = padding.right() + (trail ? 0 : last);
    if (start != m_start || end != m_end || first != m_leadingGap || last != m_trailingGap) {
        m_start = start;
        m_end = end;
        m_leadingGap = first;
        m_trailingGap = last;
        emit metricsChanged();
    }
    const qreal icon = metric("iconSize"), avatarSize = metric("avatarSize"), minimum = metric("minimumTarget");
    m_portrait->configure(m_avatar, leadingInk, avatarSize, m_font);
    m_portrait->fit({avatarSize, avatarSize});
    m_portrait->setOpacity(enabled ? 1 : metric("disabledContentOpacity"));
    m_leading->configure(m_avatar ? nullptr : m_leadingIcon.data(), leadingInk, icon, m_font);
    m_labelSlot->configure(m_label, ink, 0, m_font);
    m_trailing->configure(m_trailingIcon, m_colors->resolveTrailing(enabled, m_selected), icon, m_font);
    updateName();
    if (context) {
        QQmlProperty::write(this, QStringLiteral("Accessible.checkable"), true, context);
        QQmlProperty::write(this, QStringLiteral("Accessible.checked"), m_selected, context);
    }
    const qreal labelWidth = m_labelSlot->implicitWidth();
    const qreal before = start + (lead ? (m_avatar ? avatarSize : icon) + first : 0);
    const qreal after = end + (trail ? last + m_trailing->implicitWidth() : 0);
    const qreal contentHeight = qMax(metric("height"), m_labelSlot->implicitHeight() + padding.top() + padding.bottom());
    setImplicitSize(qMax(minimum, qreal(qCeil(before + labelWidth + after))), qMax(minimum, contentHeight));
    setLayoutMinimum({minimum, implicitHeight()});
    const qreal inset = qMax(0., (height() - contentHeight) / 2);
    setBackgroundInsets({0, inset, 0, inset});
    m_content->setSize(size());
    const qreal center = (height() + padding.top() - padding.bottom()) / 2;
    const auto place = [&](ChipSlot *slot, qreal x) {
        slot->setPosition({mirrored() ? width() - x - slot->width() : x, center - slot->height() / 2});
    };
    place(m_avatar ? m_portrait : m_leading, start);
    place(m_labelSlot, before);
    place(m_trailing, before + labelWidth + last);
    background()->setColor(m_colors->resolveContainer(enabled, m_selected));
    background()->setRippleColor(ink);
    background()->setStateLayerColor(ink);
    background()->setTargetShape(m_shapes ? m_shapes->resolve(m_selected, enabled && down()) : tokens->property("radius"));
    background()->setBorderSpec(border());
    m_shadow->setTint(ThemeController::instance()->colors()->shadow());
    m_shadow->setSnapWhenDisabled(!enabled);
    m_shadow->setTargetElevation(m_elevation ? m_elevation->resolve(enabled, hovered(), visualFocus(), down(), drag) : 0);
}

} // namespace md3e

#include "SelectableChipBase.moc"
