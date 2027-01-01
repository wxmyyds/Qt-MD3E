#pragma once

#include "../ModalBottomSheetProperties/ModalBottomSheetProperties.h"
#include "../Style/Defaults.h"

namespace md3e {

class ModalBottomSheetDefaults : public style::Defaults {
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    Q_PROPERTY(md3e::ModalBottomSheetProperties *properties READ properties CONSTANT FINAL)

  public:
    using style::Defaults::Defaults;
    static ModalBottomSheetDefaults *instance()
    {
        static ModalBottomSheetDefaults defaults;
        return &defaults;
    }
    ModalBottomSheetProperties * properties() const { return &m_properties; }

  private:
    mutable ModalBottomSheetProperties m_properties{this};
};

} // namespace md3e
