#include "MessageItems.h"
#include "../Button/SurfaceShadow.h"

#include <QGuiApplication>
#include <QPainter>
#include <QQmlContext>
#include <QQmlEngine>
#include <QQmlInfo>
#include <cmath>

namespace md3e::message {

QVariant field(const QVariant &value, const char *key)
{
    if (value.metaType() == QMetaType::fromType<QJSValue>())
        return value.value<QJSValue>().property(QString::fromLatin1(key)).toVariant();
    if (auto *obj = value.value<QObject *>())
        return obj->property(key);
    return value.toMap().value(QString::fromLatin1(key));
}

void observe(QObject *object, QObject *receiver, const char *method)
{
    if (!object)
        return;
    const auto target = receiver->metaObject()->method(receiver->metaObject()->indexOfSlot(method));
    const auto *meta = object->metaObject();
    for (int i = QObject::staticMetaObject.propertyCount(); i < meta->propertyCount(); ++i) {
        const auto property = meta->property(i);
        if (property.hasNotifySignal())
            QObject::connect(object, property.notifySignal(), receiver, target, Qt::UniqueConnection);
    }
}

void attached(QQuickItem *item, const char *property, const QVariant &value, QObject *owner)
{
    if (auto *context = qmlContext(owner ? owner : item); context && context->isValid()) {
        QQmlProperty p(item, QString::fromLatin1(property), context);
        if (p.isValid() && p.read() != value)
            p.write(value);
    }
}

void motion(QVariantAnimation &animation, const char *path, const QVariant &from, const QVariant &to)
{
    const auto *spec = object(path);
    auto curve = spec->property("curve").toList();
    if (curve.isEmpty())
        curve = spec->property("bezierCurve").toList();
    QEasingCurve easing(curve.isEmpty() ? QEasingCurve::Type(spec->property("type").toInt()) : QEasingCurve::BezierSpline);
    for (qsizetype i = 0; i + 5 < curve.size(); i += 6)
        easing.addCubicBezierSegment({curve[i].toReal(), curve[i + 1].toReal()},
                                      {curve[i + 2].toReal(), curve[i + 3].toReal()},
                                      {curve[i + 4].toReal(), curve[i + 5].toReal()});
    animation.stop();
    QSignalBlocker blocker(&animation);
    animation.setDuration(spec->property("duration").toInt());
    animation.setEasingCurve(easing);
    animation.setStartValue(from);
    animation.setEndValue(to);
    animation.setCurrentTime(0);
}

button::Corners corners(const QVariant &shape, bool rtl)
{
    bool numeric = false;
    const auto radius = shape.toReal(&numeric);
    if (numeric)
        return {radius, radius, radius, radius};
    button::Corners result{field(shape, "topStart").toReal(), field(shape, "topEnd").toReal(),
                           field(shape, "bottomEnd").toReal(), field(shape, "bottomStart").toReal()};
    if (rtl) {
        std::swap(result[0], result[1]);
        std::swap(result[2], result[3]);
    }
    return result;
}

Direction::Direction(QQuickItem *item) : QObject(item), m_owner(item), m_rtl(QGuiApplication::isRightToLeft())
{
    connect(qGuiApp, &QGuiApplication::layoutDirectionChanged, this, &Direction::refresh);
}

void Direction::bind()
{
    auto *context = qmlContext(m_owner);
    if (m_bound || !context || !context->isValid())
        return;
    QQmlProperty p(m_owner, QStringLiteral("LayoutMirroring.enabled"), context);
    m_bound = p.connectNotifySignal(this, SLOT(refresh()));
    refresh();
}

void Direction::refresh()
{
    auto *context = qmlContext(m_owner);
    if (m_bound && (!context || !context->isValid()))
        return;
    const bool rtl = m_bound ? QQmlProperty::read(m_owner, QStringLiteral("LayoutMirroring.enabled"), context).toBool()
                             : QGuiApplication::isRightToLeft();
    if (rtl != m_rtl) {
        m_rtl = rtl;
        emit changed();
    }
}

Slot::Slot(QQuickItem *parent, const QString &name) : QQuickItem(parent)
{
    setObjectName(name);
}

void Slot::setColor(const QColor &color)
{
    if (m_color != color) {
        m_color = color;
        emit contentColorChanged();
    }
    if (m_item && m_usesColor && m_item->property("color").value<QColor>() != color)
        m_item->setProperty("color", color);
}

void Slot::setStyle(TypeStyle *style)
{
    if (m_style != style) {
        m_style = style;
        emit textStyleChanged();
    }
    if (style && isText(m_item))
        m_textStyle.apply(m_item, style->font());
}

void Slot::load(QQmlComponent *component)
{
    if (component == m_component && (m_item || !component || !component->isReady()))
        return;
    if (m_component)
        disconnect(m_component, nullptr, this, nullptr);
    m_component = component;
    if (!component || !component->isReady()) {
        install(nullptr);
        if (component)
            connect(component, &QQmlComponent::statusChanged, this, [this] { load(m_component); });
        return;
    }
    auto *context = component->creationContext();
    QPointer<QObject> obj = component->beginCreate(context ? context : component->engine()->rootContext());
    if (!obj)
        return;
    auto *child = qobject_cast<QQuickItem *>(obj.data());
    if (child) {
        child->setParent(this);
        child->setParentItem(this);
    }
    component->completeCreate();
    if (!obj)
        return;
    if (!child || component->isError()) {
        qmlWarning(this) << "Content must be an Item: " << component->errorString();
        obj->deleteLater();
        return;
    }
    install(child);
}

void Slot::install(QQuickItem *child)
{
    if (m_item == child)
        return;
    if (m_item) {
        disconnect(m_item, nullptr, this, nullptr);
        m_item->setParentItem(nullptr);
        m_item->deleteLater();
    }
    m_item = child;
    m_constrained = false;
    if (child) {
        child->setParent(this);
        child->setParentItem(this);
        m_usesColor = child->property("color").value<QColor>() == QColor(Qt::black);
        connect(child, &QQuickItem::widthChanged, this, &Slot::measure);
        connect(child, &QQuickItem::heightChanged, this, &Slot::measure);
        connect(child, &QQuickItem::implicitWidthChanged, this, &Slot::measure);
        connect(child, &QQuickItem::implicitHeightChanged, this, &Slot::measure);
        for (const auto *key : {"text", "lineCount", "_description"})
            QQmlProperty(child, QString::fromLatin1(key)).connectNotifySignal(this, SLOT(measure()));
    }
    measure();
    emit itemChanged();
}

void Slot::measure()
{
    const qreal w = m_item ? (m_constrained || m_item->implicitWidth() > 0 ? m_item->implicitWidth() : m_item->width()) : 0;
    setImplicitSize(w, m_item ? m_item->height() : 0);
    emit measureChanged();
}

void Slot::natural()
{
    setSize(m_item ? m_item->size() : QSizeF(0, 0));
}

void Slot::constrain(qreal maximum, bool stretch)
{
    const qreal w = qMax<qreal>(0, stretch ? maximum : qMin(maximum, implicitWidth()));
    if (m_item) {
        m_constrained = m_item->implicitWidth() > 0 || isText(m_item);
        m_item->setWidth(w);
    }
    setSize({w, m_item ? m_item->height() : 0});
}

QString Slot::label() const
{
    return isText(m_item) ? m_item->property("text").toString() : QString();
}

Surface::Surface(QQuickItem *parent, const QString &name) : QQuickPaintedItem(parent)
{
    setObjectName(name);
    setAntialiasing(true);
    connect(&m_morph, &QVariantAnimation::valueChanged, this, [this](const QVariant &value) {
        auto result = m_from;
        for (size_t i = 0; i < result.size(); ++i)
            result[i] += value.toReal() * (m_to[i] - m_from[i]);
        apply(result);
    });
}

void Surface::setFill(QColor color, qreal tone, qreal elevation, const QColor &shadow)
{
    if (tone > 0 && color == palette()->surface())
        color = ColorPalette::mix(color, palette()->surfaceTint(), (4.5 * std::log1p(tone) + 2) / 100);
    if (m_color != color) {
        m_color = color;
        update();
        emit colorChanged();
    }
    if (!m_shadow && elevation > 0) {
        m_shadow = new SurfaceShadow(this);
        m_shadow->setCorners(m_corners);
        connect(m_shadow, &SurfaceShadow::targetElevationChanged, this, &Surface::shadowElevationChanged);
    }
    if (m_shadow) {
        m_shadow->setTint(shadow.isValid() ? shadow : ink("search.shadowColor"));
        m_shadow->setTargetElevation(elevation);
    }
}

qreal Surface::shadowElevation() const { return m_shadow ? m_shadow->targetElevation() : 0; }

QVariantMap Surface::border() const { return {{QStringLiteral("width"), m_width}, {QStringLiteral("color"), m_stroke}}; }

void Surface::setBorder(const QVariant &border)
{
    const auto w = field(border, "width").toReal();
    const auto c = field(border, "color").value<QColor>();
    if (m_width != w || m_stroke != c) {
        m_width = w;
        m_stroke = c;
        update();
        emit borderChanged();
    }
}

void Surface::setCorners(const button::Corners &corners, bool animate)
{
    if (m_to == corners && (animate || m_corners == corners))
        return;
    m_morph.stop();
    m_from = m_corners;
    m_to = corners;
    if (!animate) {
        apply(corners);
        return;
    }
    motion(m_morph, "menu.motion", 0., 1.);
    m_morph.start();
}

void Surface::apply(const button::Corners &corners)
{
    m_corners = corners;
    if (m_shadow)
        m_shadow->setCorners(corners);
    update();
    emit cornersChanged();
}

void Surface::paint(QPainter *painter)
{
    painter->setRenderHint(QPainter::Antialiasing);
    painter->fillPath(button::outline(boundingRect(), m_corners), m_color);
    if (m_width > 0 && m_stroke.isValid()) {
        const auto inset = m_width / 2;
        const auto rect = boundingRect().adjusted(inset, inset, -inset, -inset);
        painter->strokePath(button::outline(rect, m_corners, -inset), QPen(m_stroke, m_width));
    }
}

} // namespace md3e::message
