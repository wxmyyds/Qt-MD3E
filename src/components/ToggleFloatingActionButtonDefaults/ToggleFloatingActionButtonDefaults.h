#pragma once

#include <QObject>
#include <QVariant>
#include <QtQml/qqmlregistration.h>

#include <functional>

namespace md3e {

class ToggleFloatingActionButtonDefaults : public QObject {
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON

  public:
    using QObject::QObject;
    using Interpolator = std::function<QVariant(qreal)>;
    static ToggleFloatingActionButtonDefaults *instance();

    Q_INVOKABLE QVariant containerColor(const QVariant &initialColor = {}, const QVariant &finalColor = {}) const;
    Q_INVOKABLE QVariant iconColor(const QVariant &initialColor = {}, const QVariant &finalColor = {}) const;
    Q_INVOKABLE QVariant containerSize(const QVariant &initialSize = {}, const QVariant &finalSize = {}) const;
    Q_INVOKABLE QVariant containerSizeMedium() const;
    Q_INVOKABLE QVariant containerSizeLarge() const;
    Q_INVOKABLE QVariant containerCornerRadius(const QVariant &initialRadius = {}, const QVariant &finalRadius = {}) const;
    Q_INVOKABLE QVariant containerCornerRadiusMedium() const;
    Q_INVOKABLE QVariant containerCornerRadiusLarge() const;
    Q_INVOKABLE QVariant iconSize(const QVariant &initialSize = {}, const QVariant &finalSize = {}) const;
    Q_INVOKABLE QVariant iconSizeMedium() const;
    Q_INVOKABLE QVariant iconSizeLarge() const;

  private:
    friend class ToggleFloatingActionButton;
    static QVariant callable(const QObject *host, Interpolator function);
    QVariant dimension(const char *initialPath, const char *finalPath, const QVariant &from = {},
                       const QVariant &to = {}, qreal factor = 1) const;
};

} // namespace md3e
