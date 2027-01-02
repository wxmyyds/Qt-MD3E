#pragma once

#include "../TopAppBarDefaults/AppBarScrollState.h"

namespace md3e {

class TopAppBarState : public AppBarScrollState {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(qreal initialHeightOffsetLimit READ initialHeightOffsetLimit WRITE setInitialHeightOffsetLimit NOTIFY initialHeightOffsetLimitChanged FINAL)
    Q_PROPERTY(qreal initialHeightOffset READ initialHeightOffset WRITE setInitialHeightOffset NOTIFY initialHeightOffsetChanged FINAL)
    Q_PROPERTY(qreal heightOffsetLimit READ heightOffsetLimit WRITE setHeightOffsetLimit NOTIFY heightOffsetLimitChanged FINAL)
    Q_PROPERTY(qreal heightOffset READ heightOffset WRITE setHeightOffset NOTIFY heightOffsetChanged FINAL)
    Q_PROPERTY(qreal collapsedFraction READ collapsedFraction NOTIFY collapsedFractionChanged FINAL)
    Q_PROPERTY(qreal overlappedFraction READ overlappedFraction NOTIFY overlappedFractionChanged FINAL)

  public:
    explicit TopAppBarState(QObject *parent = nullptr);
    qreal initialHeightOffsetLimit() const { return initialLimit(); }
    void setInitialHeightOffsetLimit(qreal value) { setInitialLimit(value); }
    qreal initialHeightOffset() const { return initialPosition(); }
    void setInitialHeightOffset(qreal value) { setInitialPosition(value); }
    qreal heightOffsetLimit() const { return limit(); }
    void setHeightOffsetLimit(qreal value) { setLimit(value); }
    qreal heightOffset() const { return position(); }
    void setHeightOffset(qreal value) { setPosition(value); }
    qreal collapsedFraction() const { return fraction(); }
    qreal overlappedFraction() const { return overlap(); }

  signals:
    void initialHeightOffsetLimitChanged();
    void initialHeightOffsetChanged();
    void heightOffsetLimitChanged();
    void heightOffsetChanged();
    void collapsedFractionChanged();
    void overlappedFractionChanged();
};

} // namespace md3e
