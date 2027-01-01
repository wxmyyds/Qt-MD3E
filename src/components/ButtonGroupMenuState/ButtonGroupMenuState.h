#pragma once

#include <QObject>
#include <QtQml/qqmlregistration.h>

namespace md3e {

class ButtonGroupMenuState : public QObject {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(bool initialIsExpanded READ initialIsExpanded WRITE setInitialIsExpanded NOTIFY initialIsExpandedChanged FINAL)
    Q_PROPERTY(bool isExpanded READ isExpanded WRITE setIsExpanded NOTIFY isExpandedChanged FINAL)

  public:
    explicit ButtonGroupMenuState(QObject *parent = nullptr) : QObject(parent) {}
    bool initialIsExpanded() const { return m_initial; }
    void setInitialIsExpanded(bool expanded);
    bool isExpanded() const { return m_expanded; }
    void setIsExpanded(bool expanded);
    Q_INVOKABLE void show() { setIsExpanded(true); }
    Q_INVOKABLE void dismiss() { setIsExpanded(false); }

  signals:
    void initialIsExpandedChanged();
    void isExpandedChanged();

  private:
    bool m_initial = false;
    bool m_expanded = false;
    bool m_explicit = false;
};

} // namespace md3e
