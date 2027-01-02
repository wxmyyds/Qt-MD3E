#include "SnackbarVisuals.h"

#include "../SnackbarDuration/SnackbarDuration.h"

namespace md3e {

void SnackbarVisuals::setMessage(const QString &message)
{
    if (m_message == message)
        return;
    m_message = message;
    emit messageChanged();
}

void SnackbarVisuals::setActionLabel(const QVariant &label)
{
    if (m_actionLabel.metaType() == label.metaType() && m_actionLabel == label)
        return;
    const int previous = duration();
    disconnect(m_labelDestroyed);
    m_actionLabel = label;
    // QML can assign a QObject before showSnackbar validates the label.
    // QVariant holds a raw pointer, not a weak reference.
    if (auto *object = label.value<QObject *>()) {
        m_labelDestroyed = connect(object, &QObject::destroyed, this, [this] {
            setActionLabel(QVariant::fromValue(nullptr));
        });
    }
    emit actionLabelChanged();
    if (previous != duration())
        emit durationChanged();
}

void SnackbarVisuals::setWithDismissAction(bool withDismissAction)
{
    if (m_withDismissAction == withDismissAction)
        return;
    m_withDismissAction = withDismissAction;
    emit withDismissActionChanged();
}

int SnackbarVisuals::duration() const
{
    return m_duration.value_or(hasAction() ? SnackbarDuration::Indefinite : SnackbarDuration::Short);
}

void SnackbarVisuals::setDuration(int value)
{
    // An explicit duration takes precedence even if it matches the current default.
    const int previous = duration();
    m_duration = value;
    if (value != previous)
        emit durationChanged();
}

} // namespace md3e
