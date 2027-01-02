#pragma once

#include "../TopAppBarDefaults/AppBarScrollBehavior.h"
#include "../SearchBarScrollState/SearchBarScrollState.h"

namespace md3e {

class SearchBarEnterAlwaysScrollBehavior : public AppBarScrollBehavior {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(SearchBarScrollState *scrollState READ scrollState WRITE setScrollState NOTIFY scrollStateChanged FINAL)

  public:
    explicit SearchBarEnterAlwaysScrollBehavior(QObject *parent = nullptr) : AppBarScrollBehavior(parent)
    {
        connect(this, &AppBarScrollBehavior::barStateChanged, this, &SearchBarEnterAlwaysScrollBehavior::scrollStateChanged);
        setScrollState(new SearchBarScrollState(this));
    }
    SearchBarScrollState *scrollState() const { return static_cast<SearchBarScrollState *>(barState()); }
    void setScrollState(SearchBarScrollState *state) { setBarState(state); }

  signals:
    void scrollStateChanged();
};

} // namespace md3e
