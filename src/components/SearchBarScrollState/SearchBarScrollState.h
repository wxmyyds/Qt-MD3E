#pragma once

#include "../TopAppBarDefaults/AppBarScrollState.h"

namespace md3e {

class SearchBarScrollState : public AppBarScrollState {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(qreal initialScrollOffsetLimit READ initialScrollOffsetLimit WRITE setInitialScrollOffsetLimit NOTIFY initialScrollOffsetLimitChanged FINAL)
    Q_PROPERTY(qreal initialScrollOffset READ initialScrollOffset WRITE setInitialScrollOffset NOTIFY initialScrollOffsetChanged FINAL)
    Q_PROPERTY(qreal scrollOffsetLimit READ scrollOffsetLimit WRITE setScrollOffsetLimit NOTIFY scrollOffsetLimitChanged FINAL)
    Q_PROPERTY(qreal scrollOffset READ scrollOffset WRITE setScrollOffset NOTIFY scrollOffsetChanged FINAL)

  public:
    explicit SearchBarScrollState(QObject *parent = nullptr);
    qreal initialScrollOffsetLimit() const { return initialLimit(); }
    void setInitialScrollOffsetLimit(qreal value) { setInitialLimit(value); }
    qreal initialScrollOffset() const { return initialPosition(); }
    void setInitialScrollOffset(qreal value) { setInitialPosition(value); }
    qreal scrollOffsetLimit() const { return limit(); }
    void setScrollOffsetLimit(qreal value) { setLimit(value); }
    qreal scrollOffset() const { return position(); }
    void setScrollOffset(qreal value) { setPosition(value); }

  signals:
    void initialScrollOffsetLimitChanged();
    void initialScrollOffsetChanged();
    void scrollOffsetLimitChanged();
    void scrollOffsetChanged();
};

} // namespace md3e
