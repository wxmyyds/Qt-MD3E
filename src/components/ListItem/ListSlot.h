#pragma once

#include "../Style/TextStyle.h"

#include <QPointer>
#include <QQmlComponent>
#include <QQuickItem>

namespace md3e {

class TypeStyle;

class ListSlot final : public QQuickItem {
    Q_OBJECT
    Q_PROPERTY(QQuickItem *item READ item NOTIFY itemChanged)
    Q_PROPERTY(QColor contentColor READ contentColor NOTIFY contentColorChanged)
    Q_PROPERTY(qreal iconSize READ iconSize NOTIFY iconSizeChanged)

  public:
    ListSlot(QQuickItem *parent, const QString &name, TypeStyle *style, bool multiline = false);
    QQuickItem *item() const { return m_item; }
    void setItem(QQuickItem *item);
    QColor contentColor() const { return m_color; }
    qreal iconSize() const { return m_iconSize; }
    QString label() const;
    void style(const QColor &color, qreal iconSize = 0);
    void measure(qreal availableWidth = -1);

  signals:
    void itemChanged();
    void contentColorChanged();
    void iconSizeChanged();
    void metricsChanged();

  private:
    TypeStyle *const m_style;
    const bool m_multiline;
    QPointer<QQuickItem> m_item;
    QColor m_color;
    qreal m_iconSize = 0;
    bool m_text = false;
    bool m_tint = false;
    style::TextStyle m_textStyle;
    bool m_sizeIcon = false;
};

} // namespace md3e
