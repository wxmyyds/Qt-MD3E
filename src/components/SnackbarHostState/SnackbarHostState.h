#pragma once

#include "../SnackbarData/SnackbarData.h"

#include <QJSValue>
#include <QQueue>
#include <QtQml/qqmlregistration.h>

#include <memory>

namespace md3e {

class SnackbarHostState : public QObject {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(SnackbarData *currentSnackbarData READ currentSnackbarData NOTIFY currentSnackbarDataChanged FINAL)

  public:
    explicit SnackbarHostState(QObject *parent = nullptr) : QObject(parent) {}

    SnackbarData *currentSnackbarData() const;
    Q_INVOKABLE QJSValue showSnackbar(const QVariant &message, const QVariant &actionLabel = QVariant(),
                                     bool withDismissAction = false, const QVariant &duration = QVariant());

  signals:
    void currentSnackbarDataChanged();

  private:
    // The outgoing delegate retains its snapshot until the exit animation finishes.
    friend class SnackbarHost;
    struct Request {
        QPointer<SnackbarData> data;
        QJSValue owner;
        QJSValue resolve;
        ~Request();
    };
    using RequestPtr = std::shared_ptr<Request>;
    RequestPtr currentRequest() const;
    void finish(bool actionPerformed);

    QQueue<RequestPtr> m_requests;
};

} // namespace md3e
