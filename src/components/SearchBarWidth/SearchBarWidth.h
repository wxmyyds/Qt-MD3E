#pragma once

#include <QJSValue>
#include <QObject>
#include <QVariant>
#include <QtQml/qqmlregistration.h>

namespace md3e {

class SearchBarWidth : public QObject {
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON

  public:
    enum Mode { Bounded };
    Q_ENUM(Mode)

    explicit SearchBarWidth(QObject *parent = nullptr) : QObject(parent) {}
    Q_INVOKABLE QVariant adaptive(const QJSValue &maxWidth = {}) const;
};

} // namespace md3e
