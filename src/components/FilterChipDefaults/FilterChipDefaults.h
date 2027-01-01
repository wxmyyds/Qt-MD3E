#pragma once

#include "../ChipShapes/ChipShapes.h"
#include "../SelectableChipColors/SelectableChipColors.h"
#include "../SelectableChipElevation/SelectableChipElevation.h"
#include "../Style/Defaults.h"

namespace md3e {

class ChipDefaults : public style::Defaults {
    Q_OBJECT
    QML_ANONYMOUS
    Q_PROPERTY(qreal height READ height NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal iconSize READ iconSize NOTIFY tokensChanged FINAL)
    Q_PROPERTY(QVariant shape READ shape NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal horizontalSpacing READ horizontalSpacing NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal compactHorizontalSpacing READ compactHorizontalSpacing NOTIFY tokensChanged FINAL)

  public:
    using style::Defaults::Defaults;
    qreal height() const { return Appearance::token("chip.height").toReal(); }
    qreal iconSize() const { return Appearance::token("chip.iconSize").toReal(); }
    QVariant shape() const { return Appearance::token("chip.radius"); }
    qreal horizontalSpacing() const { return Appearance::token("chip.horizontalSpacing").toReal(); }
    qreal compactHorizontalSpacing() const { return Appearance::token("chip.compactHorizontalSpacing").toReal(); }
    Q_INVOKABLE ChipShapes *shapes(const QVariantMap &overrides = {}) const { return style::make<ChipShapes>(overrides); }
    static QVariantMap arrangement(const QVariant &first, bool leading, bool trailing);
    static QVariantMap insets(bool input, bool avatar, bool leading, bool trailing);
    static QVariantMap border(bool enabled, bool selected, QColor normal = {}, QColor active = {}, QColor disabled = {},
                              QColor disabledActive = {}, QVariant width = {}, qreal selectedWidth = 0);
};

class FilterChipDefaults : public ChipDefaults {
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    Q_PROPERTY(QVariantMap contentPadding READ contentPadding NOTIFY tokensChanged FINAL)

  public:
    using ChipDefaults::ChipDefaults;
    QVariantMap contentPadding() const { return insets(false, false, false, false); }
    Q_INVOKABLE QVariantMap horizontalArrangement(QVariant hasLeadingIcon = false, bool hasTrailingIcon = false) const
    { return arrangement(hasLeadingIcon, false, hasTrailingIcon); }
    Q_INVOKABLE SelectableChipColors *filterChipColors(const QVariantMap &overrides = {}) const
    { return style::make<SelectableChipColors>(overrides); }
    Q_INVOKABLE SelectableChipColors *elevatedFilterChipColors(const QVariantMap &overrides = {}) const;
    Q_INVOKABLE SelectableChipColors *tonalFilterChipColors() const
    { return new SelectableChipColors(SelectableChipColors::Variant::Tonal); }
    Q_INVOKABLE SelectableChipColors *tonalElevatedFilterChipColors() const
    { return new SelectableChipColors(SelectableChipColors::Variant::ElevatedTonal); }
    Q_INVOKABLE SelectableChipElevation *filterChipElevation(const QVariantMap &overrides = {}) const;
    Q_INVOKABLE SelectableChipElevation *elevatedFilterChipElevation(const QVariantMap &overrides = {}) const;
    Q_INVOKABLE QVariantMap filterChipBorder(bool enabled = true, bool selected = false, QColor borderColor = {},
        QColor selectedBorderColor = {}, QColor disabledBorderColor = {}, QColor disabledSelectedBorderColor = {},
        QVariant borderWidth = {}, qreal selectedBorderWidth = 0) const
    { return border(enabled, selected, borderColor, selectedBorderColor, disabledBorderColor,
                    disabledSelectedBorderColor, borderWidth, selectedBorderWidth); }
};

} // namespace md3e
