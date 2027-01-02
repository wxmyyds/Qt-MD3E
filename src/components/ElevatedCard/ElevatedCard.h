#pragma once

#include "../Card/CardBase.h"

namespace md3e {

class ElevatedCard : public CardBase {
    Q_OBJECT
    QML_ELEMENT

  public:
    explicit ElevatedCard(QQuickItem *parent = nullptr);
};

} // namespace md3e
