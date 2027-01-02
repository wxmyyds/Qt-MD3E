#pragma once

#include <QObject>
#include <QVariantMap>
#include <QtQml/qqmlregistration.h>

namespace md3e {

class TextFieldLabelPosition : public QObject {
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON

  public:
    using QObject::QObject;
    Q_INVOKABLE static QVariantMap inside(bool isAlwaysMinimized = false, int minimizedAlignment = Qt::AlignLeft,
                                          int expandedAlignment = Qt::AlignLeft);
    Q_INVOKABLE static QVariantMap cutout(bool isAlwaysMinimized = false, int minimizedAlignment = Qt::AlignLeft,
                                          int expandedAlignment = Qt::AlignLeft);
    Q_INVOKABLE static QVariantMap above(int alignment = Qt::AlignLeft);
};

} // namespace md3e
