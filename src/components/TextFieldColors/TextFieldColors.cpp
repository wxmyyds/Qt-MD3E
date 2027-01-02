#include "TextFieldColors.h"
#include "../Button/ButtonStyle.h"

namespace md3e {

TextFieldColors::TextFieldColors(QObject *parent) : TextFieldColors(Variant::Filled, parent)
{
}

TextFieldColors::TextFieldColors(Variant variant, QObject *parent)
    : QObject(parent), m_tonal(variant == Variant::TonalFilled || variant == Variant::TonalOutlined)
{
    m__outlined.update(variant == Variant::Outlined || variant == Variant::TonalOutlined);
    connect(Appearance::instance(), &Appearance::tokensChanged, this, &TextFieldColors::refresh);
    refresh();
}

void TextFieldColors::refresh()
{
    if (m__disabledInk.followsTheme() && m__disabledInk.update(ColorPalette::applyAlpha(Appearance::token("textField.disabledColor").value<QColor>(), Appearance::token("textField.disabledOpacity").toReal())))
        emit _disabledInkChanged();
    if (m__disabledOutline.followsTheme() && m__disabledOutline.update(ColorPalette::applyAlpha(Appearance::token("textField.disabledColor").value<QColor>(), Appearance::token("textField.disabledOutlineOpacity").toReal())))
        emit _disabledOutlineChanged();
    if (m__disabledFill.followsTheme() && m__disabledFill.update(ColorPalette::applyAlpha(Appearance::token("textField.disabledColor").value<QColor>(), Appearance::token("textField.disabledContainerOpacity").toReal())))
        emit _disabledFillChanged();
    if (m_focusedTextColor.followsTheme() && m_focusedTextColor.update(Appearance::token("textField.inputColor").value<QColor>()))
        emit focusedTextColorChanged();
    if (m_unfocusedTextColor.followsTheme() && m_unfocusedTextColor.update(Appearance::token("textField.inputColor").value<QColor>()))
        emit unfocusedTextColorChanged();
    if (m_disabledTextColor.followsTheme() && m_disabledTextColor.update(_disabledInk()))
        emit disabledTextColorChanged();
    if (m_errorTextColor.followsTheme() && m_errorTextColor.update(Appearance::token("textField.inputColor").value<QColor>()))
        emit errorTextColorChanged();

    const bool outlined = _outlined();
    const bool tonalFilled = m_tonal && !outlined;
    const QColor transparent(Qt::transparent);
    const auto container = outlined ? transparent
        : Appearance::token(m_tonal ? "textField.containerColor" : "textField.filledContainerColor").value<QColor>();
    const auto disabledContainer = tonalFilled
        ? ColorPalette::applyAlpha(Appearance::token("textField.disabledColor").value<QColor>(), 0.1)
        : (outlined ? transparent : _disabledFill());
    const auto errorContainer = tonalFilled ? Appearance::token("textField.errorContainerColor").value<QColor>() : container;
    if (m_focusedContainerColor.followsTheme() && m_focusedContainerColor.update(container))
        emit focusedContainerColorChanged();
    if (m_unfocusedContainerColor.followsTheme() && m_unfocusedContainerColor.update(container))
        emit unfocusedContainerColorChanged();
    if (m_disabledContainerColor.followsTheme() && m_disabledContainerColor.update(disabledContainer))
        emit disabledContainerColorChanged();
    if (m_errorContainerColor.followsTheme() && m_errorContainerColor.update(errorContainer))
        emit errorContainerColorChanged();

    const auto error = Appearance::token("textField.errorColor").value<QColor>();
    const auto tonalIndicator = m_tonal && outlined ? Appearance::token("textField.outlineColor").value<QColor>() : transparent;
    const auto focusedIndicator = m_tonal ? tonalIndicator : Appearance::token("textField.focusedIndicatorColor").value<QColor>();
    const auto unfocusedIndicator = m_tonal ? tonalIndicator
        : Appearance::token(outlined ? "textField.outlinedBorderColor" : "textField.unfocusedIndicatorColor").value<QColor>();
    const auto disabledIndicator = outlined && !m_tonal ? _disabledOutline() : _disabledInk();
    if (m_focusedIndicatorColor.followsTheme() && m_focusedIndicatorColor.update(focusedIndicator))
        emit focusedIndicatorColorChanged();
    if (m_unfocusedIndicatorColor.followsTheme() && m_unfocusedIndicatorColor.update(unfocusedIndicator))
        emit unfocusedIndicatorColorChanged();
    if (m_disabledIndicatorColor.followsTheme() && m_disabledIndicatorColor.update(tonalFilled ? transparent : disabledIndicator))
        emit disabledIndicatorColorChanged();
    if (m_errorIndicatorColor.followsTheme() && m_errorIndicatorColor.update(tonalFilled ? transparent : error))
        emit errorIndicatorColorChanged();

    if (m_focusedLeadingIconColor.followsTheme() && m_focusedLeadingIconColor.update(Appearance::token("textField.supportingColor").value<QColor>()))
        emit focusedLeadingIconColorChanged();
    if (m_unfocusedLeadingIconColor.followsTheme() && m_unfocusedLeadingIconColor.update(Appearance::token("textField.supportingColor").value<QColor>()))
        emit unfocusedLeadingIconColorChanged();
    if (m_disabledLeadingIconColor.followsTheme() && m_disabledLeadingIconColor.update(_disabledInk()))
        emit disabledLeadingIconColorChanged();
    if (m_errorLeadingIconColor.followsTheme() && m_errorLeadingIconColor.update(Appearance::token("textField.supportingColor").value<QColor>()))
        emit errorLeadingIconColorChanged();
    if (m_focusedTrailingIconColor.followsTheme() && m_focusedTrailingIconColor.update(Appearance::token("textField.supportingColor").value<QColor>()))
        emit focusedTrailingIconColorChanged();
    if (m_unfocusedTrailingIconColor.followsTheme() && m_unfocusedTrailingIconColor.update(Appearance::token("textField.supportingColor").value<QColor>()))
        emit unfocusedTrailingIconColorChanged();
    if (m_disabledTrailingIconColor.followsTheme() && m_disabledTrailingIconColor.update(_disabledInk()))
        emit disabledTrailingIconColorChanged();
    const auto errorContent = tonalFilled ? Appearance::token("textField.errorContentColor").value<QColor>() : error;
    if (m_errorTrailingIconColor.followsTheme() && m_errorTrailingIconColor.update(errorContent))
        emit errorTrailingIconColorChanged();
    if (m_focusedLabelColor.followsTheme() && m_focusedLabelColor.update(
            Appearance::token(m_tonal ? "textField.supportingColor" : "textField.focusedLabelColor").value<QColor>()))
        emit focusedLabelColorChanged();
    if (m_unfocusedLabelColor.followsTheme() && m_unfocusedLabelColor.update(Appearance::token("textField.supportingColor").value<QColor>()))
        emit unfocusedLabelColorChanged();
    if (m_disabledLabelColor.followsTheme() && m_disabledLabelColor.update(_disabledInk()))
        emit disabledLabelColorChanged();
    if (m_errorLabelColor.followsTheme() && m_errorLabelColor.update(errorContent))
        emit errorLabelColorChanged();
    if (m_focusedPlaceholderColor.followsTheme() && m_focusedPlaceholderColor.update(Appearance::token("textField.supportingColor").value<QColor>()))
        emit focusedPlaceholderColorChanged();
    if (m_unfocusedPlaceholderColor.followsTheme() && m_unfocusedPlaceholderColor.update(Appearance::token("textField.supportingColor").value<QColor>()))
        emit unfocusedPlaceholderColorChanged();
    if (m_disabledPlaceholderColor.followsTheme() && m_disabledPlaceholderColor.update(_disabledInk()))
        emit disabledPlaceholderColorChanged();
    if (m_errorPlaceholderColor.followsTheme() && m_errorPlaceholderColor.update(Appearance::token("textField.supportingColor").value<QColor>()))
        emit errorPlaceholderColorChanged();
    if (m_focusedSupportingTextColor.followsTheme() && m_focusedSupportingTextColor.update(Appearance::token("textField.supportingColor").value<QColor>()))
        emit focusedSupportingTextColorChanged();
    if (m_unfocusedSupportingTextColor.followsTheme() && m_unfocusedSupportingTextColor.update(Appearance::token("textField.supportingColor").value<QColor>()))
        emit unfocusedSupportingTextColorChanged();
    if (m_disabledSupportingTextColor.followsTheme() && m_disabledSupportingTextColor.update(_disabledInk()))
        emit disabledSupportingTextColorChanged();
    if (m_errorSupportingTextColor.followsTheme() && m_errorSupportingTextColor.update(error))
        emit errorSupportingTextColorChanged();
    if (m_focusedPrefixColor.followsTheme() && m_focusedPrefixColor.update(Appearance::token("textField.supportingColor").value<QColor>()))
        emit focusedPrefixColorChanged();
    if (m_unfocusedPrefixColor.followsTheme() && m_unfocusedPrefixColor.update(Appearance::token("textField.supportingColor").value<QColor>()))
        emit unfocusedPrefixColorChanged();
    if (m_disabledPrefixColor.followsTheme() && m_disabledPrefixColor.update(_disabledInk()))
        emit disabledPrefixColorChanged();
    if (m_errorPrefixColor.followsTheme() && m_errorPrefixColor.update(Appearance::token("textField.supportingColor").value<QColor>()))
        emit errorPrefixColorChanged();
    if (m_focusedSuffixColor.followsTheme() && m_focusedSuffixColor.update(Appearance::token("textField.supportingColor").value<QColor>()))
        emit focusedSuffixColorChanged();
    if (m_unfocusedSuffixColor.followsTheme() && m_unfocusedSuffixColor.update(Appearance::token("textField.supportingColor").value<QColor>()))
        emit unfocusedSuffixColorChanged();
    if (m_disabledSuffixColor.followsTheme() && m_disabledSuffixColor.update(_disabledInk()))
        emit disabledSuffixColorChanged();
    if (m_errorSuffixColor.followsTheme() && m_errorSuffixColor.update(Appearance::token("textField.supportingColor").value<QColor>()))
        emit errorSuffixColorChanged();
    if (m_cursorColor.followsTheme() && m_cursorColor.update(Appearance::token("textField.cursorColor").value<QColor>()))
        emit cursorColorChanged();
    if (m_errorCursorColor.followsTheme() && m_errorCursorColor.update(error))
        emit errorCursorColorChanged();
    if (m_textSelectionColors.followsTheme() && m_textSelectionColors.update(QVariantMap{{QStringLiteral("backgroundColor"), Appearance::token("textField.selectionColor")},
                       {QStringLiteral("handleColor"), Appearance::token("textField.cursorColor")}}))
        emit textSelectionColorsChanged();
}

void TextFieldColors::set_outlined(bool value)
{
    if (!m__outlined.assign(value))
        return;
    refresh();
    emit _outlinedChanged();
}

void TextFieldColors::setFocusedTextColor(QColor value)
{
    if (!m_focusedTextColor.assign(value))
        return;
    emit focusedTextColorChanged();
}

void TextFieldColors::setUnfocusedTextColor(QColor value)
{
    if (!m_unfocusedTextColor.assign(value))
        return;
    emit unfocusedTextColorChanged();
}

void TextFieldColors::setDisabledTextColor(QColor value)
{
    if (!m_disabledTextColor.assign(value))
        return;
    emit disabledTextColorChanged();
}

void TextFieldColors::setErrorTextColor(QColor value)
{
    if (!m_errorTextColor.assign(value))
        return;
    emit errorTextColorChanged();
}

void TextFieldColors::setFocusedContainerColor(QColor value)
{
    if (!m_focusedContainerColor.assign(value))
        return;
    emit focusedContainerColorChanged();
}

void TextFieldColors::setUnfocusedContainerColor(QColor value)
{
    if (!m_unfocusedContainerColor.assign(value))
        return;
    emit unfocusedContainerColorChanged();
}

void TextFieldColors::setDisabledContainerColor(QColor value)
{
    if (!m_disabledContainerColor.assign(value))
        return;
    emit disabledContainerColorChanged();
}

void TextFieldColors::setErrorContainerColor(QColor value)
{
    if (!m_errorContainerColor.assign(value))
        return;
    emit errorContainerColorChanged();
}

void TextFieldColors::setFocusedIndicatorColor(QColor value)
{
    if (!m_focusedIndicatorColor.assign(value))
        return;
    emit focusedIndicatorColorChanged();
}

void TextFieldColors::setUnfocusedIndicatorColor(QColor value)
{
    if (!m_unfocusedIndicatorColor.assign(value))
        return;
    emit unfocusedIndicatorColorChanged();
}

void TextFieldColors::setDisabledIndicatorColor(QColor value)
{
    if (!m_disabledIndicatorColor.assign(value))
        return;
    emit disabledIndicatorColorChanged();
}

void TextFieldColors::setErrorIndicatorColor(QColor value)
{
    if (!m_errorIndicatorColor.assign(value))
        return;
    emit errorIndicatorColorChanged();
}

void TextFieldColors::setFocusedLeadingIconColor(QColor value)
{
    if (!m_focusedLeadingIconColor.assign(value))
        return;
    emit focusedLeadingIconColorChanged();
}

void TextFieldColors::setUnfocusedLeadingIconColor(QColor value)
{
    if (!m_unfocusedLeadingIconColor.assign(value))
        return;
    emit unfocusedLeadingIconColorChanged();
}

void TextFieldColors::setDisabledLeadingIconColor(QColor value)
{
    if (!m_disabledLeadingIconColor.assign(value))
        return;
    emit disabledLeadingIconColorChanged();
}

void TextFieldColors::setErrorLeadingIconColor(QColor value)
{
    if (!m_errorLeadingIconColor.assign(value))
        return;
    emit errorLeadingIconColorChanged();
}

void TextFieldColors::setFocusedTrailingIconColor(QColor value)
{
    if (!m_focusedTrailingIconColor.assign(value))
        return;
    emit focusedTrailingIconColorChanged();
}

void TextFieldColors::setUnfocusedTrailingIconColor(QColor value)
{
    if (!m_unfocusedTrailingIconColor.assign(value))
        return;
    emit unfocusedTrailingIconColorChanged();
}

void TextFieldColors::setDisabledTrailingIconColor(QColor value)
{
    if (!m_disabledTrailingIconColor.assign(value))
        return;
    emit disabledTrailingIconColorChanged();
}

void TextFieldColors::setErrorTrailingIconColor(QColor value)
{
    if (!m_errorTrailingIconColor.assign(value))
        return;
    emit errorTrailingIconColorChanged();
}

void TextFieldColors::setFocusedLabelColor(QColor value)
{
    if (!m_focusedLabelColor.assign(value))
        return;
    emit focusedLabelColorChanged();
}

void TextFieldColors::setUnfocusedLabelColor(QColor value)
{
    if (!m_unfocusedLabelColor.assign(value))
        return;
    emit unfocusedLabelColorChanged();
}

void TextFieldColors::setDisabledLabelColor(QColor value)
{
    if (!m_disabledLabelColor.assign(value))
        return;
    emit disabledLabelColorChanged();
}

void TextFieldColors::setErrorLabelColor(QColor value)
{
    if (!m_errorLabelColor.assign(value))
        return;
    emit errorLabelColorChanged();
}

void TextFieldColors::setFocusedPlaceholderColor(QColor value)
{
    if (!m_focusedPlaceholderColor.assign(value))
        return;
    emit focusedPlaceholderColorChanged();
}

void TextFieldColors::setUnfocusedPlaceholderColor(QColor value)
{
    if (!m_unfocusedPlaceholderColor.assign(value))
        return;
    emit unfocusedPlaceholderColorChanged();
}

void TextFieldColors::setDisabledPlaceholderColor(QColor value)
{
    if (!m_disabledPlaceholderColor.assign(value))
        return;
    emit disabledPlaceholderColorChanged();
}

void TextFieldColors::setErrorPlaceholderColor(QColor value)
{
    if (!m_errorPlaceholderColor.assign(value))
        return;
    emit errorPlaceholderColorChanged();
}

void TextFieldColors::setFocusedSupportingTextColor(QColor value)
{
    if (!m_focusedSupportingTextColor.assign(value))
        return;
    emit focusedSupportingTextColorChanged();
}

void TextFieldColors::setUnfocusedSupportingTextColor(QColor value)
{
    if (!m_unfocusedSupportingTextColor.assign(value))
        return;
    emit unfocusedSupportingTextColorChanged();
}

void TextFieldColors::setDisabledSupportingTextColor(QColor value)
{
    if (!m_disabledSupportingTextColor.assign(value))
        return;
    emit disabledSupportingTextColorChanged();
}

void TextFieldColors::setErrorSupportingTextColor(QColor value)
{
    if (!m_errorSupportingTextColor.assign(value))
        return;
    emit errorSupportingTextColorChanged();
}

void TextFieldColors::setFocusedPrefixColor(QColor value)
{
    if (!m_focusedPrefixColor.assign(value))
        return;
    emit focusedPrefixColorChanged();
}

void TextFieldColors::setUnfocusedPrefixColor(QColor value)
{
    if (!m_unfocusedPrefixColor.assign(value))
        return;
    emit unfocusedPrefixColorChanged();
}

void TextFieldColors::setDisabledPrefixColor(QColor value)
{
    if (!m_disabledPrefixColor.assign(value))
        return;
    emit disabledPrefixColorChanged();
}

void TextFieldColors::setErrorPrefixColor(QColor value)
{
    if (!m_errorPrefixColor.assign(value))
        return;
    emit errorPrefixColorChanged();
}

void TextFieldColors::setFocusedSuffixColor(QColor value)
{
    if (!m_focusedSuffixColor.assign(value))
        return;
    emit focusedSuffixColorChanged();
}

void TextFieldColors::setUnfocusedSuffixColor(QColor value)
{
    if (!m_unfocusedSuffixColor.assign(value))
        return;
    emit unfocusedSuffixColorChanged();
}

void TextFieldColors::setDisabledSuffixColor(QColor value)
{
    if (!m_disabledSuffixColor.assign(value))
        return;
    emit disabledSuffixColorChanged();
}

void TextFieldColors::setErrorSuffixColor(QColor value)
{
    if (!m_errorSuffixColor.assign(value))
        return;
    emit errorSuffixColorChanged();
}

void TextFieldColors::setCursorColor(QColor value)
{
    if (!m_cursorColor.assign(value))
        return;
    emit cursorColorChanged();
}

void TextFieldColors::setErrorCursorColor(QColor value)
{
    if (!m_errorCursorColor.assign(value))
        return;
    emit errorCursorColorChanged();
}

void TextFieldColors::setTextSelectionColors(QVariant value)
{
    if (!m_textSelectionColors.assign(this, button::value(value), &TextFieldColors::textSelectionColorsChanged))
        return;
    emit textSelectionColorsChanged();
}

TextFieldColors *TextFieldColors::copy(const QVariantMap &overrides) const
{
    auto *result = new TextFieldColors;
    style::copyProperties(this, result, overrides);
    return result;
}

} // namespace md3e
