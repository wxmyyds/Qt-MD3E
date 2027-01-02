#pragma once

#include "../TopAppBarDefaults/AppBarScrollBehavior.h"
#include "../TopAppBarState/TopAppBarState.h"

namespace md3e {

class TopAppBarScrollBehavior : public AppBarScrollBehavior {
    Q_OBJECT
    QML_ANONYMOUS
    Q_PROPERTY(TopAppBarState *state READ state WRITE setState NOTIFY stateChanged FINAL)
    Q_PROPERTY(bool isPinned READ isPinned CONSTANT FINAL)

  public:
    explicit TopAppBarScrollBehavior(Mode mode = EnterAlways, QObject *parent = nullptr);
    TopAppBarState *state() const { return static_cast<TopAppBarState *>(barState()); }
    void setState(TopAppBarState *state) { setBarState(state); }

  signals:
    void stateChanged();
};

class TopAppBarPinnedScrollBehavior : public TopAppBarScrollBehavior {
    Q_OBJECT
    QML_ELEMENT

  public:
    explicit TopAppBarPinnedScrollBehavior(QObject *parent = nullptr)
        : TopAppBarScrollBehavior(Pinned, parent) {}
};

class TopAppBarEnterAlwaysScrollBehavior : public TopAppBarScrollBehavior {
    Q_OBJECT
    QML_ELEMENT

  public:
    explicit TopAppBarEnterAlwaysScrollBehavior(QObject *parent = nullptr)
        : TopAppBarScrollBehavior(EnterAlways, parent) {}
};

class TopAppBarExitUntilCollapsedScrollBehavior : public TopAppBarScrollBehavior {
    Q_OBJECT
    QML_ELEMENT

  public:
    explicit TopAppBarExitUntilCollapsedScrollBehavior(QObject *parent = nullptr)
        : TopAppBarScrollBehavior(ExitUntilCollapsed, parent) {}
};

} // namespace md3e
