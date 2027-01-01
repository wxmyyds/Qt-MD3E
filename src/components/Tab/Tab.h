#pragma once

#include "TabButton.h"

namespace md3e {

class Tab : public TabButton {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(QQmlComponent *text READ text WRITE setText NOTIFY textChanged FINAL)
    Q_PROPERTY(QQmlComponent *icon READ icon WRITE setIcon NOTIFY iconChanged FINAL)
    Q_PROPERTY(QQmlComponent *content READ content WRITE setContent NOTIFY contentChanged FINAL)
  public:
    using TabButton::content;
    using TabButton::setContent;
    explicit Tab(QQuickItem *parent = nullptr) : TabButton(false, parent) {}
};

} // namespace md3e
