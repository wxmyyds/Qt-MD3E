#pragma once

#include "../Card/CardBase.h"

namespace md3e {

class OutlinedCard : public CardBase {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(QVariant border READ border WRITE setBorder NOTIFY borderChanged FINAL)

  public:
    explicit OutlinedCard(QQuickItem *parent = nullptr);
    using CardBase::border;
    using CardBase::setBorder;
};

} // namespace md3e
