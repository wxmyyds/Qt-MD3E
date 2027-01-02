#pragma once

#include "../FilterChipDefaults/FilterChipDefaults.h"

namespace md3e {

class InputChipDefaults : public ChipDefaults {
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    Q_PROPERTY(qreal avatarSize READ avatarSize NOTIFY tokensChanged FINAL)

  public:
    using ChipDefaults::ChipDefaults;
    qreal avatarSize() const { return Appearance::token("chip.avatarSize").toReal(); }
    Q_INVOKABLE QVariantMap horizontalArrangement(QVariant hasAvatar = false, bool hasLeadingIcon = false,
                                                  bool hasTrailingIcon = false) const
    { return arrangement(hasAvatar, hasLeadingIcon, hasTrailingIcon); }
    Q_INVOKABLE QVariantMap contentPadding(bool hasAvatar, bool hasLeadingIcon, bool hasTrailingIcon) const
    { return insets(true, hasAvatar, hasLeadingIcon, hasTrailingIcon); }
    Q_INVOKABLE SelectableChipColors *inputChipColors(const QVariantMap &overrides = {}) const
    { return style::make<SelectableChipColors>(overrides); }
    Q_INVOKABLE SelectableChipColors *tonalInputChipColors() const
    { return new SelectableChipColors(SelectableChipColors::Variant::Tonal); }
    Q_INVOKABLE SelectableChipElevation *inputChipElevation(const QVariantMap &overrides = {}) const
    { return style::make<SelectableChipElevation>(overrides); }
    Q_INVOKABLE QVariantMap inputChipBorder(bool enabled = true, bool selected = false, QColor borderColor = {},
        QColor selectedBorderColor = {}, QColor disabledBorderColor = {}, QColor disabledSelectedBorderColor = {},
        QVariant borderWidth = {}, qreal selectedBorderWidth = 0) const
    { return border(enabled, selected, borderColor, selectedBorderColor, disabledBorderColor,
                    disabledSelectedBorderColor, borderWidth, selectedBorderWidth); }
};

} // namespace md3e
