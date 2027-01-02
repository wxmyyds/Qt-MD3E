#include "Snackbar.h"

#include "../Button/SurfaceShadow.h"
#include "Appearance.h"
#include "SnackbarText.h"

#include <QGuiApplication>
#include <QMouseEvent>
#include <QPainter>
#include <QQmlContext>
#include <QQmlEngine>
#include <QQmlInfo>
#include <QQmlProperty>
#include <QScopedValueRollback>

namespace md3e {

class SnackbarSurface final : public QQuickPaintedItem {
    Q_OBJECT
    Q_PROPERTY(qreal radius READ radius NOTIFY radiusChanged)
    Q_PROPERTY(QColor color READ color NOTIFY colorChanged)
    Q_PROPERTY(qreal shadowElevation READ shadowElevation NOTIFY shadowElevationChanged)

  public:
    explicit SnackbarSurface(Snackbar *bar) : QQuickPaintedItem(bar), m_bar(bar), m_shadow(new SurfaceShadow(this))
    {
        setObjectName(QStringLiteral("snackbarSurface"));
        setAcceptedMouseButtons(Qt::LeftButton);
        setAntialiasing(true);
        connect(bar, &Snackbar::shapeChanged, this, [this] {
            m_shadow->setCorners({radius(), radius(), radius(), radius()});
            update();
            emit radiusChanged();
        });
        connect(bar, &Snackbar::containerColorChanged, this, [this] {
            update();
            emit colorChanged();
        });
        connect(m_shadow, &SurfaceShadow::targetElevationChanged, this, &SnackbarSurface::shadowElevationChanged);
    }

    qreal radius() const { return m_bar->shape(); }
    QColor color() const { return m_bar->containerColor(); }
    qreal shadowElevation() const { return m_shadow->targetElevation(); }

    void updateShadow()
    {
        m_shadow->setTint(Appearance::token("snackbar.shadowColor").value<QColor>());
        m_shadow->setTargetElevation(Appearance::token("snackbar.elevation").toReal());
    }

    void paint(QPainter *painter) override
    {
        painter->setRenderHint(QPainter::Antialiasing);
        painter->setPen(Qt::NoPen);
        painter->setBrush(color());
        painter->drawRoundedRect(boundingRect(), radius(), radius());
    }

  signals:
    void radiusChanged();
    void colorChanged();
    void shadowElevationChanged();

  protected:
    void mousePressEvent(QMouseEvent *event) override { event->accept(); }

  private:
    Snackbar *const m_bar;
    SurfaceShadow *const m_shadow;
};

class SnackbarSlot final : public QQuickItem {
    Q_OBJECT
    Q_PROPERTY(QColor contentColor READ contentColor NOTIFY contentColorChanged)

  public:
    using QQuickItem::QQuickItem;

    QColor contentColor() const { return m_color; }
    void setContentColor(const QColor &color)
    {
        if (m_color == color)
            return;
        m_color = color;
        emit contentColorChanged();
    }

    QPointer<QQuickItem> item;
    QPointer<QQmlComponent> loaded;
    QColor buttonColor;
    bool automatic = false;

  signals:
    void contentColorChanged();

  private:
    QColor m_color;
};

static QFont snackbarFont(const QObject *style)
{
    QFont font;
    const auto family = style->property("family").toString();
    if (!family.isEmpty())
        font.setFamily(family);
    font.setPixelSize(style->property("pixelSize").toInt());
    font.setWeight(QFont::Weight(style->property("weight").toInt()));
    font.setLetterSpacing(QFont::AbsoluteSpacing, style->property("letterSpacing").toReal());
    return font;
}

Snackbar::Snackbar(QQuickItem *parent)
    : QQuickItem(parent), m_surface(new SnackbarSurface(this)),
      m_slots{new SnackbarSlot(m_surface), new SnackbarSlot(m_surface), new SnackbarSlot(m_surface)}
{
    connect(Appearance::instance(), &Appearance::tokensChanged, this, &Snackbar::refreshAppearance);
    connect(qGuiApp, &QGuiApplication::layoutDirectionChanged, this, &Snackbar::updateMirroring);
    m_mirrored = QGuiApplication::isRightToLeft();
    refreshAppearance();
}

void Snackbar::componentComplete()
{
    QQuickItem::componentComplete();
    ensureMirroring();
    syncContent();
}

void Snackbar::ensureMirroring()
{
    if (m_mirroringConnected || !qmlContext(this) || !qmlContext(this)->isValid())
        return;
    QQmlProperty mirrored(this, QStringLiteral("LayoutMirroring.enabled"), qmlContext(this));
    m_mirroringConnected = mirrored.connectNotifySignal(this, SLOT(updateMirroring()));
    updateMirroring();
}

void Snackbar::updateMirroring()
{
    const bool mirrored = m_mirroringConnected && qmlContext(this) && qmlContext(this)->isValid()
        ? QQmlProperty::read(this, QStringLiteral("LayoutMirroring.enabled"), qmlContext(this)).toBool()
        : QGuiApplication::isRightToLeft();
    if (m_mirrored == mirrored)
        return;
    m_mirrored = mirrored;
    styleMessage();
    layout();
}

void Snackbar::setSnackbarData(SnackbarData *data)
{
    if (m_data == data)
        return;
    if (m_data)
        disconnect(m_data, nullptr, this, nullptr);
    m_data = data;
    if (data) {
        connect(data, &SnackbarData::visualsChanged, this, &Snackbar::bindVisuals);
        connect(data, &QObject::destroyed, this, [this] {
            bindVisuals();
            emit snackbarDataChanged();
        });
    }
    bindVisuals();
    emit snackbarDataChanged();
}

void Snackbar::bindVisuals()
{
    if (m_visuals)
        disconnect(m_visuals, nullptr, this, nullptr);
    m_visuals = m_data ? m_data->visuals() : nullptr;
    if (m_visuals) {
        connect(m_visuals, &SnackbarVisuals::messageChanged, this, &Snackbar::syncContent);
        connect(m_visuals, &SnackbarVisuals::actionLabelChanged, this, &Snackbar::syncContent);
        connect(m_visuals, &SnackbarVisuals::withDismissActionChanged, this, &Snackbar::syncContent);
    }
    syncContent();
}

void Snackbar::setComponent(Slot slot, QQmlComponent *component)
{
    if (m_components[slot] == component)
        return;
    static constexpr std::array changed{&Snackbar::contentChanged, &Snackbar::actionChanged, &Snackbar::dismissActionChanged};
    auto *holder = m_slots[slot];
    if (m_components[slot])
        disconnect(m_components[slot], nullptr, holder, nullptr);
    m_components[slot] = component;
    if (component) {
        connect(component, &QQmlComponent::statusChanged, holder, [this] { syncContent(); });
        connect(component, &QObject::destroyed, holder, [this, slot] {
            syncContent();
            emit (this->*changed[slot])();
        });
    }
    syncContent();
    emit (this->*changed[slot])();
}

void Snackbar::setActionOnNewLine(bool value)
{
    if (m_actionOnNewLine == value)
        return;
    m_actionOnNewLine = value;
    layout();
    emit actionOnNewLineChanged();
}

void Snackbar::setShape(qreal value)
{
    m_explicitShape = true;
    updateShape(value);
}

void Snackbar::updateShape(qreal value)
{
    if (m_shape == value)
        return;
    m_shape = value;
    emit shapeChanged();
}

void Snackbar::setColor(Color role, const QColor &color)
{
    m_explicitColors[role] = true;
    updateColor(role, color);
}

void Snackbar::updateColor(Color role, const QColor &color)
{
    if (m_colors[role] == color)
        return;
    m_colors[role] = color;
    if (role == Content) {
        m_slots[Body]->setContentColor(color);
        styleMessage();
    } else if (role != Container) {
        m_slots[Action]->setContentColor(actionContentColor());
        m_slots[Dismiss]->setContentColor(dismissActionContentColor());
        styleButtons();
    }
    static constexpr std::array changed{&Snackbar::containerColorChanged, &Snackbar::contentColorChanged,
                                        &Snackbar::actionColorChanged, &Snackbar::actionContentColorChanged,
                                        &Snackbar::dismissActionContentColorChanged};
    emit (this->*changed[role])();
}

void Snackbar::refreshAppearance()
{
    static constexpr std::array paths{"snackbar.containerColor", "snackbar.contentColor", "snackbar.actionColor",
                                      "snackbar.actionColor", "snackbar.dismissActionContentColor"};
    m_padding = Appearance::token("snackbar.padding").toReal();
    m_actionPadding = Appearance::token("snackbar.actionPadding").toReal();
    m_actionBottom = Appearance::token("snackbar.actionBottom").toReal();
    m_lineHeight = Appearance::token("snackbar.lineHeight").toReal();
    m_singleLineHeight = Appearance::token("snackbar.singleLineHeight").toReal();
    m_twoLineHeight = Appearance::token("snackbar.twoLineHeight").toReal();
    setImplicitWidth(Appearance::token("snackbar.maximumWidth").toReal());
    if (!m_explicitShape)
        updateShape(Appearance::token("snackbar.shape").toReal());
    for (int role = 0; role < ColorCount; ++role) {
        if (!m_explicitColors[role])
            updateColor(Color(role), Appearance::token(paths[role]).value<QColor>());
    }
    m_surface->updateShadow();
    styleMessage();
    styleButtons();
    layout();
}

void Snackbar::syncContent()
{
    if (!isComponentComplete() || m_syncing)
        return;
    ensureMirroring();
    {
        QScopedValueRollback guard(m_syncing, true);
        for (auto slot : {Body, Action, Dismiss})
            updateSlot(slot);
        styleMessage();
        styleButtons();
    }
    layout();
}

void Snackbar::updateSlot(Slot slot)
{
    auto *holder = m_slots[slot];
    const bool automatic = !m_visuals.isNull();
    const bool wanted = automatic ? (slot == Body || (slot == Action ? m_visuals->hasAction() : m_visuals->withDismissAction()))
                                  : (m_components[slot] && m_components[slot]->isReady());
    if (holder->item && wanted && holder->automatic == automatic
        && (automatic || holder->loaded == m_components[slot]))
        return;
    if (holder->item) {
        disconnect(holder->item, nullptr, this, nullptr);
        holder->item->setVisible(false);
        holder->item->deleteLater();
        holder->item = nullptr;
    }
    if (slot == Action)
        m_actionText = nullptr;
    if (slot == Dismiss) {
        m_tooltipText = nullptr;
        m_dismissButton = nullptr;
        m_dismissIcon = nullptr;
    }
    holder->automatic = automatic;
    holder->loaded = automatic ? nullptr : m_components[slot].data();
    holder->buttonColor = {};
    if (!wanted)
        return;
    auto *item = createSlotItem(slot);
    if (!item)
        return;
    holder->item = item;
    connect(item, &QQuickItem::widthChanged, this, &Snackbar::layout);
    connect(item, &QQuickItem::heightChanged, this, &Snackbar::layout);
    connect(item, &QQuickItem::implicitHeightChanged, this, &Snackbar::layout);
    if (slot == Body)
        QQmlProperty(item, QStringLiteral("lineCount")).connectNotifySignal(this, SLOT(layout()));
}

QQuickItem *Snackbar::createSlotItem(Slot slot)
{
    auto *holder = m_slots[slot];
    if (holder->automatic) {
        if (slot == Action)
            return createAction(holder);
        if (slot == Dismiss)
            return createDismiss(holder);
        auto *message = new SnackbarText(true, holder);
        message->setObjectName(QStringLiteral("snackbarMessage"));
        return message;
    }
    auto *component = holder->loaded.data();
    auto *context = component->creationContext();
    QPointer<QObject> object = component->beginCreate(context ? context : component->engine()->rootContext());
    if (!object)
        return nullptr;
    auto *item = qobject_cast<QQuickItem *>(object.data());
    if (item) {
        item->setParent(holder);
        item->setParentItem(holder);
    }
    component->completeCreate();
    if (!object)
        return nullptr;
    if (!item || component->isError()) {
        qmlWarning(this) << "Snackbar content must produce an Item: " << component->errorString();
        object->deleteLater();
        return nullptr;
    }
    return item;
}

void Snackbar::setAccessible(QQuickItem *item, QAccessible::Role role, const QString &name)
{
    if (auto *context = qmlContext(this); context && context->isValid()) {
        QQmlProperty::write(item, QStringLiteral("Accessible.role"), int(role), context);
        QQmlProperty::write(item, QStringLiteral("Accessible.name"), name, context);
    }
}

void Snackbar::styleMessage()
{
    auto *item = m_slots[Body]->item.data();
    if (!item)
        return;
    const auto *style = Appearance::token("snackbar.supportingText").value<QObject *>();
    if (auto *message = qobject_cast<SnackbarText *>(item)) {
        if (!m_visuals)
            return;
        message->setTypography(snackbarFont(style), m_lineHeight);
        message->setColor(contentColor());
        message->setMirrored(m_mirrored);
        message->setText(m_visuals->message());
        setAccessible(message, QAccessible::StaticText, message->text());
    } else if (item->property("lineHeightMode").isValid() && item->property("text").isValid()) {
        m_textStyle.apply(item, snackbarFont(style));
        item->setProperty("color", contentColor());
        item->setProperty("verticalAlignment", int(Qt::AlignVCenter));
        item->setProperty("horizontalAlignment", int(Qt::AlignLeft));
        item->setProperty("lineHeightMode", QStringLiteral("FixedHeight"));
        item->setProperty("lineHeight", m_lineHeight);
        item->setProperty("wrapMode", QStringLiteral("Wrap"));
    }
}

void Snackbar::styleButtons()
{
    auto *action = m_slots[Action]->item.data();
    const QColor actionInk = m_slots[Action]->automatic ? actionColor() : actionContentColor();
    if (action && m_slots[Action]->buttonColor != actionInk) {
        m_slots[Action]->buttonColor = actionInk;
        applyButtonColor(action, Action, actionInk);
    }
    if (action && m_actionText && m_visuals) {
        const auto *style = Appearance::token("snackbar.actionLabel").value<QObject *>();
        m_actionText->setTypography(snackbarFont(style), style->property("lineHeight").toReal());
        m_actionText->setText(m_visuals->actionLabel().toString());
        m_actionText->setColor(action->property("_resolvedContentColor").value<QColor>());
        setAccessible(action, QAccessible::Button, m_actionText->text());
    }
    auto *close = m_dismissButton ? m_dismissButton.data() : m_slots[Dismiss]->item.data();
    if (close && m_slots[Dismiss]->buttonColor != dismissActionContentColor()) {
        m_slots[Dismiss]->buttonColor = dismissActionContentColor();
        applyButtonColor(close, Dismiss, dismissActionContentColor());
    }
    if (m_dismissIcon)
        m_dismissIcon->setProperty("iconSize", Appearance::token("snackbar.iconSize"));
    if (m_tooltipText) {
        const auto *style = Appearance::token("tooltip.typography").value<QObject *>();
        m_tooltipText->setTypography(snackbarFont(style), style->property("lineHeight").toReal());
    }
}

void Snackbar::geometryChange(const QRectF &geometry, const QRectF &previous)
{
    QQuickItem::geometryChange(geometry, previous);
    if (geometry.size() != previous.size())
        layout();
}

void Snackbar::layout()
{
    if (m_inLayout || m_syncing)
        return;
    QScopedValueRollback guard(m_inLayout, true);
    auto *body = m_slots[Body];
    auto *action = m_slots[Action];
    auto *close = m_slots[Dismiss];
    for (auto *button : {action, close})
        button->setSize(button->item ? button->item->size() : QSizeF(0, 0));

    const qreal w = qMin(width(), implicitWidth());
    const bool stack = action->item && m_actionOnNewLine;
    const qreal end = close->item ? 0 : action->item ? m_actionPadding : m_padding;
    const qreal buttons = action->width() + close->width();
    const qreal trailing = stack ? m_padding : end + buttons + (buttons ? m_actionPadding : 0);
    const qreal textWidth = qMax<qreal>(0, w - m_padding - trailing);
    body->setWidth(textWidth);
    qreal textHeight = 0;
    if (auto *item = body->item.data()) {
        item->setWidth(textWidth);
        if (item->property("lineCount").isValid() && item->property("text").isValid()) {
            textHeight = item->property("lineCount").toInt() * m_lineHeight;
            item->setHeight(textHeight);
        } else {
            textHeight = item->height();
        }
    }
    body->setHeight(textHeight);
    const qreal row = qMax(action->height(), close->height());
    const qreal textBlock = qMax(qMax(m_singleLineHeight, textHeight > m_lineHeight ? m_twoLineHeight : 0),
                                 textHeight + m_singleLineHeight - m_lineHeight);
    setImplicitHeight(stack ? textBlock + row + m_actionBottom : qMax(textBlock, row));
    m_surface->setSize({w, height()});
    m_surface->setX((width() - w) / 2);
    body->setPosition({m_mirrored ? w - m_padding - textWidth : m_padding,
                       ((stack ? textBlock : height()) - textHeight) / 2});
    const qreal rowCenter = stack ? textBlock + row / 2 : height() / 2;
    action->setPosition({m_mirrored ? end + close->width() : w - end - buttons, rowCenter - action->height() / 2});
    close->setPosition({m_mirrored ? 0 : w - close->width(), rowCenter - close->height() / 2});
}

} // namespace md3e

#include "Snackbar.moc"
