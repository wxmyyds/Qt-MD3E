#pragma once

#include <QPointer>
#include <QQmlListProperty>
#include <QQuickItem>

namespace md3e {

class CardColumn final : public QQuickItem {
    Q_OBJECT
    Q_PROPERTY(QColor contentColor READ contentColor NOTIFY contentColorChanged)

  public:
    explicit CardColumn(QQuickItem *parent);
    ~CardColumn() override;
    QQmlListProperty<QObject> content();
    QColor contentColor() const { return m_color; }
    QString label() const { return m_label; }
    void apply(const QColor &color, bool mirrored, bool ready);

  signals:
    void contentColorChanged();
    void labelChanged();

  protected:
    void geometryChange(const QRectF &geometry, const QRectF &previous) override;
    void updatePolish() override;

  private slots:
    void rebuild();
    void layout();
    void updateLabel();

  private:
    struct Entry {
        QPointer<QQuickItem> item;
        QSizeF initialSize;
    };
    struct Label {
        QPointer<QQuickItem> item;
        bool text;
        bool tint;
    };
    QList<Entry> m_entries;
    QList<Label> m_labels;
    QList<QMetaObject::Connection> m_links;
    QColor m_color;
    QString m_label;
    bool m_ready = false;
    bool m_rtl = false;
    bool m_busy = false;
};

} // namespace md3e
