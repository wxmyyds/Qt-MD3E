#pragma once

#include <QObject>
#include <QtQml/qqmlregistration.h>
#include <limits>
#include <optional>

namespace md3e {

class AppBarScrollState : public QObject {
    Q_OBJECT
    QML_ANONYMOUS
    // Common contract for the bar frame and scroll animations. All public
    // state variants use the same clamped values and change notifications.
    Q_PROPERTY(qreal _barLimit READ limit WRITE setLimit NOTIFY limitChanged FINAL)
    Q_PROPERTY(qreal _barOffset READ position WRITE setPosition NOTIFY positionChanged FINAL)
    Q_PROPERTY(qreal _fraction READ fraction NOTIFY fractionChanged FINAL)
    Q_PROPERTY(qreal _overlap READ overlap NOTIFY overlapChanged FINAL)
    Q_PROPERTY(qreal initialContentOffset READ initialContentOffset WRITE setInitialContentOffset NOTIFY initialContentOffsetChanged FINAL)
    Q_PROPERTY(qreal contentOffset READ contentOffset WRITE setContentOffset NOTIFY contentOffsetChanged FINAL)

  public:
    explicit AppBarScrollState(QObject *parent = nullptr) : QObject(parent) {}
    qreal initialContentOffset() const { return m_initialContent; }
    void setInitialContentOffset(qreal value);
    qreal contentOffset() const { return m_content; }
    void setContentOffset(qreal value);
    qreal initialLimit() const { return m_initialLimit; }
    void setInitialLimit(qreal value);
    qreal initialPosition() const { return m_initialPosition; }
    void setInitialPosition(qreal value);
    qreal limit() const { return m_limit; }
    void setLimit(qreal value);
    qreal position() const { return m_position; }
    void setPosition(qreal value);
    qreal fraction() const { return m_limit < 0 ? m_position / m_limit : 0; }
    qreal overlap() const { return m_limit < 0 ? qMin<qreal>(1, qAbs(m_content) / -m_limit) : 0; }

  signals:
    void initialContentOffsetChanged();
    void contentOffsetChanged();
    void initialLimitChanged();
    void initialPositionChanged();
    void limitChanged();
    void positionChanged();
    void fractionChanged();
    void overlapChanged();

  private:
    friend class AppBarScrollBehavior;
    void setScroll(qreal limit, std::optional<qreal> position, std::optional<qreal> content);
    void update(qreal limit, qreal position, qreal content);
    qreal m_initialLimit = std::numeric_limits<qreal>::lowest();
    qreal m_initialPosition = 0;
    qreal m_initialContent = 0;
    qreal m_limit = m_initialLimit;
    qreal m_position = 0;
    qreal m_content = 0;
    bool m_limitSet = false;
    bool m_positionSet = false;
    bool m_contentSet = false;
};

} // namespace md3e
