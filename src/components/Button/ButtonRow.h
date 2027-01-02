#pragma once

#include "../Style/TextStyle.h"

#include <QPointer>
#include <QQuickItem>

namespace md3e {

// The real content host is also the default list owner. In particular a
// Repeater inserts and restacks delegates directly in this item's data list.
class ButtonRow : public QQuickItem {
    Q_OBJECT
    Q_PROPERTY(QColor contentColor READ contentColor NOTIFY contentColorChanged FINAL)
    Q_PROPERTY(qreal iconSize READ iconSize NOTIFY iconSizeChanged FINAL)
    Q_PROPERTY(qreal spacing READ spacing NOTIFY spacingChanged FINAL)

  public:
    enum class Layout { Row, Centered };
    explicit ButtonRow(QQuickItem *parent, Layout layout = Layout::Row);
    ~ButtonRow() override;
    QQmlListProperty<QObject> content();
    QColor contentColor() const { return m_color; }
    qreal iconSize() const { return m_icon; }
    qreal spacing() const { return m_gap; }
    QString accessibleName() const { return m_name; }
    void setReady(bool ready);
    void setLeadingItem(QQuickItem *item);
    void setMirrored(bool value);
    void setContentColor(const QColor &color);
    void setMetrics(QObject *typography, qreal icon, qreal gap);
    QVariantList styledItems() const;

  signals:
    void contentColorChanged();
    void iconSizeChanged();
    void spacingChanged();
    void accessibleNameChanged();
    void styledItemsChanged();

  protected:
    void updatePolish() override;

  private slots:
    void syncChildren();
    void relayout();
    void updateName();

  private:
    struct Entry {
        QPointer<QQuickItem> item;
        QList<QMetaObject::Connection> layoutLinks;
        bool text = false;
        bool tint = false;
        bool sizeIcon = false;
        style::TextStyle textStyle;
        QColor previousColor;
        qreal previousIconSize = -1;
        qreal preferredHeight = -1;
        QSizeF naturalSize;
    };

    Entry makeEntry(QQuickItem *item) const;
    void style(Entry &entry);
    void restyle();
    void layout();

    const Layout m_layout;
    QList<Entry> m_entries;
    QList<QMetaObject::Connection> m_repeaterLinks;
    Entry m_leading;
    QPointer<QObject> m_typography;
    QColor m_color;
    qreal m_icon = 0;
    qreal m_gap = 0;
    QString m_name;
    bool m_ready = true;
    bool m_rtl = false;
    bool m_busy = false;
    bool m_childrenDirty = false;
};

} // namespace md3e
