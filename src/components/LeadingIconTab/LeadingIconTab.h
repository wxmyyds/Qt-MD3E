#pragma once

#include "../Tab/TabButton.h"

namespace md3e {

class LeadingIconTab : public TabButton {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(QQmlComponent *text READ text WRITE setText NOTIFY textChanged REQUIRED FINAL)
    Q_PROPERTY(QQmlComponent *icon READ icon WRITE setIcon NOTIFY iconChanged REQUIRED FINAL)
  public:
    explicit LeadingIconTab(QQuickItem *parent = nullptr) : TabButton(true, parent) {}
};

} // namespace md3e
