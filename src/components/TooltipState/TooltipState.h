#pragma once

#include <QObject>
#include <QtQml/qqmlregistration.h>

namespace md3e {

class TooltipState : public QObject {
    Q_OBJECT
    QML_ELEMENT

    Q_PROPERTY(bool initialIsVisible READ initialIsVisible WRITE setInitialIsVisible NOTIFY initialIsVisibleChanged FINAL)
    Q_PROPERTY(bool isPersistent READ isPersistent WRITE setIsPersistent NOTIFY isPersistentChanged FINAL)
    Q_PROPERTY(bool isVisible READ isVisible WRITE setIsVisible NOTIFY isVisibleChanged FINAL)

  public:
    explicit TooltipState(QObject *parent = nullptr) : QObject(parent) {}

    bool initialIsVisible() const { return m_initialIsVisible; }
    void setInitialIsVisible(bool visible);
    bool isPersistent() const { return m_isPersistent; }
    void setIsPersistent(bool persistent);
    bool isVisible() const { return m_isVisible; }
    void setIsVisible(bool visible);

    Q_INVOKABLE void show() { setIsVisible(true); }
    Q_INVOKABLE void dismiss() { setIsVisible(false); }

  signals:
    void initialIsVisibleChanged();
    void isPersistentChanged();
    void isVisibleChanged();

  private:
    bool m_initialIsVisible = false;
    bool m_isPersistent = false;
    bool m_isVisible = false;
    bool m_followsInitial = true;
};

} // namespace md3e
