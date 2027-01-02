#pragma once

#include <QJSValue>
#include <QObject>
#include <QPainterPath>

namespace md3e {

class LoadingShapes final : public QObject {
    Q_OBJECT
    Q_PROPERTY(qreal indeterminateScale READ indeterminateScale CONSTANT)
    Q_PROPERTY(qreal determinateScale READ determinateScale CONSTANT)
    Q_PROPERTY(QJSValue indeterminateMorphs READ indeterminateMorphs CONSTANT)
    Q_PROPERTY(QJSValue determinateMorphs READ determinateMorphs CONSTANT)

  public:
    static LoadingShapes *shared(const QObject *owner);
    static constexpr int count = 7;
    static constexpr qreal indeterminateScale() { return 0.865584; }
    static constexpr qreal determinateScale() { return 1; }
    static QPainterPath path(bool determinate, int index, qreal fraction, qreal size);
    QJSValue indeterminateMorphs() const { return m_loop; }
    QJSValue determinateMorphs() const { return m_progress; }

  private:
    explicit LoadingShapes(QObject *parent);
    QJSValue m_loop, m_progress;
};

} // namespace md3e
