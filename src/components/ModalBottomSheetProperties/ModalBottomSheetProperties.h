#pragma once

#include <QObject>
#include <QtQml/qqmlregistration.h>

namespace md3e {

class ModalBottomSheetProperties : public QObject {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(bool shouldDismissOnBackPress READ shouldDismissOnBackPress WRITE setShouldDismissOnBackPress
               NOTIFY shouldDismissOnBackPressChanged FINAL)
    Q_PROPERTY(bool shouldDismissOnClickOutside READ shouldDismissOnClickOutside WRITE setShouldDismissOnClickOutside
               NOTIFY shouldDismissOnClickOutsideChanged FINAL)
  public:
    using QObject::QObject;
    bool shouldDismissOnBackPress() const { return m_back; }
    void setShouldDismissOnBackPress(bool value);
    bool shouldDismissOnClickOutside() const { return m_outside; }
    void setShouldDismissOnClickOutside(bool value);
  signals:
    void shouldDismissOnBackPressChanged();
    void shouldDismissOnClickOutsideChanged();
  private:
    bool m_back = true, m_outside = true;
};

} // namespace md3e
