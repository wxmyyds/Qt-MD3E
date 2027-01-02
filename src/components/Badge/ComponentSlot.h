#pragma once

#include "../Style/TextStyle.h"

#include <QColor>
#include <QPointer>
#include <QQmlComponent>
#include <QQuickItem>

namespace md3e {

// Hosts only a component supplied by the caller. The visual parent and its
// inherited values must be present before the slot's bindings run.
class ComponentSlot : public QQuickItem {
    Q_OBJECT
    QML_ANONYMOUS
    Q_PROPERTY(QQuickItem *item READ item NOTIFY itemChanged FINAL)
    Q_PROPERTY(QColor contentColor READ contentColor NOTIFY contentColorChanged FINAL)

  public:
    explicit ComponentSlot(QQuickItem *parent);
    ~ComponentSlot() override;
    QQuickItem *item() const { return m_item; }
    QQmlComponent *source() const { return m_source; }
    void setSource(QQmlComponent *component);
    QColor contentColor() const { return m_color; }
    void setContentColor(const QColor &color);
    void fit(const QSizeF &size);
    void applyFont(const QFont &font) { m_textStyle.apply(m_item, font); }

  signals:
    void itemChanged();
    void contentColorChanged();

  private:
    void clearItem();
    void load();
    void measure();
    QPointer<QQmlComponent> m_source;
    QPointer<QQuickItem> m_item;
    QColor m_color;
    style::TextStyle m_textStyle;
    bool m_fitted = false;
};

} // namespace md3e
