#pragma once

#include "../FilterChip/SelectableChipBase.h"

namespace md3e {

class InputChip : public SelectableChipBase {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(QQmlComponent *avatar READ avatar WRITE setAvatar NOTIFY avatarChanged FINAL)

  public:
    using SelectableChipBase::avatar;
    using SelectableChipBase::setAvatar;
    explicit InputChip(QQuickItem *parent = nullptr) : SelectableChipBase(Input, parent) {}
};

} // namespace md3e
