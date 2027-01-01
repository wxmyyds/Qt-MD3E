#pragma once

#include "../SearchBar/SearchOverlay.h"

namespace md3e {

class ExpandedDockedSearchBar : public SearchOverlay {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(qreal shape READ shape WRITE setShape RESET resetShape NOTIFY shapeChanged FINAL)

  public:
    explicit ExpandedDockedSearchBar(QQuickItem *parent = nullptr)
        : SearchOverlay(Connected, parent) {}
};

} // namespace md3e
