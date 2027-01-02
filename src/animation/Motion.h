#pragma once

#include "Appearance.h"

namespace md3e {

class Motion : public QObject {
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    Q_PROPERTY(QObject *curves READ curves CONSTANT FINAL)
    Q_PROPERTY(QObject *durations READ durations CONSTANT FINAL)
    Q_PROPERTY(QObject *animation READ animation CONSTANT FINAL)
    Q_PROPERTY(QObject *interaction READ interaction CONSTANT FINAL)

  public:
    QObject *curves() const { return Appearance::instance()->curves(); }
    QObject *durations() const { return Appearance::instance()->durations(); }
    QObject *animation() const { return Appearance::instance()->animation(); }
    QObject *interaction() const { return Appearance::instance()->interaction(); }
};

} // namespace md3e
