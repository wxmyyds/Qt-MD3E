#pragma once

#include "../SnackbarVisuals/SnackbarVisuals.h"

#include <QObject>
#include <QPointer>
#include <QtQml/qqmlregistration.h>

#include <functional>

namespace md3e {

class SnackbarData : public QObject {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(SnackbarVisuals *visuals READ visuals WRITE setVisuals NOTIFY visualsChanged REQUIRED FINAL)

  public:
    explicit SnackbarData(QObject *parent = nullptr) : QObject(parent) {}

    SnackbarVisuals *visuals() const { return m_visuals; }
    void setVisuals(SnackbarVisuals *visuals);

    Q_INVOKABLE void performAction() { finish(true); }
    Q_INVOKABLE void dismiss() { finish(false); }

  signals:
    void visualsChanged();

  private:
    friend class SnackbarHostState;
    void finish(bool actionPerformed);

    QPointer<SnackbarVisuals> m_visuals;
    QMetaObject::Connection m_visualsDestroyed;
    std::function<void(bool)> m_complete;
};

} // namespace md3e
