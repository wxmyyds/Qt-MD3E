#pragma once

#include "../SliderColors/SliderColors.h"
#include <QObject>
#include <QVariantMap>
#include <QtQml/qqmlregistration.h>

namespace md3e {

class SliderDefaults : public QObject {
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    Q_PROPERTY(qreal trackStopIndicatorSize READ stopSize NOTIFY trackStopIndicatorSizeChanged FINAL)
    Q_PROPERTY(qreal tickSize READ stopSize NOTIFY tickSizeChanged FINAL)

  public:
    enum Size { XSmall, Small, Medium, Large, XLarge };
    Q_ENUM(Size)
    explicit SliderDefaults(QObject *parent = nullptr);
    qreal stopSize() const { return m_size; }
    Q_INVOKABLE SliderColors *colors(const QVariantMap &overrides = {}) const;

  signals:
    void trackStopIndicatorSizeChanged();
    void tickSizeChanged();

  private:
    qreal m_size;
};

} // namespace md3e
