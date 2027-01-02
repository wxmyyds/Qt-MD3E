#include "SearchBarInputField.h"

#include "SearchBarDefaults.h"
#include "../Badge/BarSurface.h"
#include "../RippleEffect/RippleEffect.h"
#include "../StateLayer/StateLayer.h"
#include "../TooltipBox/MessageItems.h"
#include "MaterialSymbol.h"

#include <QAccessible>
#include <QCursor>
#include <QGuiApplication>
#include <QInputMethod>
#include <QKeyEvent>
#include <QQmlContext>
#include <QScopedValueRollback>
#include <QStyleHints>
#include <QTextBoundaryFinder>

namespace md3e {
namespace {

constexpr const char *interactionKeys[] = {"hovered", "focused", "pressed"};

QFont searchFont()
{
    QFont result;
    if (auto *style = message::object("search.textStyle")) {
        const auto family = style->property("family").toString();
        if (!family.isEmpty())
            result.setFamily(family);
        result.setPixelSize(style->property("pixelSize").toInt());
        result.setWeight(QFont::Weight(style->property("weight").toInt()));
    }
    return result;
}

} // namespace

SearchBarInputField::SearchBarInputField(QQuickItem *parent)
    : QQuickItem(parent), m_layer(new StateLayer(this)), m_ripple(new RippleEffect(this)),
      m_focus(new message::Surface(this, QStringLiteral("searchFocus"))),
      m_editor(new FieldEditor(this)), m_cursor(new BarSurface(m_editor))
{
    // The search host restores focus to this item, not to an inner focus scope.
    // FieldEditor owns the single document, selection, undo stack and IME state.
    setFocusPolicy(Qt::TabFocus);
    setFlag(ItemAcceptsInputMethod);
    setAcceptedMouseButtons(Qt::LeftButton);
    setAcceptHoverEvents(true);
    setCursor(Qt::IBeamCursor);
    m_editor->setFocusPolicy(Qt::NoFocus);
    m_editor->setAcceptedMouseButtons(Qt::NoButton);
    m_editor->setClip(true);
    m_focus->setFill(Qt::transparent);
    m_cursor->setObjectName(QStringLiteral("searchCursor"));
    connect(&m_blink, &QTimer::timeout, this, [this] { m_cursor->setVisible(!m_cursor->isVisible()); });
    connect(QGuiApplication::styleHints(), &QStyleHints::cursorFlashTimeChanged, this, &SearchBarInputField::syncCursor);

    for (int i = 0; i < Count; ++i) {
        auto *slot = m_slots[i] = new ComponentSlot(this);
        connect(slot, &ComponentSlot::itemChanged, this, [this, i] { slotLoaded(Slot(i)); });
        connect(slot, &QQuickItem::implicitWidthChanged, this, &SearchBarInputField::layout);
        connect(slot, &QQuickItem::implicitHeightChanged, this, &SearchBarInputField::layout);
    }
    m_slots[Hint]->setClip(true);
    const auto showHint = [this] { m_slots[Hint]->setVisible(!length() && !inputMethodComposing()); };
    connect(m_editor, &FieldEditor::textChanged, this, showHint);
    connect(m_editor, &FieldEditor::textChanged, this, &SearchBarInputField::textChanged);
    connect(m_editor, &FieldEditor::preeditChanged, this, showHint);
    connect(m_editor, &FieldEditor::preeditChanged, this, &SearchBarInputField::preeditTextChanged);
    connect(m_editor, &FieldEditor::colorChanged, this, &SearchBarInputField::colorChanged);
    connect(m_editor, &FieldEditor::fontChanged, this, &SearchBarInputField::fontChanged);
    connect(m_editor, &FieldEditor::cursorChanged, this, [this] {
        syncCursor();
        emit cursorPositionChanged();
        updateInputMethod();
    });
    connect(m_editor, &FieldEditor::textEdited, this, [this] {
        if (m_model && m_model->property("text").toString() != text())
            m_model->setProperty("text", text());
        if (!expanded())
            expand();
        emit textEdited();
    });
    connect(m_editor, &FieldEditor::accepted, this, [this] {
        QPointer<SearchBarInputField> guard(this);
        emit search(text());
        if (guard && m_state && m_state->targetValue() == SearchBarState::Expanded)
            emit m_state->_focusResults();
        if (guard)
            emit accepted();
    });
    const auto availability = [this] {
        if (!isVisible() || !isEnabled()) {
            m_pressed = false;
            if (hasActiveFocus())
                setFocus(false);
            m_ripple->clear();
            setHover(false);
        }
        refresh();
    };
    connect(this, &QQuickItem::visibleChanged, this, availability);
    connect(this, &QQuickItem::enabledChanged, this, availability);
    connect(this, &QQuickItem::activeFocusChanged, this, &SearchBarInputField::refresh);
    connect(qGuiApp, &QGuiApplication::layoutDirectionChanged, this, &SearchBarInputField::refreshMirror);
    connect(Appearance::instance(), &Appearance::tokensChanged, this, &SearchBarInputField::refresh);
    m_rtl = QGuiApplication::isRightToLeft();
    auto *palette = SearchBarDefaults::inputFieldColors();
    palette->setParent(this);
    setColors(palette);
}

SearchBarInputField::~SearchBarInputField()
{
    disconnect(this, nullptr, this, nullptr);
    disconnect(m_editor, nullptr, this, nullptr);
    for (auto *slot : m_slots)
        disconnect(slot, nullptr, this, nullptr);
    if (m_hint)
        disconnect(m_hint, nullptr, this, nullptr);
    restoreInteraction();
}

void SearchBarInputField::componentComplete()
{
    QQuickItem::componentComplete();
    if (auto *context = qmlContext(this); context && context->isValid()) {
        QQmlProperty(this, QStringLiteral("LayoutMirroring.enabled"), context).connectNotifySignal(this, SLOT(refreshMirror()));
        QQmlProperty role(this, QStringLiteral("Accessible.role"), context);
        if (role.write(int(QAccessible::EditableText)))
            connect(role.object(), SIGNAL(pressAction()), this, SLOT(expand()));
        message::attached(this, "Accessible.focusable", true);
        message::attached(this, "Accessible.readOnly", m_readOnly);
        message::attached(this, "Accessible.editable", !m_readOnly);
    }
    refreshMirror();
    for (int i = 0; i < Count; ++i)
        m_slots[i]->setSource(m_sources[i]);
    refresh();
}

void SearchBarInputField::setTextFieldState(QObject *state)
{
    if (state == m_model)
        return;
    disconnect(m_modelDestroyed);
    if (m_model)
        disconnect(m_model, nullptr, this, SLOT(readModel()));
    m_model.set(this, state);
    m_editor->resetEditingSession();
    if (state) {
        QQmlProperty(state, QStringLiteral("text")).connectNotifySignal(this, SLOT(readModel()));
        m_modelDestroyed = connect(state, &QObject::destroyed, this, [this] {
            m_editor->resetEditingSession();
            readModel();
            emit textFieldStateChanged();
        });
    }
    readModel();
    emit textFieldStateChanged();
}

void SearchBarInputField::readModel()
{
    const auto value = m_model ? m_model->property("text").toString() : QString();
    if (value == text())
        return;
    setText(value);
    setCursorPosition(length());
}

void SearchBarInputField::setSearchBarState(SearchBarState *state)
{
    if (state == m_state)
        return;
    if (m_state)
        disconnect(m_state, nullptr, this, nullptr);
    m_state.set(this, state);
    if (state) {
        connect(state, &SearchBarState::_presentChanged, this, &SearchBarInputField::syncFeedback);
        connect(state, &QObject::destroyed, this, [this] {
            syncFeedback();
            emit searchBarStateChanged();
        });
    }
    syncFeedback();
    emit searchBarStateChanged();
}

void SearchBarInputField::setColors(TextFieldColors *colors)
{
    if (colors == m_colors)
        return;
    if (m_colors)
        disconnect(m_colors, nullptr, this, nullptr);
    m_colors.set(this, colors);
    if (colors) {
        message::observe(colors, this, "refresh()");
        connect(colors, &QObject::destroyed, this, &SearchBarInputField::colorsChanged);
    }
    refresh();
    emit colorsChanged();
}

void SearchBarInputField::setReadOnly(bool value)
{
    if (value == m_readOnly)
        return;
    m_readOnly = value;
    refresh();
    setFlag(ItemAcceptsInputMethod, !value);
    updateInputMethod(Qt::ImEnabled | Qt::ImReadOnly);
    message::attached(this, "Accessible.readOnly", value);
    message::attached(this, "Accessible.editable", !value);
    emit readOnlyChanged();
}

void SearchBarInputField::setInputMethodHints(Qt::InputMethodHints hints)
{
    if (m_hints == hints)
        return;
    m_hints = hints;
    refresh();
    updateInputMethod(Qt::ImHints);
    emit inputMethodHintsChanged();
}

void SearchBarInputField::setFont(const QFont &value)
{
    m_font = value;
    m_customFont = true;
    refresh();
}

void SearchBarInputField::resetFont()
{
    m_customFont = false;
    refresh();
}

void SearchBarInputField::setShape(qreal value)
{
    m_customShape = true;
    if (m_shape == value)
        return;
    m_shape = value;
    refresh();
    emit shapeChanged();
}

void SearchBarInputField::resetShape()
{
    m_customShape = false;
    refresh();
}

void SearchBarInputField::setSlot(Slot slot, QQmlComponent *component)
{
    if (m_sources[slot] == component)
        return;
    static constexpr void (SearchBarInputField::*changed[])() = {
        &SearchBarInputField::leadingIconChanged, &SearchBarInputField::prefixChanged,
        &SearchBarInputField::placeholderChanged, &SearchBarInputField::suffixChanged,
        &SearchBarInputField::trailingIconChanged};
    disconnect(m_destroyed[slot]);
    m_sources[slot] = component;
    if (component)
        m_destroyed[slot] = connect(component, &QObject::destroyed, this, changed[slot]);
    if (isComponentComplete())
        m_slots[slot]->setSource(component);
    emit (this->*changed[slot])();
}

void SearchBarInputField::slotLoaded(Slot slot)
{
    auto *item = m_slots[slot]->item();
    if (slot == Hint) {
        if (m_hint)
            disconnect(m_hint, nullptr, this, SLOT(updateName()));
        m_hint = item;
        if (item) {
            message::attached(item, "Accessible.ignored", true, this);
            QQmlProperty(item, QStringLiteral("text")).connectNotifySignal(this, SLOT(updateName()));
            if (message::isText(item) && item->property("elide").isValid())
                item->setProperty("elide", int(Qt::ElideRight));
        }
        updateName();
    } else if (slot == Leading || slot == Trailing) {
        const auto *icon = qobject_cast<MaterialSymbol *>(item);
        m_tint[slot] = icon && icon->color() == Qt::black;
    }
    refresh();
}

void SearchBarInputField::updateName()
{
    auto *context = qmlContext(this);
    if (!context || !context->isValid())
        return;
    QQmlProperty name(this, QStringLiteral("Accessible.name"), context);
    if (name.read().toString() != m_name)
        return; // Respect an explicitly supplied accessible name.
    const auto next = m_hint ? m_hint->property("text").toString() : QString();
    if (m_name != next) {
        m_name = next;
        name.write(next);
    }
}

void SearchBarInputField::refreshMirror()
{
    auto *context = qmlContext(this);
    if (context && !context->isValid())
        return;
    const bool rtl = context ? QQmlProperty::read(this, QStringLiteral("LayoutMirroring.enabled"), context).toBool()
                             : QGuiApplication::isRightToLeft();
    if (m_rtl == rtl)
        return;
    m_rtl = rtl;
    refresh();
}

void SearchBarInputField::refresh()
{
    const qreal h = message::metric("search.barHeight");
    if (!m_customShape && m_shape != h / 2) {
        m_shape = h / 2;
        emit shapeChanged();
    }
    setImplicitSize(message::metric("search.minWidth"), h);
    m_layer->setLayerRadius(m_shape);
    m_ripple->setShapeRadius(m_shape);
    const QColor input = message::ink("search.inputColor");
    m_layer->setColor(input);
    m_ripple->setColor(input);
    m_focus->setBorder(QVariantMap{{QStringLiteral("width"), message::metric("search.focusThickness")},
                                   {QStringLiteral("color"), message::ink("search.focusColor")}});
    const auto style = searchFont();
    m_editor->configure(m_customFont ? m_font.resolve(style) : style, true, m_rtl, m_readOnly, int(m_hints),
                        message::metric("textField.cursorWidth"));
    if (m_colors) {
        const auto pick = [this](QColor disabled, QColor focused, QColor unfocused) {
            return !isEnabled() ? disabled : hasActiveFocus() ? focused : unfocused;
        };
        const auto ink = pick(m_colors->disabledTextColor(), m_colors->focusedTextColor(), m_colors->unfocusedTextColor());
        m_cursor->setColor(m_colors->cursorColor());
        m_editor->setColors(ink, m_colors->cursorColor(), message::ink("search.selectionColor"),
                            message::ink("search.selectedTextColor"));
        const auto hint = pick(m_colors->disabledPlaceholderColor(), m_colors->focusedPlaceholderColor(),
                               m_colors->unfocusedPlaceholderColor());
        if (m_placeholder != hint) {
            m_placeholder = hint;
            emit placeholderTextColorChanged();
        }
        m_slots[Leading]->setContentColor(pick(m_colors->disabledLeadingIconColor(), m_colors->focusedLeadingIconColor(),
                                               m_colors->unfocusedLeadingIconColor()));
        m_slots[Trailing]->setContentColor(pick(m_colors->disabledTrailingIconColor(), m_colors->focusedTrailingIconColor(),
                                                m_colors->unfocusedTrailingIconColor()));
    }
    for (Slot slot : {Leading, Trailing}) {
        auto *host = m_slots[slot];
        if (m_tint[slot] && host->item())
            host->item()->setProperty("color", host->contentColor());
    }
    if (message::isText(m_hint) && m_hint->property("elide").isValid()) {
        m_hint->setProperty("color", m_placeholder);
        m_slots[Hint]->applyFont(font());
    }
    layout();
    syncFeedback();
}

void SearchBarInputField::geometryChange(const QRectF &geometry, const QRectF &oldGeometry)
{
    QQuickItem::geometryChange(geometry, oldGeometry);
    if (geometry.size() != oldGeometry.size())
        layout();
}

void SearchBarInputField::layout()
{
    if (m_inLayout)
        return;
    QScopedValueRollback<bool> guard(m_inLayout, true);
    m_layer->setSize(size());
    m_ripple->setSize(size());
    const auto outset = message::metric("search.focusOffset") + message::metric("search.focusThickness");
    m_focus->setPosition({-outset, -outset});
    m_focus->setSize({width() + 2 * outset, height() + 2 * outset});
    m_focus->setRadius(m_shape + outset);

    const auto action = message::metric("search.actionSize"), gap = message::metric("search.actionPadding");
    const auto inset = message::metric("search.textPadding");
    const auto place = [this](Slot slot, qreal margin, bool end) {
        auto *host = m_slots[slot];
        host->setPosition({m_rtl != end ? width() - margin - host->width() : margin, (height() - host->height()) / 2});
    };
    for (Slot slot : {Leading, Trailing}) {
        m_slots[slot]->fit({m_sources[slot] ? action : 0, action});
        place(slot, gap, slot == Trailing);
    }
    const auto start = m_slots[Leading]->width() ? action + 2 * gap : inset;
    const auto end = m_slots[Trailing]->width() ? action + 2 * gap : inset;
    place(Before, start, false);
    place(After, end, true);
    const auto before = start + m_slots[Before]->width(), after = end + m_slots[After]->width();
    const auto left = m_rtl ? after : before, right = m_rtl ? before : after;
    const bool changed = m_left != left || m_right != right;
    m_left = left;
    m_right = right;
    const auto span = qMax<qreal>(0, width() - left - right);
    m_slots[Hint]->setWidth(span);
    if (m_hint)
        m_hint->setWidth(span);
    place(Hint, before, false);
    m_editor->setX(left);
    m_editor->setSize({span, height()});
    if (changed) {
        emit paddingChanged();
        emit cursorPositionChanged();
        updateInputMethod();
    }
}

void SearchBarInputField::setInteractionSource(QObject *source)
{
    if (source == m_interaction)
        return;
    restoreInteraction();
    disconnect(m_interactionDestroyed);
    m_interaction.set(this, source);
    if (source) {
        m_interactionDestroyed = connect(source, &QObject::destroyed, this, [this] {
            m_claimed = false;
            emit interactionSourceChanged();
        });
    }
    syncInteraction();
    emit interactionSourceChanged();
}

void SearchBarInputField::restoreInteraction()
{
    if (!m_claimed)
        return;
    m_claimed = false;
    for (int i = 0; m_interaction && i < 3; ++i)
        m_interaction->setProperty(interactionKeys[i], m_previous[i]);
}

void SearchBarInputField::syncInteraction()
{
    // The collapsed and expanded editors may share one interaction object.
    // Only the visible editor should publish values into it.
    if (!m_interaction || !isComponentComplete() || !isVisible()) {
        restoreInteraction();
        return;
    }
    if (!m_claimed) {
        for (int i = 0; i < 3; ++i)
            m_previous[i] = m_interaction->property(interactionKeys[i]);
        m_claimed = true;
    }
    const bool values[] = {isEnabled() && m_hover, isEnabled() && hasActiveFocus(), isEnabled() && m_pressed};
    for (int i = 0; m_interaction && i < 3; ++i) {
        if (m_interaction->property(interactionKeys[i]).toBool() != values[i])
            m_interaction->setProperty(interactionKeys[i], values[i]);
    }
}

void SearchBarInputField::syncFeedback()
{
    const bool keyboard = m_reason == Qt::TabFocusReason || m_reason == Qt::BacktabFocusReason
        || m_reason == Qt::ShortcutFocusReason;
    m_focus->setVisible(isEnabled() && hasActiveFocus() && keyboard);
    m_layer->setHovered(isEnabled() && m_hover && !expanded());
    syncCursor();
    syncInteraction();
}

void SearchBarInputField::syncCursor()
{
    const auto rect = m_editor->cursorRectangle();
    m_cursor->setPosition(rect.topLeft());
    m_cursor->setSize(rect.size());
    const bool show = isEnabled() && isVisible() && hasActiveFocus() && expanded() && !m_readOnly
        && !(inputMethodComposing() && m_hidePreeditCursor);
    m_cursor->setOpacity(show ? 1 : 0);
    m_cursor->setVisible(show);
    const int period = QGuiApplication::styleHints()->cursorFlashTime();
    if (show && period > 1)
        m_blink.start(period / 2);
    else
        m_blink.stop();
}

void SearchBarInputField::expand()
{
    if (isEnabled() && m_state)
        m_state->animateToExpanded();
}

bool SearchBarInputField::event(QEvent *event)
{
    if (event->type() == QEvent::ShortcutOverride) {
        QCoreApplication::sendEvent(m_editor, event);
        if (event->isAccepted())
            return true;
    }
    return QQuickItem::event(event);
}

void SearchBarInputField::keyPressEvent(QKeyEvent *event)
{
    if (!inputMethodComposing()) {
        const int key = event->key();
        if (!expanded() && (key == Qt::Key_Space || key == Qt::Key_Return || key == Qt::Key_Enter || key == Qt::Key_Down)) {
            event->accept();
            expand();
            return;
        }
        if (expanded() && key == Qt::Key_Down) {
            event->accept();
            emit m_state->_focusResults();
            return;
        }
    }
    QCoreApplication::sendEvent(m_editor, event);
}

void SearchBarInputField::inputMethodEvent(QInputMethodEvent *event)
{
    m_hidePreeditCursor = false;
    for (const auto &attribute : event->attributes()) {
        if (attribute.type == QInputMethodEvent::Cursor)
            m_hidePreeditCursor = !attribute.length;
    }
    QCoreApplication::sendEvent(m_editor, event);
}

QVariant SearchBarInputField::inputMethodQuery(Qt::InputMethodQuery query) const
{
    const auto value = m_editor->inputMethodQuery(query);
    if (query == Qt::ImCursorRectangle || query == Qt::ImAnchorRectangle || query == Qt::ImInputItemClipRectangle)
        return value.toRectF().translated(m_editor->position());
    return value;
}

void SearchBarInputField::setReason(Qt::FocusReason reason)
{
    if (m_reason == reason)
        return;
    m_reason = reason;
    syncFeedback();
    emit focusReasonChanged();
}

void SearchBarInputField::focusInEvent(QFocusEvent *event)
{
    QQuickItem::focusInEvent(event);
    setReason(event->reason());
}

void SearchBarInputField::focusOutEvent(QFocusEvent *event)
{
    QCoreApplication::sendEvent(m_editor, event);
    QQuickItem::focusOutEvent(event);
    setReason(event->reason());
}

void SearchBarInputField::mousePressEvent(QMouseEvent *event)
{
    event->accept();
    m_pressed = true;
    if (expanded()) {
        forceActiveFocus(Qt::MouseFocusReason);
        setReason(Qt::MouseFocusReason);
        const auto p = event->position();
        const int pos = positionAt(p.x(), p.y());
        m_anchor = event->modifiers().testFlag(Qt::ShiftModifier) ? inputMethodQuery(Qt::ImAnchorPosition).toInt() : pos;
        select(m_anchor, pos);
        if (!m_readOnly)
            QGuiApplication::inputMethod()->show();
    } else {
        m_ripple->startAt(event->position().x(), event->position().y());
    }
    syncInteraction();
}

void SearchBarInputField::mouseMoveEvent(QMouseEvent *event)
{
    if (m_pressed && expanded())
        select(m_anchor, positionAt(event->position().x(), event->position().y()));
}

void SearchBarInputField::mouseDoubleClickEvent(QMouseEvent *event)
{
    mousePressEvent(event);
    if (!expanded() || !length())
        return;
    QTextBoundaryFinder words(QTextBoundaryFinder::Word, text());
    words.setPosition(qMin(cursorPosition(), length() - 1));
    if (!words.isAtBoundary())
        words.toPreviousBoundary();
    m_anchor = words.position();
    select(m_anchor, words.toNextBoundary());
}

void SearchBarInputField::mouseReleaseEvent(QMouseEvent *event)
{
    const bool activate = m_pressed && !expanded() && contains(event->position());
    mouseUngrabEvent();
    if (activate)
        expand();
}

void SearchBarInputField::mouseUngrabEvent()
{
    m_pressed = false;
    m_ripple->finish();
    syncInteraction();
}

void SearchBarInputField::setHover(bool hover)
{
    if (m_hover == hover)
        return;
    m_hover = hover;
    m_layer->setHovered(m_hover && !expanded());
    syncInteraction();
    emit hoveredChanged();
}

void SearchBarInputField::hoverEnterEvent(QHoverEvent *) { setHover(isEnabled()); }
void SearchBarInputField::hoverLeaveEvent(QHoverEvent *) { setHover(false); }

} // namespace md3e
