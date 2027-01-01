#pragma once

#include "../TopAppBarDefaults/AppBarScrollBehavior.h"
#include "../BottomAppBarState/BottomAppBarState.h"

namespace md3e {

class BottomAppBarScrollBehavior : public AppBarScrollBehavior {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(BottomAppBarState *state READ state WRITE setState NOTIFY stateChanged FINAL)
    Q_PROPERTY(bool isPinned READ isPinned CONSTANT FINAL)

  public:
    explicit BottomAppBarScrollBehavior(QObject *parent = nullptr);
    BottomAppBarState *state() const { return static_cast<BottomAppBarState *>(barState()); }
    void setState(BottomAppBarState *state) { setBarState(state); }

  signals:
    void stateChanged();
};

} // namespace md3e
