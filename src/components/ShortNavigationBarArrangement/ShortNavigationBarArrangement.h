#pragma once

#include <QObject>
#include <QtQml/qqmlregistration.h>

namespace md3e {

class ShortNavigationBarArrangement : public QObject {
    Q_OBJECT
    QML_ELEMENT

  public:
    enum Arrangement { EqualWeight = 0, Centered = 1 };
    Q_ENUM(Arrangement)
};

} // namespace md3e
