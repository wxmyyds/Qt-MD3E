#include "ComponentSlot.h"

#include <QQmlContext>
#include <QQmlEngine>
#include <QQmlInfo>

namespace md3e {

ComponentSlot::ComponentSlot(QQuickItem *parent) : QQuickItem(parent) {}

ComponentSlot::~ComponentSlot()
{
    // QQuickItem detaches visual children before QObject disconnects them.
    // A FAB can change implicit size as soon as it loses its host.
    if (m_item)
        disconnect(m_item, nullptr, this, nullptr);
    if (m_source)
        disconnect(m_source, nullptr, this, nullptr);
}

void ComponentSlot::clearItem()
{
    if (auto *old = m_item.data()) {
        // The deferred destruction of this item must not clear a replacement.
        disconnect(old, nullptr, this, nullptr);
        m_item.clear();
        old->setParentItem(nullptr);
        old->deleteLater();
    }
}

void ComponentSlot::setSource(QQmlComponent *component)
{
    if (m_source == component)
        return;
    if (m_source)
        disconnect(m_source, nullptr, this, nullptr);
    m_source = component;
    clearItem();
    if (m_source != component)
        return;
    if (component) {
        connect(component, &QObject::destroyed, this, [this] {
            // QPointer clears before destroyed(). An earlier observer may have
            // already installed a replacement through the host's change signal.
            if (m_source)
                return;
            clearItem();
            measure();
            emit itemChanged();
        });
        if (component->isLoading())
            connect(component, &QQmlComponent::statusChanged, this, &ComponentSlot::load);
    }
    load();
}

void ComponentSlot::load()
{
    if (m_item)
        return;
    if (auto *component = m_source.data(); component && component->isReady()) {
        auto *context = component->creationContext();
        if (!context)
            context = component->engine()->rootContext();
        if (auto *object = component->beginCreate(context)) {
            object->setParent(this);
            auto *visual = qobject_cast<QQuickItem *>(object);
            if (visual)
                visual->setParentItem(this);
            component->completeCreate();
            if (component != m_source || !visual || component->isError()) {
                if (visual)
                    visual->setParentItem(nullptr);
                object->deleteLater();
            } else {
                m_item = visual;
                if (m_fitted)
                    visual->setSize(size());
                connect(visual, &QQuickItem::widthChanged, this, &ComponentSlot::measure);
                connect(visual, &QQuickItem::heightChanged, this, &ComponentSlot::measure);
                connect(visual, &QQuickItem::implicitWidthChanged, this, &ComponentSlot::measure);
                connect(visual, &QQuickItem::implicitHeightChanged, this, &ComponentSlot::measure);
                connect(visual, &QObject::destroyed, this, [this] {
                    if (m_item)
                        return;
                    measure();
                    emit itemChanged();
                });
            }
        }
    }
    if (m_source && m_source->isError())
        qmlWarning(this) << m_source->errorString();
    measure();
    emit itemChanged();
}

void ComponentSlot::measure()
{
    if (!m_item) {
        setImplicitSize(0, 0);
        return;
    }
    setImplicitSize(m_fitted ? m_item->implicitWidth() : m_item->width(),
                    m_fitted ? m_item->implicitHeight() : m_item->height());
}

void ComponentSlot::fit(const QSizeF &size)
{
    m_fitted = true;
    setSize(size);
    if (m_item)
        m_item->setSize(size);
    measure();
}

void ComponentSlot::setContentColor(const QColor &color)
{
    if (m_color == color)
        return;
    m_color = color;
    emit contentColorChanged();
}

} // namespace md3e
