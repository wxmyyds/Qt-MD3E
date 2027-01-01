#include "ToggleFloatingActionButton.h"

#include "../Button/ButtonRow.h"
#include "../Button/ButtonStyle.h"
#include "../Button/ButtonSurface.h"
#include "../Button/SurfaceShadow.h"
#include "../FloatingActionButtonMenu/FabMenuButton.h"
#include "../ToggleFloatingActionButtonDefaults/ToggleFloatingActionButtonDefaults.h"
#include "../TooltipBox/MessageItems.h"

namespace md3e {

using Defaults = ToggleFloatingActionButtonDefaults;

class ToggleFabContent final : public ButtonRow {
    Q_OBJECT
    Q_PROPERTY(qreal checkedProgress READ progress NOTIFY checkedProgressChanged FINAL)
  public:
    explicit ToggleFabContent(QQuickItem *parent) : ButtonRow(parent, Layout::Centered) {}
    qreal progress() const { return m_progress; }
    void setProgress(qreal value)
    {
        if (m_progress == value)
            return;
        m_progress = value;
        emit checkedProgressChanged();
    }
  signals:
    void checkedProgressChanged();
  private:
    qreal m_progress = 0;
};

QJSValue ToggleFloatingActionButton::Spec::read(const QObject *host) const
{
    if (value.metaType() == QMetaType::fromType<QJSValue>())
        return value.value<QJSValue>();
    auto *engine = qjsEngine(host);
    if (!engine)
        return {};
    if (value.metaType() != QMetaType::fromType<Defaults::Interpolator>())
        return engine->toScriptValue(value);
    // Keep the default callable stable, without invoking JS on native frames.
    if (!wrapper.isCallable())
        wrapper = Defaults::callable(host, value.value<Defaults::Interpolator>()).value<QJSValue>();
    return wrapper;
}

QVariant ToggleFloatingActionButton::Spec::at(qreal progress, QObject *host) const
{
    if (value.metaType() == QMetaType::fromType<Defaults::Interpolator>())
        return value.value<Defaults::Interpolator>()(progress);
    if (value.metaType() != QMetaType::fromType<QJSValue>())
        return value;
    const auto function = value.value<QJSValue>();
    if (!function.isCallable())
        return function.toVariant();
    const auto result = function.call({progress});
    if (result.isError())
        qmlWarning(host) << result.toString();
    return result.toVariant();
}

bool ToggleFloatingActionButton::Spec::assign(const QVariant &next)
{
    if (value == next)
        return false;
    wrapper = {};
    value = next;
    return true;
}

ToggleFloatingActionButton::ToggleFloatingActionButton(QQuickItem *parent)
    : QQuickItem(parent), m_direction(new message::Direction(this)),
      m_button(new FabMenuButton(this, QStringLiteral("toggleFab"))), m_content(new ToggleFabContent(m_button)),
      m_shadow(new SurfaceShadow(m_button->background())), m_container(Defaults::instance()->containerColor()),
      m_size(Defaults::instance()->containerSize()), m_radius(Defaults::instance()->containerCornerRadius()),
      m_iconColor(Defaults::instance()->iconColor()), m_iconSize(Defaults::instance()->iconSize())
{
    m_button->setContentItem(m_content);
    m_button->background()->setTokens(message::object("fab"));
    m_shadow->setObjectName(QStringLiteral("toggleFabShadow"));
    connect(m_button, &ButtonInput::interactionSourceChanged, this, &ToggleFloatingActionButton::interactionSourceChanged);
    connect(m_button, &ButtonInput::clicked, this, [this] { button::invoke(this, m_callback, {!m_checked}); });
    connect(m_button, &ButtonInput::hoveredChanged, this, &ToggleFloatingActionButton::updateElevation);
    connect(m_button, &ButtonInput::downChanged, this, &ToggleFloatingActionButton::updateElevation);
    connect(m_button, &ButtonInput::visualFocusChanged, this, &ToggleFloatingActionButton::updateElevation);
    connect(m_direction, &message::Direction::changed, this, &ToggleFloatingActionButton::layout);
    connect(&m_animation, &QVariantAnimation::valueChanged, this, [this](const QVariant &v) { applyProgress(v.toReal()); });
    connect(Appearance::instance(), &Appearance::tokensChanged, this, &ToggleFloatingActionButton::refresh);
    refresh();
}

ToggleFloatingActionButton::~ToggleFloatingActionButton()
{
    disconnect(m_button, nullptr, this, nullptr);
    disconnect(m_direction, nullptr, this, nullptr);
}

void ToggleFloatingActionButton::classBegin()
{
    QQuickItem::classBegin();
    m_content->setReady(false);
}

void ToggleFloatingActionButton::componentComplete()
{
    QQuickItem::componentComplete();
    m_direction->bind();
    m_button->bind(QAccessible::CheckBox);
    m_button->setChecked(m_checked);
    refresh();
    m_content->setReady(true);
}

QObject *ToggleFloatingActionButton::interactionSource() const { return m_button->interactionSource(); }
void ToggleFloatingActionButton::setInteractionSource(QObject *source) { m_button->setSource(source); }
QQmlListProperty<QObject> ToggleFloatingActionButton::content() { return m_content->content(); }

void ToggleFloatingActionButton::setOnCheckedChange(const QJSValue &callback)
{
    if (m_callback.strictlyEquals(callback))
        return;
    m_callback = callback;
    emit onCheckedChangeChanged();
}

void ToggleFloatingActionButton::setChecked(bool value)
{
    if (m_checked == value)
        return;
    m_checked = value;
    m_button->setChecked(value);
    if (!m_explicitProgress)
        animateTo(value ? 1 : 0);
    emit checkedChanged();
}

void ToggleFloatingActionButton::setCheckedProgress(qreal value)
{
    m_explicitProgress = true;
    animateTo(value);
}

void ToggleFloatingActionButton::resetCheckedProgress()
{
    m_explicitProgress = false;
    animateTo(m_checked ? 1 : 0);
}

void ToggleFloatingActionButton::animateTo(qreal target)
{
    m_animation.stop();
    if (target == m_progress)
        return;
    if (isComponentComplete() && window()) {
        message::motion(m_animation, "fabMenu.itemMotion", m_progress, target);
        m_animation.start();
    } else {
        applyProgress(target);
    }
}

void ToggleFloatingActionButton::applyProgress(qreal progress)
{
    if (m_progress == progress)
        return;
    m_progress = progress;
    refresh();
    emit checkedProgressChanged();
}

void ToggleFloatingActionButton::setContentAlignment(int value)
{
    if (m_alignment == value)
        return;
    m_alignment = value;
    layout();
    emit contentAlignmentChanged();
}

void ToggleFloatingActionButton::setContainerColor(const QVariant &value)
{
    if (!m_container.assign(value))
        return;
    refresh();
    emit containerColorChanged();
}

void ToggleFloatingActionButton::setContainerSize(const QVariant &value)
{
    if (!m_size.assign(value))
        return;
    refresh();
    emit containerSizeChanged();
}

void ToggleFloatingActionButton::setContainerCornerRadius(const QVariant &value)
{
    if (!m_radius.assign(value))
        return;
    refresh();
    emit containerCornerRadiusChanged();
}

void ToggleFloatingActionButton::setIconColor(const QVariant &value)
{
    if (!m_iconColor.assign(value))
        return;
    refresh();
    emit iconColorChanged();
}

void ToggleFloatingActionButton::setIconSize(const QVariant &value)
{
    if (!m_iconSize.assign(value))
        return;
    refresh();
    emit iconSizeChanged();
}

void ToggleFloatingActionButton::refresh()
{
    if (!isComponentComplete())
        return;
    const qreal p = qBound<qreal>(0, m_progress, 1);
    const qreal side = qMax(m_size.at(0, this).toReal(), m_size.at(1, this).toReal());
    setImplicitSize(side, side);
    message::attached(this, "Layout.minimumWidth", side);
    message::attached(this, "Layout.minimumHeight", side);
    // Spatial springs may overshoot. Only the size follows that excursion.
    const qreal current = qMax<qreal>(24, m_size.at(m_progress, this).toReal());
    m_button->setSize({current, current});
    m_content->setSize(m_button->size());
    m_content->setProgress(p);
    const auto color = m_iconColor.at(p, this).value<QColor>();
    m_content->setContentColor(color);
    m_content->setMetrics(nullptr, m_iconSize.at(p, this).toReal(), 0);
    auto *surface = m_button->background();
    surface->setColor(m_container.at(p, this).value<QColor>());
    surface->setStateLayerColor(color);
    surface->setRippleColor(color);
    surface->setTargetShape(qMax<qreal>(0, m_radius.at(p, this).toReal()));
    m_shadow->setTint(message::palette()->shadow());
    updateElevation();
    layout();
}

void ToggleFloatingActionButton::updateElevation()
{
    const bool hover = m_button->hovered() && !m_button->down() && !m_button->visualFocus();
    m_shadow->setTargetElevation(message::metric(hover ? "fab.hoveredElevation" : "fab.restingElevation"));
}

void ToggleFloatingActionButton::geometryChange(const QRectF &geometry, const QRectF &previous)
{
    QQuickItem::geometryChange(geometry, previous);
    if (geometry.size() != previous.size())
        layout();
}

void ToggleFloatingActionButton::layout()
{
    const auto dx = width() - m_button->width(), dy = height() - m_button->height();
    const bool rtl = m_direction->rtl();
    const auto x = m_alignment & Qt::AlignRight ? (rtl ? 0 : dx)
                 : m_alignment & Qt::AlignLeft ? (rtl ? dx : 0) : dx / 2;
    const auto y = m_alignment & Qt::AlignBottom ? dy : m_alignment & Qt::AlignTop ? 0 : dy / 2;
    m_button->setPosition({x, y});
}

} // namespace md3e

#include "ToggleFloatingActionButton.moc"
