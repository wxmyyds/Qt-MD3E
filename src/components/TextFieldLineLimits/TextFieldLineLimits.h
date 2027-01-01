#pragma once

#include <QObject>
#include <QVariantMap>
#include <QtQml/qqmlregistration.h>

namespace md3e {

class TextFieldLineLimits : public QObject {
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON

  public:
    using QObject::QObject;
    enum Limits { SingleLine, Default };
    Q_ENUM(Limits)
    Q_INVOKABLE QVariantMap multiLine(const QVariant &minHeightInLines = 1,
                                      const QVariant &maxHeightInLines = 2147483647) const;
};

} // namespace md3e
