#include "TabButton.h"
#include "../Badge/ComponentSlot.h"
#include "../Button/ButtonStyle.h"
#include "../Button/ButtonSurface.h"
#include "../Checkbox/InkDrawing.h"
#include "../PrimaryTabRow/TabStrip.h"
#include "../TooltipBox/MessageItems.h"
#include <QKeyEvent>
#include <QQmlContext>
#include <QScopedValueRollback>

namespace md3e {

class TabButton::Input final : public ButtonInput {
  public:
    explicit Input(TabButton *owner) : ButtonInput(owner)
    {
        setObjectName(QStringLiteral("tabInput"));
        setFocus(true);
        setAccessibleRole(QAccessible::PageTab);
        background()->setObjectName(QStringLiteral("tab"));
        background()->setTokens(nullptr);
        background()->setAnimateSurface(false);
        background()->setTargetShape(0);
    }
    using ButtonInput::classBegin;
    using ButtonInput::componentComplete;
    using ButtonInput::setAccessibleName;
};

TabButton::TabButton(bool leading, QQuickItem *parent)
    : QQuickItem(parent), m_input(new Input(this)), m_view(new QQuickItem(m_input)),
      m_label(new ComponentSlot(m_view)), m_symbol(new ComponentSlot(m_view)), m_body(new ComponentSlot(m_view)),
      m_focus(new InkRect(this, QStringLiteral("tabFocus"))), m_leading(leading)
{
    setFlag(ItemIsFocusScope);
    m_view->setClip(true);
    m_label->setObjectName(QStringLiteral("tabLabel"));
    m_symbol->setObjectName(QStringLiteral("tabIcon"));
    for (auto *slot : {m_label, m_symbol, m_body}) {
        connect(slot, &ComponentSlot::itemChanged, this, &TabButton::refresh);
        connect(slot, &QQuickItem::implicitWidthChanged, this, &TabButton::refresh);
        connect(slot, &QQuickItem::implicitHeightChanged, this, &TabButton::refresh);
    }
    connect(m_label, &ComponentSlot::itemChanged, this, [this] {
        if (auto *label = m_label->item())
            QQmlProperty(label, QStringLiteral("text")).connectNotifySignal(this, SLOT(describe()));
    });
    connect(m_input, &ButtonInput::interactionSourceChanged, this, &TabButton::interactionSourceChanged);
    connect(m_input, &ButtonInput::clicked, this, [this] { button::invoke(this, m_click); });
    connect(m_input, &ButtonInput::mirroredChanged, this, &TabButton::refresh);
    connect(m_input, &ButtonInput::visualFocusChanged, this, [this] {
        m_focus->setVisible(keyboardFocus());
        if (keyboardFocus() && m_strip) m_strip->revealFocus(this);
    });
    connect(this, &QQuickItem::enabledChanged, this, &TabButton::refresh);
    connect(Appearance::instance(), &Appearance::tokensChanged, this, &TabButton::refresh);
    connect(&m_motion, &QVariantAnimation::valueChanged, this, [this](const QVariant &value) {
        m_color = value.value<QColor>();
        applyInk();
    });
    connect(&m_motion, &QVariantAnimation::finished, this, [this] { m_color = m_target; applyInk(); });
    refresh();
    m_ready = true;
}

TabButton::~TabButton()
{
    disconnect(m_input, nullptr, this, nullptr);
    for (auto *slot : {m_label, m_symbol, m_body}) disconnect(slot, nullptr, this, nullptr);
}

void TabButton::classBegin()
{
    QQuickItem::classBegin();
    m_input->classBegin();
    m_ready = false;
}

void TabButton::componentComplete()
{
    QQuickItem::componentComplete();
    if (auto *context = qmlContext(this); context && context->isValid()) {
        QQmlEngine::setContextForObject(m_input, context);
        message::attached(this, "Accessible.ignored", true);
        message::attached(this, "LayoutMirroring.childrenInherit", true);
        for (auto key : {"Accessible.name", "Accessible.description"})
            QQmlProperty(this, QString::fromLatin1(key), context).connectNotifySignal(this, SLOT(describe()));
    }
    m_input->componentComplete();
    refresh();
    m_ready = true;
}

void TabButton::describe()
{
    auto *context = qmlContext(this);
    if (!context || !context->isValid()) return;
    auto name = QQmlProperty::read(this, QStringLiteral("Accessible.name"), context).toString();
    if (name.isEmpty() && m_label->item()) name = m_label->item()->property("text").toString();
    m_input->setAccessibleName(name);
    message::attached(m_input, "Accessible.description", QQmlProperty::read(this, QStringLiteral("Accessible.description"), context), this);
    message::attached(m_input, "Accessible.selectable", true, this);
    message::attached(m_input, "Accessible.selected", selected(), this);
}

void TabButton::setStrip(TabStrip *strip)
{
    if (m_strip == strip) return;
    if (m_strip) disconnect(m_strip, nullptr, this, nullptr);
    m_strip = strip;
    if (strip) connect(strip, &TabStrip::contentColorChanged, this, &TabButton::refresh);
    refresh();
}

QObject *TabButton::interactionSource() const { return m_input->interactionSource(); }
void TabButton::setInteractionSource(QObject *value) { m_input->setInteractionSource(value); }
bool TabButton::keyboardFocus() const { return m_input->visualFocus(); }
void TabButton::focusTab(Qt::FocusReason reason) { m_input->forceActiveFocus(reason); }

void TabButton::setSelected(bool value)
{
    if (m_selected == value) return;
    m_selected = value;
    refresh();
    emit selectedChanged();
}

void TabButton::setOnClick(QJSValue value)
{
    if (m_click.strictlyEquals(value)) return;
    m_click = value;
    emit onClickChanged();
}

void TabButton::setSelectedContentColor(QColor value)
{
    if (!m_selectedColor.assign(value)) return;
    refresh();
    emit selectedContentColorChanged();
}

void TabButton::setUnselectedContentColor(QColor value)
{
    if (!m_unselectedColor.assign(value)) return;
    refresh();
    emit unselectedContentColorChanged();
}

void TabButton::setText(QQmlComponent *value)
{
    if (m_text == value) return;
    m_text.set(this, value);
    refresh();
    emit textChanged();
}

void TabButton::setIcon(QQmlComponent *value)
{
    if (m_icon == value) return;
    m_icon.set(this, value);
    refresh();
    emit iconChanged();
}

void TabButton::setContent(QQmlComponent *value)
{
    if (m_custom == value) return;
    m_custom.set(this, value);
    refresh();
    emit contentChanged();
}

void TabButton::keyPressEvent(QKeyEvent *event)
{
    const auto key = event->key();
    if (m_strip && (key == Qt::Key_Left || key == Qt::Key_Right || key == Qt::Key_Home || key == Qt::Key_End)) {
        event->accept();
        m_strip->navigate(this, key);
    } else {
        QQuickItem::keyPressEvent(event);
    }
}

void TabButton::geometryChange(const QRectF &now, const QRectF &old)
{
    QQuickItem::geometryChange(now, old);
    if (now.size() != old.size()) refresh();
}

qreal TabButton::measure(qreal available) const
{
    if (content()) return qMin(available, m_natural);
    const qreal inner = qMax(icon() ? message::metric("tabs.iconSize") : 0, available - 2 * message::metric("tabs.horizontalPadding"));
    return qMin(available, qMin(m_natural, inner));
}

void TabButton::applyInk()
{
    for (auto *slot : {m_label, m_symbol}) {
        if (auto *item = slot->item(); item && item->property("color").isValid())
            item->setProperty("color", m_color);
    }
    m_body->setContentColor(m_color);
}

void TabButton::refresh()
{
    if (m_busy || !isComponentComplete()) return;
    if (auto *context = qmlContext(this); context && !context->isValid()) return;
    QScopedValueRollback guard(m_busy, true);
    const auto *spec = Appearance::instance()->tabs();
    const auto metric = [spec](const char *key) { return spec->property(key).toReal(); };
    if (m_selectedColor.followsTheme() && m_selectedColor.update(m_strip ? m_strip->contentColor() : message::ink("tabs.primaryContentColor")))
        emit selectedContentColorChanged();
    if (m_unselectedColor.followsTheme() && m_unselectedColor.update(selectedContentColor()))
        emit unselectedContentColorChanged();
    const auto color = isEnabled() ? (m_selected ? selectedContentColor() : unselectedContentColor())
        : ColorPalette::applyAlpha(message::ink("tabs.disabledColor"), metric("disabledOpacity"));
    if (m_target != color || !m_ready) {
        m_motion.stop();
        m_target = color;
        if (m_ready && isVisible() && isEnabled() && window() && m_color != color) {
            message::motion(m_motion, m_selected ? "tabs.selectMotion" : "tabs.deselectMotion", m_color, color);
            m_motion.start();
        } else m_color = color;
    }
    auto *surface = m_input->background();
    surface->setStateLayerColor(m_selected ? selectedContentColor() : message::ink("tabs.interactionColor"));
    surface->setRippleColor(selectedContentColor());
    m_label->setSource(content() ? nullptr : text());
    m_symbol->setSource(content() ? nullptr : icon());
    m_body->setContentColor(m_color);
    m_body->setSource(content());
    applyInk();
    describe();
    const qreal image = icon() ? metric("iconSize") : 0;
    const qreal prefix = m_leading ? image + metric("inlineSpacing") : 0;
    const bool stacked = !m_leading && text() && icon() && !content();
    if (auto *symbol = m_symbol->item()) {
        message::attached(symbol, "Accessible.ignored", true, this);
        if (symbol->property("iconSize").isValid()) symbol->setProperty("iconSize", image);
    }
    m_symbol->fit({image, image});
    auto *label = m_label->item();
    if (label) {
        message::attached(label, "Accessible.ignored", true, this);
        if (message::isText(label)) {
            auto *style = qobject_cast<TypeStyle *>(spec->property("typography").value<QObject *>());
            if (style) m_label->applyFont(style->font());
            label->setProperty("lineHeightMode", QStringLiteral("FixedHeight"));
            label->setProperty("lineHeight", metric("lineHeight"));
            label->setProperty("horizontalAlignment", int(Qt::AlignHCenter));
            label->setProperty("verticalAlignment", int(Qt::AlignVCenter));
            label->setProperty("wrapMode", QStringLiteral("Wrap"));
            label->setProperty("maximumLineCount", 2);
            label->setProperty("elide", int(Qt::ElideRight));
        }
    }
    const qreal natural = label ? label->implicitWidth() : 0;
    m_natural = content() ? m_body->implicitWidth() : qMax(image, prefix + natural);
    setImplicitWidth(m_natural + 2 * metric("horizontalPadding"));
    const qreal inner = measure(width());
    const qreal w = qMin(natural, qMax(0., inner - prefix));
    if (label) label->setWidth(w);
    const qreal h = label ? qMax(metric("lineHeight"), label->implicitHeight()) : 0;
    m_label->fit({w, h});
    const qreal body = content() ? m_body->height() : stacked ? image + 4 + h : qMax(image, h);
    setImplicitHeight(qMax(metric(stacked ? "stackedHeight" : "height"), body));
    m_input->setSize(size());
    m_view->setSize(size());
    const bool rtl = m_input->mirrored();
    const qreal margin = label && label->property("lineCount").toInt() > 1 ? 6 : 10;
    const qreal y = stacked ? qMax(image + 8, height() - h - margin) : (height() - h) / 2;
    m_label->setPosition({(width() - w + (rtl ? -prefix : prefix)) / 2, y});
    const qreal x = m_leading ? (width() - inner) / 2 + (rtl ? inner - image : 0) : (width() - image) / 2;
    m_symbol->setPosition({x, stacked ? y - image - 4 : (height() - image) / 2});
    m_body->setPosition({(width() - m_body->width()) / 2, (height() - m_body->height()) / 2});
    const auto inset = metric("focusInset");
    m_focus->setPosition({inset, inset});
    m_focus->setSize({qMax(0., width() - 2 * inset), qMax(0., height() - 2 * inset)});
    m_focus->setRadius(metric("focusRadius"));
    m_focus->border()->set(metric("focusThickness"), message::ink("tabs.focusColor"));
    m_focus->setVisible(keyboardFocus());
}

} // namespace md3e
