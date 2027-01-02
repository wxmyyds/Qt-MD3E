#include "FieldControl.h"

#include "Appearance.h"
#include "FieldDecoration.h"
#include "FieldEditor.h"
#include "../Style/StateMotion.h"
#include "../Button/ButtonStyle.h"
#include "../StateLayer/StateLayer.h"
#include "../TextFieldLabelPosition/TextFieldLabelPosition.h"
#include "../TextFieldLineLimits/TextFieldLineLimits.h"

#include <QAccessible>
#include <QCursor>
#include <QGuiApplication>
#include <QInputMethod>
#include <QQmlContext>
#include <QScopedValueRollback>

namespace md3e {
namespace {

constexpr const char *sourceKeys[] = {"focused", "pressed", "hovered"};

QFont fieldFont(QObject *style)
{
    QFont result;
    const auto family = style->property("family").toString();
    if (!family.isEmpty())
        result.setFamily(family);
    result.setPixelSize(style->property("pixelSize").toInt());
    result.setWeight(QFont::Weight(style->property("weight").toInt()));
    result.setLetterSpacing(QFont::AbsoluteSpacing, style->property("letterSpacing").toReal());
    return result;
}

void animate(QVariantAnimation &animation, QObject *motion, qreal from, qreal to)
{
    const auto easing = detail::stateMotionCurve(QEasingCurve::BezierSpline, motion->property("curve"));
    animation.stop();
    {
        QSignalBlocker block(&animation);
        animation.setDuration(qMax(0, motion->property("duration").toInt()));
        animation.setEasingCurve(easing);
        animation.setStartValue(from);
        animation.setEndValue(to);
        animation.setCurrentTime(0);
    }
    animation.start();
}

} // namespace

FieldControl::FieldControl(bool outlined, QQuickItem *parent)
    : QQuickItem(parent), m_outlined(outlined), m_spec(Appearance::instance()->textField()),
      m_box(new QQuickItem(this)), m_fill(new FieldDecoration(m_box)),
      m_stateLayer(outlined ? nullptr : new StateLayer(m_box)), m_border(new FieldDecoration(m_box))
{
    m_limits.update(int(TextFieldLineLimits::Default));
    m_position.update(outlined ? TextFieldLabelPosition::cutout() : TextFieldLabelPosition::inside());
    connect(this, &FieldControl::labelPositionChanged, this, &FieldControl::syncTheme);
    connect(this, &FieldControl::lineLimitsChanged, this, [this] {
        syncEditor();
        layout();
    });
    connect(this, &FieldControl::shapeChanged, this, &FieldControl::layout);
    connect(this, &FieldControl::contentPaddingChanged, this, &FieldControl::layout);
    setFlag(ItemIsFocusScope);
    setAcceptedMouseButtons(Qt::LeftButton);
    setAcceptHoverEvents(true);
    setFiltersChildMouseEvents(true);
    setCursor(Qt::IBeamCursor);
    m_box->setObjectName(QStringLiteral("fieldBox"));
    m_fill->setObjectName(QStringLiteral("fieldContainer"));
    m_border->setObjectName(outlined ? QStringLiteral("fieldOutline") : QStringLiteral("fieldIndicator"));
    if (m_stateLayer)
        m_stateLayer->setObjectName(QStringLiteral("fieldState"));
    // Preserve logical tab order even under mirroring or slot replacement.
    for (Slot slot : {LeadingIcon, Label, Prefix, Placeholder, Suffix, TrailingIcon, SupportingText}) {
        if (slot == Placeholder) {
            m_viewport = new FieldViewport(m_box);
            m_editor = m_viewport->editor();
            m_editor->setFocus(true);
        }
        auto *host = m_slots[slot] = new FieldSlot(slot == SupportingText ? this : m_box);
        connect(host, &ComponentSlot::itemChanged, this, [this, slot] { configureSlot(slot); });
        connect(host, &QQuickItem::implicitWidthChanged, this, &FieldControl::layout);
        connect(host, &QQuickItem::implicitHeightChanged, this, &FieldControl::layout);
    }
    m_slots[Label]->setObjectName(QStringLiteral("fieldLabel"));
    m_slots[Label]->setTransformOrigin(TopLeft);
    m_slots[Placeholder]->setObjectName(QStringLiteral("fieldHint"));
    m_slots[Placeholder]->setClip(true);
    m_slots[SupportingText]->setObjectName(QStringLiteral("fieldHelper"));
    for (int i = 0; i < MotionCount; ++i) {
        connect(&m_animations[i], &QVariantAnimation::valueChanged, this, [this, i](const QVariant &v) {
            m_values[i] = v.toReal();
            layout();
        });
    }
    connect(&m_tint, &QVariantAnimation::valueChanged, this, [this](const QVariant &v) { applyColors(v.toReal()); });
    connect(m_editor, &FieldEditor::accepted, this, &FieldControl::keyboardAction);
    connect(m_editor, &FieldEditor::pointerPressed, this, &FieldControl::setPressed);
    connect(m_editor, &FieldEditor::textEdited, this, [this] {
        if (m_state && m_state->property("text").toString() != m_editor->text())
            m_state->setProperty("text", m_editor->text());
    });
    connect(m_editor, &FieldEditor::layoutChanged, this, &FieldControl::layout);
    connect(m_editor, &FieldEditor::textChanged, this, &FieldControl::syncStyle);
    connect(m_editor, &FieldEditor::preeditChanged, this, &FieldControl::syncStyle);
    connect(m_editor, &FieldEditor::activeFocusChanged, this, &FieldControl::syncStyle);
    const auto availability = [this] {
        if (!isEnabled() || !isVisible()) {
            m_pressed = m_hovered = false;
            if (hasActiveFocus())
                setFocus(false);
        }
        syncStyle();
    };
    connect(this, &QQuickItem::enabledChanged, this, availability);
    connect(this, &QQuickItem::visibleChanged, this, availability);
    connect(Appearance::instance(), &Appearance::tokensChanged, this, &FieldControl::syncTheme);
    auto *defaultColors = new TextFieldColors(this);
    defaultColors->set_outlined(outlined);
    setColors(defaultColors);
    syncTheme();
    m_ready = true;
}

FieldControl::~FieldControl()
{
    disconnect(this, nullptr, this, nullptr);
    releaseSource();
    disconnect(m_editor, nullptr, this, nullptr);
    for (auto *slot : m_slots)
        disconnect(slot, nullptr, this, nullptr);
}

void FieldControl::classBegin()
{
    QQuickItem::classBegin();
    m_complete = m_ready = false;
}

void FieldControl::componentComplete()
{
    QQuickItem::componentComplete();
    m_complete = true;
    if (auto *context = qmlContext(this)) {
        QQmlProperty::write(this, QStringLiteral("Accessible.ignored"), true, context);
        QQmlProperty::write(this, QStringLiteral("LayoutMirroring.childrenInherit"), true, context);
        QQmlProperty(this, QStringLiteral("LayoutMirroring.enabled"), context).connectNotifySignal(this, SLOT(syncMirroring()));
        QQmlProperty(this, QStringLiteral("Accessible.name"), context).connectNotifySignal(this, SLOT(syncAccessibility()));
        QQmlProperty(this, QStringLiteral("Accessible.description"), context).connectNotifySignal(this, SLOT(syncAccessibility()));
        QQmlProperty::write(m_editor, QStringLiteral("Accessible.role"), int(QAccessible::EditableText), context);
        QQmlProperty::write(m_editor, QStringLiteral("Accessible.focusable"), true, context);
        QQmlProperty::write(m_slots[SupportingText], QStringLiteral("Accessible.role"), int(QAccessible::AlertMessage), context);
    }
    syncMirroring();
    for (int i = 0; i < SlotCount; ++i)
        m_slots[i]->setSource(m_sources[i]);
    syncText();
    syncTheme();
    syncAccessibility();
    m_ready = true;
}

QQuickItem *FieldControl::editor() const { return m_editor; }
bool FieldControl::single() const { return lineLimits() == QVariant(int(TextFieldLineLimits::SingleLine)); }
bool FieldControl::above() const { return label() && button::field(labelPosition(), "above").toBool(); }
bool FieldControl::cutout() const { return label() && button::field(labelPosition(), "cutout").toBool(); }
bool FieldControl::raised() const
{
    return !floating() || button::field(labelPosition(), "isAlwaysMinimized").toBool() || focused() || !empty();
}

void FieldControl::setState(QObject *object)
{
    if (m_state == object)
        return;
    disconnect(m_stateDestroyed);
    if (m_state)
        disconnect(m_state, nullptr, this, SLOT(syncText()));
    m_state.set(this, object);
    m_editor->resetEditingSession();
    if (object) {
        QQmlProperty(object, QStringLiteral("text")).connectNotifySignal(this, SLOT(syncText()));
        m_stateDestroyed = connect(object, &QObject::destroyed, this, [this] {
            m_editor->resetEditingSession();
            syncText();
            emit stateChanged();
        });
    }
    syncText();
    emit stateChanged();
}

void FieldControl::syncText()
{
    m_editor->setText(m_state ? m_state->property("text").toString() : QString());
}

void FieldControl::setSlot(Slot slot, QQmlComponent *component)
{
    if (m_sources[slot] == component)
        return;
    m_sources[slot] = component;
    if (m_complete)
        m_slots[slot]->setSource(component);
    syncTheme();
    static constexpr void (FieldControl::*changed[])() = {
        &FieldControl::labelChanged,
        &FieldControl::placeholderChanged,
        &FieldControl::leadingIconChanged,
        &FieldControl::trailingIconChanged,
        &FieldControl::prefixChanged,
        &FieldControl::suffixChanged,
        &FieldControl::supportingTextChanged
    };
    emit (this->*changed[slot])();
}

void FieldControl::configureSlot(Slot slot)
{
    auto *context = qmlContext(this);
    if (context && !context->isValid()) return;
    auto *host = m_slots[slot];
    if (auto *item = host->item()) {
        const bool icon = slot == LeadingIcon || slot == TrailingIcon;
        if (icon && !host->interactive()) {
            if (item->property("iconSize").isValid())
                item->setProperty("iconSize", metric("iconSize"));
            if (context && QQmlProperty::read(item, QStringLiteral("Accessible.name"), context).toString().isEmpty())
                QQmlProperty::write(item, QStringLiteral("Accessible.ignored"), true, context);
        } else if (host->isText()) {
            item->setProperty("verticalAlignment", int(Qt::AlignVCenter));
            item->setProperty("horizontalAlignment", int(Qt::AlignLeft));
            item->setProperty("wrapMode", int(slot == SupportingText ? QTextOption::WrapAtWordBoundaryOrAnywhere
                                                                    : QTextOption::NoWrap));
            if (context)
                QQmlProperty::write(item, QStringLiteral("Accessible.ignored"), true, context);
        }
        if (slot == SupportingText || slot == Placeholder || slot == Label)
            QQmlProperty(item, QStringLiteral("text")).connectNotifySignal(this, SLOT(syncAccessibility()));
        host->applyColor(m_palette[slot]);
    }
    syncAccessibility();
    layout();
}

void FieldControl::setReadOnly(bool value)
{
    if (m_readOnly == value) return;
    m_readOnly = value;
    syncEditor();
    syncAccessibility();
    emit readOnlyChanged();
}

void FieldControl::setKeyboardOptions(int value)
{
    if (m_hints == value) return;
    m_hints = value;
    syncEditor();
    emit keyboardOptionsChanged();
}

void FieldControl::setTextStyle(const QFont &style)
{
    m_customFont = true;
    if (m_font == style) return;
    m_font = style;
    syncEditor();
    layout();
    emit textStyleChanged();
}

void FieldControl::setLabelPosition(const QVariant &value)
{
    if (m_position.assign(this, button::value(value), &FieldControl::labelPositionChanged))
        emit labelPositionChanged();
}

void FieldControl::setLineLimits(const QVariant &value)
{
    if (m_limits.assign(this, button::value(value), &FieldControl::lineLimitsChanged))
        emit lineLimitsChanged();
}

void FieldControl::setShape(const QVariant &value)
{
    if (m_shape.assign(this, button::value(value), &FieldControl::shapeChanged))
        emit shapeChanged();
}

void FieldControl::setContentPadding(const QVariant &value)
{
    if (m_padding.assign(this, button::value(value), &FieldControl::contentPaddingChanged))
        emit contentPaddingChanged();
}

void FieldControl::setIsError(bool value)
{
    if (m_error == value) return;
    m_error = value;
    syncStyle();
    syncAccessibility();
    if (value && m_ready)
        QMetaObject::invokeMethod(this, &FieldControl::announce, Qt::QueuedConnection);
    emit isErrorChanged();
}

void FieldControl::setColors(TextFieldColors *value)
{
    if (m_colors == value) return;
    if (m_colors)
        disconnect(m_colors, nullptr, this, SLOT(syncStyle()));
    m_colors.set(this, value);
    if (value) {
        const auto *meta = value->metaObject();
        for (int i = QObject::staticMetaObject.propertyCount(); i < meta->propertyCount(); ++i) {
            const auto property = meta->property(i);
            if (property.hasNotifySignal())
                QQmlProperty(value, QString::fromLatin1(property.name())).connectNotifySignal(this, SLOT(syncStyle()));
        }
    }
    syncStyle();
    emit colorsChanged();
}

void FieldControl::syncTheme()
{
    if (!m_customFont) {
        const QFont next = fieldFont(m_spec->property("inputStyle").value<QObject *>());
        if (next != m_font) {
            m_font = next;
            emit textStyleChanged();
        }
    }
    m_small = fieldFont(m_spec->property("labelStyle").value<QObject *>());
    if (m_shape.followsTheme()) {
        const auto radius = metric("filledShape");
        const QVariant next = outlined() ? QVariant(metric("outlinedShape"))
            : QVariant(QVariantMap{{QStringLiteral("topStart"), radius}, {QStringLiteral("topEnd"), radius},
                                    {QStringLiteral("bottomStart"), 0}, {QStringLiteral("bottomEnd"), 0}});
        if (m_shape.update(next))
            emit shapeChanged();
    }
    if (m_padding.followsTheme()) {
        const auto h = metric("horizontalPadding"), v = metric(inside() ? "verticalPadding" : "inputPadding");
        const QVariantMap next{{QStringLiteral("start"), h}, {QStringLiteral("end"), h},
                               {QStringLiteral("top"), v}, {QStringLiteral("bottom"), v}};
        if (m_padding.update(next))
            emit contentPaddingChanged();
    }
    setImplicitWidth(metric("minWidth"));
    syncEditor();
    syncStyle();
}

void FieldControl::syncMirroring()
{
    auto *context = qmlContext(this);
    if (!context || !context->isValid()) return;
    const bool rtl = QQmlProperty::read(this, QStringLiteral("LayoutMirroring.enabled"), context).toBool();
    if (m_rtl == rtl) return;
    m_rtl = rtl;
    syncEditor();
    layout();
}

void FieldControl::syncEditor()
{
    m_editor->configure(m_font, single(), m_rtl, m_readOnly, m_hints, metric("cursorWidth"));
}

void FieldControl::setMotion(Motion index, qreal value, const char *token, bool animated)
{
    auto &animation = m_animations[index];
    if (!m_ready || !animated) {
        animation.stop();
        m_values[index] = value;
        return;
    }
    if (animation.state() != QAbstractAnimation::Stopped ? animation.endValue().toReal() == value
                                                        : m_values[index] == value)
        return;
    animate(animation, m_spec->property(token).value<QObject *>(), m_values[index], value);
}

void FieldControl::syncStyle()
{
    const bool nextFocus = isEnabled() && m_editor->hasActiveFocus();
    const bool nextEmpty = !m_editor->length() && !m_editor->composing();
    if (m_focused != nextFocus) {
        m_focused = nextFocus;
        emit focusedChanged();
    }
    if (m_empty != nextEmpty) {
        m_empty = nextEmpty;
        emit emptyChanged();
    }
    updateSource();
    const bool up = raised();
    setMotion(Caption, up, "spatialMotion", floating());
    setMotion(Affix, up, "effectsMotion");
    setMotion(Hint, up, up ? "placeholderMotion" : "effectsMotion");
    setMotion(Thickness, metric(focused() ? "focusedOutlineWidth" : "outlineWidth"), "spatialMotion");
    if (m_stateLayer) {
        m_stateLayer->setHovered(m_hovered && isEnabled() && !focused());
        m_stateLayer->setColor(m_spec->property(m_error ? "errorStateLayerColor" : "stateLayerColor").value<QColor>());
    }
    if (m_colors) {
        const QByteArray phase = !isEnabled() ? "disabled" : m_error ? "error" : focused() ? "focused" : "unfocused";
        constexpr const char *roles[] = {"Label", "Placeholder", "LeadingIcon", "TrailingIcon", "Prefix", "Suffix",
                                        "SupportingText", "Text", "Container", "Indicator"};
        Palette next;
        for (int i = 0; i < Cursor; ++i)
            next[i] = m_colors->property((phase + roles[i] + "Color").constData()).value<QColor>();
        next[Cursor] = m_colors->property(m_error ? "errorCursorColor" : "cursorColor").value<QColor>();
        if (isEnabled() && !focused() && m_hovered && (m_outlined || (!m_error && next[Indicator].alpha())))
            next[Indicator] = m_spec->property(m_error ? "errorHoverOutlineColor" : "hoverOutlineColor").value<QColor>();
        if (m_target != next) {
            m_from = m_palette;
            m_target = next;
            if (m_ready)
                animate(m_tint, m_spec->property("effectsMotion").value<QObject *>(), 0, 1);
            else
                applyColors(1);
        } else {
            applyColors(m_tint.state() == QAbstractAnimation::Running ? m_tint.currentValue().toReal() : 1);
        }
    }
    layout();
}

void FieldControl::applyColors(qreal t)
{
    if (!m_colors) return;
    const auto mix = [t](qreal a, qreal b) { return qBound<qreal>(0, a + (b - a) * t, 1); };
    for (int i = 0; i < PaintCount; ++i) {
        const auto &a = m_from[i], &b = m_target[i];
        m_palette[i] = t >= 1 || a == b ? b : QColor::fromRgbF(mix(a.redF(), b.redF()), mix(a.greenF(), b.greenF()),
                                                               mix(a.blueF(), b.blueF()), mix(a.alphaF(), b.alphaF()));
    }
    for (int i = 0; i < SlotCount; ++i)
        m_slots[i]->applyColor(m_palette[i]);
    m_fill->setColor(m_palette[Container]);
    m_border->setColor(m_palette[Indicator]);
    const auto selection = button::value(m_colors->property("textSelectionColors"));
    m_editor->setColors(m_palette[Text], m_palette[Cursor], button::field(selection, "backgroundColor").value<QColor>(),
                        m_spec->property("selectedTextColor").value<QColor>());
}

void FieldControl::syncAccessibility()
{
    auto *context = qmlContext(this);
    if (!m_complete || !context || !context->isValid()) return;
    const auto text = [this](Slot slot) {
        auto *item = m_slots[slot]->item();
        return item ? item->property("text").toString() : QString();
    };
    auto name = QQmlProperty::read(this, QStringLiteral("Accessible.name"), context).toString();
    if (name.isEmpty()) name = text(Label);
    if (name.isEmpty()) name = text(Placeholder);
    auto description = QQmlProperty::read(this, QStringLiteral("Accessible.description"), context).toString();
    if (description.isEmpty()) description = text(SupportingText);
    QQmlProperty::write(m_editor, QStringLiteral("Accessible.name"), name, context);
    QQmlProperty::write(m_editor, QStringLiteral("Accessible.description"), description, context);
    QQmlProperty::write(m_editor, QStringLiteral("Accessible.readOnly"), m_readOnly, context);
    QQmlProperty::write(m_editor, QStringLiteral("Accessible.editable"), !m_readOnly, context);
    QQmlProperty::write(m_slots[SupportingText], QStringLiteral("Accessible.ignored"), !isError() || !supportingText(), context);
    QQmlProperty::write(m_slots[SupportingText], QStringLiteral("Accessible.name"), description, context);
    if (description != m_description) {
        m_description = description;
        if (m_ready && isError())
            QMetaObject::invokeMethod(this, &FieldControl::announce, Qt::QueuedConnection);
    }
}

void FieldControl::announce()
{
    if (isVisible() && isEnabled() && isError() && !m_description.isEmpty()) {
        QAccessibleAnnouncementEvent event(m_slots[SupportingText], m_description);
        event.setPoliteness(QAccessible::AnnouncementPoliteness::Assertive);
        QAccessible::updateAccessibility(&event);
    }
}

void FieldControl::setInteractionSource(QObject *value)
{
    if (value == m_interaction) return;
    releaseSource();
    m_interaction.set(this, value);
    if (value) {
        m_interactionDestroyed = connect(value, &QObject::destroyed, this, &FieldControl::interactionSourceChanged);
        for (int i = 0; i < 3; ++i)
            m_oldSource[i] = value->property(sourceKeys[i]);
        updateSource();
    }
    emit interactionSourceChanged();
}

void FieldControl::releaseSource()
{
    disconnect(m_interactionDestroyed);
    for (int i = 0; m_interaction && i < 3; ++i)
        m_interaction->setProperty(sourceKeys[i], m_oldSource[i]);
    m_interaction.set(this, nullptr);
}

void FieldControl::updateSource()
{
    const bool values[] = {focused(), isEnabled() && m_pressed, isEnabled() && m_hovered};
    for (int i = 0; m_interaction && i < 3; ++i) {
        if (m_interaction->property(sourceKeys[i]).toBool() != values[i])
            m_interaction->setProperty(sourceKeys[i], values[i]);
    }
}

void FieldControl::setHovered(bool value)
{
    if (m_hovered == value) return;
    m_hovered = value;
    syncStyle();
}

void FieldControl::setPressed(bool value)
{
    m_pressed = value;
    updateSource();
}

void FieldControl::hoverEnterEvent(QHoverEvent *event) { hoverMoveEvent(event); }
void FieldControl::hoverLeaveEvent(QHoverEvent *) { setHovered(false); }
void FieldControl::hoverMoveEvent(QHoverEvent *event)
{
    setHovered(m_box->contains(m_box->mapFromItem(this, event->position())));
}

bool FieldControl::childMouseEventFilter(QQuickItem *, QEvent *event)
{
    if (event->type() == QEvent::MouseButtonPress || event->type() == QEvent::TouchBegin)
        setPressed(true);
    else if (event->type() == QEvent::MouseButtonRelease || event->type() == QEvent::UngrabMouse
             || event->type() == QEvent::TouchEnd || event->type() == QEvent::TouchCancel)
        setPressed(false);
    return false;
}

void FieldControl::mousePressEvent(QMouseEvent *event)
{
    if (!m_box->contains(m_box->mapFromItem(this, event->position()))) {
        event->ignore();
        return;
    }
    setPressed(true);
    m_editor->forceActiveFocus(Qt::MouseFocusReason);
    if (!m_readOnly)
        QGuiApplication::inputMethod()->show();
}

void FieldControl::mouseReleaseEvent(QMouseEvent *) { setPressed(false); }
void FieldControl::mouseUngrabEvent() { setPressed(false); }

void FieldControl::geometryChange(const QRectF &geometry, const QRectF &old)
{
    QQuickItem::geometryChange(geometry, old);
    if (geometry.width() != old.width())
        layout();
}

void FieldControl::layout()
{
    if (!m_complete || m_font.pixelSize() <= 0) return;
    if (m_inLayout) {
        m_pendingLayout = true;
        return;
    }
    QScopedValueRollback<bool> guard(m_inLayout, true);
    do {
        m_pendingLayout = false;
        layoutItems();
    } while (m_pendingLayout);
    emit layoutChanged();
}

} // namespace md3e
