#pragma once

#include <QPointer>
#include <QQuickItem>

namespace md3e {

// Single row/column of actions, including dynamically restacked Repeater items.
class ToolbarItems : public QQuickItem {
    Q_OBJECT
    QML_ANONYMOUS
    Q_PROPERTY(QObject *_toolbarPalette READ palette CONSTANT FINAL)
    Q_PROPERTY(QColor contentColor READ contentColor NOTIFY contentColorChanged FINAL)
    Q_PROPERTY(QColor selectedContainerColor READ selectedContainerColor NOTIFY selectedContainerColorChanged FINAL)
    Q_PROPERTY(QColor selectedContentColor READ selectedContentColor NOTIFY selectedContentColorChanged FINAL)

  public:
    explicit ToolbarItems(QQuickItem *parent, bool vertical = false);
    QQmlListProperty<QObject> content();
    QObject *palette() { return this; }
    QColor contentColor() const { return m_ink; }
    QColor selectedContainerColor() const { return m_selected; }
    QColor selectedContentColor() const { return m_selectedInk; }
    void setPalette(const QColor &ink, bool vibrant);
    void arrange(bool rtl, const QVariant &arrangement = {});
    static QVariantMap padding(qreal horizontal, qreal vertical);

  signals:
    void contentColorChanged();
    void selectedContainerColorChanged();
    void selectedContentColorChanged();

  protected:
    void geometryChange(const QRectF &geometry, const QRectF &previous) override;
    void updatePolish() override;

  private slots:
    void measure();

  private:
    struct Action {
        QPointer<QQuickItem> item;
        QPointer<QObject> hints;
        QSizeF natural;
        QSizeF size;
        bool managedWidth = false;
        bool managedHeight = false;
        QList<QMetaObject::Connection> connections;
    };
    void synchronize();
    void layout();
    void watch(Action &action);
    QList<Action> m_actions;
    QVariant m_arrangement;
    QColor m_ink, m_selected, m_selectedInk;
    qreal m_used = 0;
    int m_count = 0;
    qreal m_spacing = 0;
    const bool m_vertical;
    bool m_rtl = false;
    bool m_busy = false;
};

} // namespace md3e
