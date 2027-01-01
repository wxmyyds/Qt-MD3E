#pragma once

#include "../AlertDialog/AlertDialog.h"
#include <QtQml/qqmlregistration.h>

namespace md3e {
class BasicAlertDialog : public DialogOverlay {
    Q_OBJECT
    QML_ELEMENT
    Q_CLASSINFO("DefaultProperty", "content")
    Q_PROPERTY(QQmlListProperty<QObject> content READ content FINAL)
  public:
    explicit BasicAlertDialog(QQuickItem *parent = nullptr);
    QQmlListProperty<QObject> content() { return message::data(m_popup->contentItem()); }
  private:
    QSizeF layout(qreal maximumWidth) override;
};
} // namespace md3e
