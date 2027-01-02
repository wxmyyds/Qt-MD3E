#include "FloatingActionButtonMenuItem.h"

#include "../Badge/ComponentSlot.h"
#include "../Button/ButtonRow.h"
#include "../Button/ButtonStyle.h"
#include "../Button/ButtonSurface.h"
#include "../FloatingActionButtonMenu/FabMenuButton.h"
#include "../TooltipBox/MessageItems.h"

namespace md3e {

class FabItemIcon final : public ComponentSlot {
    Q_OBJECT
    Q_PROPERTY(qreal iconSize READ iconSize NOTIFY iconSizeChanged FINAL)
  public:
    explicit FabItemIcon(QQuickItem *parent) : ComponentSlot(parent)
    {
        connect(this, &ComponentSlot::itemChanged, this, [this] {
            auto *child = item();
            if (!child)
                return;
            message::attached(child, "Accessible.ignored", true);
            const bool symbol = child->property("opticalSize").isValid();
            m_size = symbol && child->property("iconSize").toReal() == 22;
            m_tint = symbol && child->property("color").value<QColor>() == QColor(Qt::black);
            style();
        });
        connect(this, &ComponentSlot::contentColorChanged, this, &FabItemIcon::style);
    }
    qreal iconSize() const { return m_icon; }
    void setIconSize(qreal value)
    {
        if (m_icon == value)
            return;
        m_icon = value;
        emit iconSizeChanged();
        style();
    }
  signals:
    void iconSizeChanged();
  private:
    void style()
    {
        if (item() && m_tint)
            item()->setProperty("color", contentColor());
        if (item() && m_size)
            item()->setProperty("iconSize", m_icon);
    }
    bool m_size = false, m_tint = false;
    qreal m_icon = 0;
};

FloatingActionButtonMenuItem::FloatingActionButtonMenuItem(QQuickItem *parent)
    : QQuickItem(parent), m_direction(new message::Direction(this)),
      m_button(new FabMenuButton(this, QStringLiteral("fabMenuItem"))), m_clip(new QQuickItem(m_button)),
      m_row(new ButtonRow(m_clip)), m_iconSlot(new FabItemIcon(m_row)), m_textSlot(new ComponentSlot(m_row))
{
    m_button->setContentItem(m_clip);
    m_iconSlot->setVisible(false);
    connect(m_button, &ButtonInput::clicked, this, [this] { button::invoke(this, m_callback); });
    connect(m_button, &ButtonInput::interactionSourceChanged, this, &FloatingActionButtonMenuItem::interactionSourceChanged);
    connect(m_row, &QQuickItem::implicitWidthChanged, this, &FloatingActionButtonMenuItem::layout);
    connect(m_row, &QQuickItem::implicitHeightChanged, this, &FloatingActionButtonMenuItem::layout);
    connect(m_textSlot, &QQuickItem::implicitWidthChanged, this, &FloatingActionButtonMenuItem::measure);
    connect(m_textSlot, &ComponentSlot::itemChanged, this, [this] {
        if (m_label)
            disconnect(m_label, nullptr, this, nullptr);
        m_label = m_textSlot->item();
        m_row->setLeadingItem(m_label);
        if (message::isText(m_label))
            QQmlProperty(m_label, QStringLiteral("text")).connectNotifySignal(this, SLOT(updateLabel()));
        updateLabel();
        measure();
    });
    connect(m_direction, &message::Direction::changed, this, [this] {
        m_row->setMirrored(m_direction->rtl());
        layout();
    });
    connect(&m_widthMotion, &QVariantAnimation::valueChanged, this, [this](const QVariant &v) { setExtent(v.toReal()); });
    connect(&m_alphaMotion, &QVariantAnimation::valueChanged, this, [this](const QVariant &v) { setAlpha(v.toReal()); });
    connect(Appearance::instance(), &Appearance::tokensChanged, this, &FloatingActionButtonMenuItem::refresh);
    refresh();
}

FloatingActionButtonMenuItem::~FloatingActionButtonMenuItem()
{
    if (m_label)
        disconnect(m_label, nullptr, this, nullptr);
    disconnect(m_textSlot, nullptr, this, nullptr);
    disconnect(m_button, nullptr, this, nullptr);
    disconnect(m_direction, nullptr, this, nullptr);
    disconnect(m_row, nullptr, this, nullptr);
    disconnect(m_textDestroyed);
    disconnect(m_iconDestroyed);
}

void FloatingActionButtonMenuItem::componentComplete()
{
    QQuickItem::componentComplete();
    m_direction->bind();
    m_button->bind(QAccessible::MenuItem);
    m_iconSlot->setSource(m_icon);
    m_textSlot->setSource(m_text);
    measure();
}

void FloatingActionButtonMenuItem::setOnClick(const QJSValue &value)
{
    if (m_callback.strictlyEquals(value))
        return;
    m_callback = value;
    emit onClickChanged();
}

void FloatingActionButtonMenuItem::setText(QQmlComponent *value)
{
    if (m_text == value)
        return;
    disconnect(m_textDestroyed);
    m_text.set(this, value);
    if (value)
        m_textDestroyed = connect(value, &QObject::destroyed, this, &FloatingActionButtonMenuItem::textChanged);
    if (isComponentComplete())
        m_textSlot->setSource(value);
    emit textChanged();
}

void FloatingActionButtonMenuItem::setIcon(QQmlComponent *value)
{
    if (m_icon == value)
        return;
    disconnect(m_iconDestroyed);
    m_icon.set(this, value);
    if (value) {
        m_iconDestroyed = connect(value, &QObject::destroyed, this, [this] {
            m_iconSlot->setVisible(false);
            measure();
            emit iconChanged();
        });
    }
    m_iconSlot->setVisible(value != nullptr);
    if (isComponentComplete())
        m_iconSlot->setSource(value);
    measure();
    emit iconChanged();
}

QObject *FloatingActionButtonMenuItem::interactionSource() const { return m_button->interactionSource(); }
void FloatingActionButtonMenuItem::setInteractionSource(QObject *source) { m_button->setSource(source); }

void FloatingActionButtonMenuItem::setContainerColor(const QColor &value)
{
    m_explicitContainer = true;
    applyColors(value, m_explicitInk ? m_ink : Appearance::instance()->contentColorFor(value));
}

void FloatingActionButtonMenuItem::resetContainerColor()
{
    m_explicitContainer = false;
    refresh();
}

void FloatingActionButtonMenuItem::setContentColor(const QColor &value)
{
    m_explicitInk = true;
    applyColors(m_container, value);
}

void FloatingActionButtonMenuItem::resetContentColor()
{
    m_explicitInk = false;
    refresh();
}

void FloatingActionButtonMenuItem::applyColors(const QColor &container, const QColor &ink)
{
    if (m_container != container) {
        m_container = container;
        m_button->background()->setColor(container);
        emit containerColorChanged();
    }
    if (m_ink != ink) {
        m_ink = ink;
        m_button->background()->setStateLayerColor(ink);
        m_button->background()->setRippleColor(ink);
        m_row->setContentColor(ink);
        m_iconSlot->setContentColor(ink);
        m_textSlot->setContentColor(ink);
        emit contentColorChanged();
    }
}

void FloatingActionButtonMenuItem::refresh()
{
    const auto container = m_explicitContainer ? m_container : message::palette()->primaryContainer();
    applyColors(container, m_explicitInk ? m_ink : Appearance::instance()->contentColorFor(container));
    m_pad = message::metric("fabMenu.itemHorizontalPadding");
    m_gap = message::metric("fabMenu.itemIconSpacing");
    m_iconSize = message::metric("fabMenu.itemIconSize");
    m_height = message::metric("fabMenu.itemHeight");
    m_iconSlot->setIconSize(m_iconSize);
    m_row->setMirrored(m_direction->rtl());
    m_row->setMetrics(message::object("fabMenu.itemFont"), m_iconSize, m_gap);
    m_button->background()->setTargetShape(Appearance::token("shapes.full"));
    measure();
}

void FloatingActionButtonMenuItem::updateLabel()
{
    m_button->setLabel(message::isText(m_label) ? m_label->property("text").toString() : QString());
}

void FloatingActionButtonMenuItem::measure()
{
    const qreal leading = m_icon ? m_iconSize + m_gap : 0;
    const qreal textWidth = m_textSlot->item() ? m_textSlot->item()->implicitWidth() : 0;
    setImplicitSize(qMax(m_height, 2 * m_pad + leading + textWidth), m_height);
    layout();
}

void FloatingActionButtonMenuItem::present(bool revealed, int alignment, bool animate)
{
    if (m_alignment != alignment) {
        m_alignment = alignment;
        layout();
    }
    if (m_revealed == revealed)
        return;
    m_revealed = revealed;
    m_button->setEnabled(revealed);
    const qreal target = revealed ? 1 : 0;
    m_widthMotion.stop();
    m_alphaMotion.stop();
    if (animate && isComponentComplete() && window()) {
        message::motion(m_widthMotion, "fabMenu.itemMotion", m_extent, target);
        message::motion(m_alphaMotion, "fabMenu.effectsMotion", m_alpha, target);
        m_widthMotion.start();
        m_alphaMotion.start();
    } else {
        setExtent(target);
        setAlpha(target);
    }
    emit revealedChanged();
}

void FloatingActionButtonMenuItem::setExtent(qreal value)
{
    if (m_extent == value)
        return;
    m_extent = value;
    layout();
    emit extentChanged();
}

void FloatingActionButtonMenuItem::setAlpha(qreal value)
{
    if (m_alpha == value)
        return;
    m_alpha = value;
    m_button->setOpacity(value);
    setVisible(value > 0.005);
    layout();
    emit alphaChanged();
}

void FloatingActionButtonMenuItem::geometryChange(const QRectF &geometry, const QRectF &previous)
{
    QQuickItem::geometryChange(geometry, previous);
    if (geometry.size() != previous.size())
        layout();
}

void FloatingActionButtonMenuItem::layout()
{
    const qreal w = m_alpha > 0 ? implicitWidth() * qMax<qreal>(0, m_extent) : 0;
    const bool end = bool(m_alignment & Qt::AlignRight) != m_direction->rtl();
    const bool center = m_alignment & Qt::AlignHCenter;
    const qreal rowWidth = m_row->implicitWidth();
    m_button->setSize({w, m_height});
    m_button->setX(center ? (width() - w) / 2 : end ? width() - w : 0);
    m_clip->setSize(m_button->size());
    m_clip->setClip(m_extent < 0.999);
    m_row->setPosition({center ? (w - rowWidth) / 2 : end ? w - m_pad - rowWidth : m_pad,
                        qreal(qRound((m_height - m_row->implicitHeight()) / 2))});
}

} // namespace md3e

#include "FloatingActionButtonMenuItem.moc"
