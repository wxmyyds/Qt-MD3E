#pragma once

#include <QObject>
#include <QtQml/qqmlregistration.h>

namespace md3e {
class ModalWideNavigationRailProperties : public QObject {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(bool shouldDismissOnBackPress READ shouldDismissOnBackPress WRITE setShouldDismissOnBackPress NOTIFY shouldDismissOnBackPressChanged FINAL)
    Q_PROPERTY(bool shouldDismissOnClickOutside READ shouldDismissOnClickOutside WRITE setShouldDismissOnClickOutside NOTIFY shouldDismissOnClickOutsideChanged FINAL)
  public:
    explicit ModalWideNavigationRailProperties(QObject *parent = nullptr);
    bool shouldDismissOnBackPress() const { return m_shouldDismissOnBackPress; }
    void setShouldDismissOnBackPress(bool value)
    {
        if (m_shouldDismissOnBackPress == value)
            return;
        m_shouldDismissOnBackPress = value;
        emit shouldDismissOnBackPressChanged();
    }
    bool shouldDismissOnClickOutside() const { return m_shouldDismissOnClickOutside; }
    void setShouldDismissOnClickOutside(bool value)
    {
        if (m_shouldDismissOnClickOutside == value)
            return;
        m_shouldDismissOnClickOutside = value;
        emit shouldDismissOnClickOutsideChanged();
    }
  signals:
    void shouldDismissOnBackPressChanged();
    void shouldDismissOnClickOutsideChanged();
  private:
    bool m_shouldDismissOnBackPress = true;
    bool m_shouldDismissOnClickOutside = true;
};
} // namespace md3e
