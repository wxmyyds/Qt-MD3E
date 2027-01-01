#pragma once

#include "../TopAppBarDefaults/AppBarScrollBehavior.h"
#include "../FloatingToolbarState/FloatingToolbarState.h"

namespace md3e {

class FloatingToolbarScrollBehavior : public AppBarScrollBehavior {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(FloatingToolbarState *state READ state WRITE setState NOTIFY stateChanged FINAL)
    Q_PROPERTY(int exitDirection READ exitDirection WRITE setExitDirection NOTIFY exitDirectionChanged REQUIRED FINAL)

  public:
    explicit FloatingToolbarScrollBehavior(QObject *parent = nullptr);
    FloatingToolbarState *state() const { return static_cast<FloatingToolbarState *>(barState()); }
    void setState(FloatingToolbarState *state) { setBarState(state); }
    int exitDirection() const { return m_direction; }
    void setExitDirection(int value);

  signals:
    void stateChanged();
    void exitDirectionChanged();

  private:
    int m_direction = 0;
};

class FloatingToolbarExitAlwaysScrollBehavior : public FloatingToolbarScrollBehavior {
    Q_OBJECT
    QML_ELEMENT

  public:
    using FloatingToolbarScrollBehavior::FloatingToolbarScrollBehavior;
};

} // namespace md3e
