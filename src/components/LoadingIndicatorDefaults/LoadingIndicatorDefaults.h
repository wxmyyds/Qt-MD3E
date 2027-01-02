#pragma once

#include <QColor>
#include <QObject>
#include <QtQml/qqmlregistration.h>

namespace md3e {

class LoadingIndicatorDefaults : public QObject {
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    Q_PROPERTY(qreal containerWidth READ containerWidth NOTIFY containerWidthChanged FINAL)
    Q_PROPERTY(qreal containerHeight READ containerHeight NOTIFY containerHeightChanged FINAL)
    Q_PROPERTY(qreal indicatorSize READ indicatorSize NOTIFY indicatorSizeChanged FINAL)
    Q_PROPERTY(qreal containerShape READ containerShape NOTIFY containerShapeChanged FINAL)
    Q_PROPERTY(QColor indicatorColor READ indicatorColor NOTIFY indicatorColorChanged FINAL)
    Q_PROPERTY(QColor containedIndicatorColor READ containedIndicatorColor NOTIFY containedIndicatorColorChanged FINAL)
    Q_PROPERTY(QColor containedContainerColor READ containedContainerColor NOTIFY containedContainerColorChanged FINAL)
    Q_PROPERTY(QObject *_shapes READ shapes CONSTANT FINAL)

  public:
    explicit LoadingIndicatorDefaults(QObject *parent = nullptr);
    qreal containerWidth() const { return m_size; }
    qreal containerHeight() const { return m_size; }
    qreal indicatorSize() const { return m_indicatorSize; }
    qreal containerShape() const { return m_shape; }
    QColor indicatorColor() const { return m_color; }
    QColor containedIndicatorColor() const { return m_contained; }
    QColor containedContainerColor() const { return m_container; }
    QObject *shapes() const;

  signals:
    void containerWidthChanged();
    void containerHeightChanged();
    void indicatorSizeChanged();
    void containerShapeChanged();
    void indicatorColorChanged();
    void containedIndicatorColorChanged();
    void containedContainerColorChanged();

  private:
    void resolve();
    qreal m_size = 0, m_indicatorSize = 0, m_shape = 0;
    QColor m_color, m_contained, m_container;
};

} // namespace md3e
