#include "SnackbarHostState.h"

#include "../SnackbarDuration/SnackbarDuration.h"
#include "../SnackbarResult/SnackbarResult.h"

#include <QJSEngine>

namespace md3e {

// The built-in Promise constructor calls its executor synchronously. Only the
// resolver crosses the JS boundary; the queue and completion logic are native.
class SnackbarPromiseExecutor final : public QObject {
    Q_OBJECT

  public:
    Q_INVOKABLE void capture(QJSValue resolve, QJSValue) { resolver = std::move(resolve); }
    QJSValue resolver;
};

SnackbarHostState::Request::~Request()
{
    if (data && !owner.isObject())
        data->deleteLater();
}

SnackbarHostState::RequestPtr SnackbarHostState::currentRequest() const
{
    return m_requests.isEmpty() ? nullptr : m_requests.head();
}

SnackbarData *SnackbarHostState::currentSnackbarData() const
{
    return m_requests.isEmpty() ? nullptr : m_requests.head()->data.data();
}

static bool validDuration(const QVariant &duration)
{
    switch (duration.metaType().id()) {
    case QMetaType::Int:
    case QMetaType::UInt:
    case QMetaType::Double:
    case QMetaType::Float:
    case QMetaType::LongLong:
    case QMetaType::ULongLong:
        break;
    default:
        if (!duration.metaType().flags().testFlag(QMetaType::IsEnumeration))
            return false;
    }
    const double time = duration.toDouble();
    return time == SnackbarDuration::Short || time == SnackbarDuration::Long || time == SnackbarDuration::Indefinite;
}

QJSValue SnackbarHostState::showSnackbar(const QVariant &message, const QVariant &actionLabel,
                                        bool withDismissAction, const QVariant &duration)
{
    auto *engine = qjsEngine(this);
    const auto reject = [engine](QJSValue::ErrorType type, const QString &reason) {
        if (engine)
            engine->throwError(type, reason);
        else
            qWarning().noquote() << reason;
        return QJSValue();
    };

    const auto *source = message.value<SnackbarVisuals *>();
    const QVariant label = source ? source->actionLabel() : actionLabel;
    const bool hasLabel = source ? source->hasAction() : label.isValid() && label.metaType().id() != QMetaType::Nullptr;
    if ((!source && message.metaType().id() != QMetaType::QString)
        || (hasLabel && label.metaType().id() != QMetaType::QString)) {
        return reject(QJSValue::TypeError, QStringLiteral("Expected message text and an optional action label"));
    }
    if (hasLabel) {
        const QString text = label.toString();
        if (text.trimmed().isEmpty() || text.contains(u'\r') || text.contains(u'\n')
            || text.contains(QChar::LineSeparator) || text.contains(QChar::ParagraphSeparator)) {
            return reject(QJSValue::RangeError, QStringLiteral("Expected a non-empty single-line action label"));
        }
    }
    const QVariant time = source ? QVariant(source->duration()) : duration;
    if (time.isValid() && !validDuration(time))
        return reject(QJSValue::RangeError, QStringLiteral("Invalid SnackbarDuration"));

    auto request = std::make_shared<Request>();
    QJSValue promise;
    if (engine) {
        SnackbarPromiseExecutor executor;
        QJSEngine::setObjectOwnership(&executor, QJSEngine::CppOwnership);
        const auto capture = engine->newQObject(&executor).property(QStringLiteral("capture"));
        promise = engine->globalObject().property(QStringLiteral("Promise")).callAsConstructor({capture});
        if (!executor.resolver.isCallable())
            return reject(QJSValue::TypeError, QStringLiteral("Cannot create a Snackbar promise"));
        request->resolve = std::move(executor.resolver);
    }

    auto *data = new SnackbarData;
    auto *visuals = new SnackbarVisuals(data);
    visuals->setMessage(source ? source->message() : message.toString());
    if (hasLabel)
        visuals->setActionLabel(label);
    visuals->setWithDismissAction(source ? source->withDismissAction() : withDismissAction);
    visuals->setDuration(time.isValid() ? time.toInt() : visuals->duration());
    data->setVisuals(visuals);
    data->m_complete = [state = QPointer<SnackbarHostState>(this)](bool actionPerformed) {
        if (state)
            state->finish(actionPerformed);
    };
    request->data = data;
    if (engine) {
        // QML may retain the completed data and call dismiss() again. Keep the
        // wrapper rooted while queued or presented, then let the JS owner collect it.
        QJSEngine::setObjectOwnership(data, QJSEngine::JavaScriptOwnership);
        request->owner = engine->newQObject(data);
    }
    m_requests.enqueue(request);
    if (m_requests.size() == 1)
        emit currentSnackbarDataChanged();
    return promise;
}

void SnackbarHostState::finish(bool actionPerformed)
{
    const auto request = m_requests.dequeue();
    if (request->resolve.isCallable()) {
        const int result = actionPerformed ? SnackbarResult::ActionPerformed : SnackbarResult::Dismissed;
        request->resolve.call({result});
        request->resolve = {};
    }
    emit currentSnackbarDataChanged();
}

} // namespace md3e

#include "SnackbarHostState.moc"
