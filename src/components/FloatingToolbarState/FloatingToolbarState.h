#pragma once

#include "../TopAppBarDefaults/AppBarScrollState.h"

namespace md3e {

class FloatingToolbarState : public AppBarScrollState {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(qreal initialOffsetLimit READ initialOffsetLimit WRITE setInitialOffsetLimit NOTIFY initialOffsetLimitChanged FINAL)
    Q_PROPERTY(qreal initialOffset READ initialOffset WRITE setInitialOffset NOTIFY initialOffsetChanged FINAL)
    Q_PROPERTY(qreal offsetLimit READ offsetLimit WRITE setOffsetLimit NOTIFY offsetLimitChanged FINAL)
    Q_PROPERTY(qreal offset READ offset WRITE setOffset NOTIFY offsetChanged FINAL)

  public:
    explicit FloatingToolbarState(QObject *parent = nullptr);
    qreal initialOffsetLimit() const { return initialLimit(); }
    void setInitialOffsetLimit(qreal value) { setInitialLimit(value); }
    qreal initialOffset() const { return initialPosition(); }
    void setInitialOffset(qreal value) { setInitialPosition(value); }
    qreal offsetLimit() const { return limit(); }
    void setOffsetLimit(qreal value) { setLimit(value); }
    qreal offset() const { return position(); }
    void setOffset(qreal value) { setPosition(value); }

  signals:
    void initialOffsetLimitChanged();
    void initialOffsetChanged();
    void offsetLimitChanged();
    void offsetChanged();
};

} // namespace md3e
