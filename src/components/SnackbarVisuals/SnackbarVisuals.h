#pragma once

#include <QObject>
#include <QVariant>
#include <QtQml/qqmlregistration.h>

#include <optional>

namespace md3e {

class SnackbarVisuals : public QObject {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(QString message READ message WRITE setMessage NOTIFY messageChanged REQUIRED FINAL)
    Q_PROPERTY(QVariant actionLabel READ actionLabel WRITE setActionLabel NOTIFY actionLabelChanged FINAL)
    Q_PROPERTY(bool withDismissAction READ withDismissAction WRITE setWithDismissAction NOTIFY withDismissActionChanged FINAL)
    Q_PROPERTY(int duration READ duration WRITE setDuration NOTIFY durationChanged FINAL)

  public:
    explicit SnackbarVisuals(QObject *parent = nullptr) : QObject(parent) {}

    QString message() const { return m_message; }
    void setMessage(const QString &message);
    QVariant actionLabel() const { return m_actionLabel; }
    void setActionLabel(const QVariant &label);
    bool hasAction() const { return m_actionLabel.metaType().id() != QMetaType::Nullptr; }
    bool withDismissAction() const { return m_withDismissAction; }
    void setWithDismissAction(bool withDismissAction);
    int duration() const;
    void setDuration(int duration);

  signals:
    void messageChanged();
    void actionLabelChanged();
    void withDismissActionChanged();
    void durationChanged();

  private:
    QString m_message;
    QVariant m_actionLabel = QVariant::fromValue(nullptr);
    QMetaObject::Connection m_labelDestroyed;
    bool m_withDismissAction = false;
    std::optional<int> m_duration;
};

} // namespace md3e
