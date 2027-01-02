#pragma once

#include "../Button/ButtonReference.h"
#include "../Style/StyleValues.h"

namespace md3e {

class TextFieldColors : public QObject {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(bool _outlined READ _outlined WRITE set_outlined NOTIFY _outlinedChanged FINAL)
    Q_PROPERTY(QColor _disabledInk READ _disabledInk NOTIFY _disabledInkChanged FINAL)
    Q_PROPERTY(QColor _disabledOutline READ _disabledOutline NOTIFY _disabledOutlineChanged FINAL)
    Q_PROPERTY(QColor _disabledFill READ _disabledFill NOTIFY _disabledFillChanged FINAL)
    Q_PROPERTY(QColor focusedTextColor READ focusedTextColor WRITE setFocusedTextColor NOTIFY focusedTextColorChanged FINAL)
    Q_PROPERTY(QColor unfocusedTextColor READ unfocusedTextColor WRITE setUnfocusedTextColor NOTIFY unfocusedTextColorChanged FINAL)
    Q_PROPERTY(QColor disabledTextColor READ disabledTextColor WRITE setDisabledTextColor NOTIFY disabledTextColorChanged FINAL)
    Q_PROPERTY(QColor errorTextColor READ errorTextColor WRITE setErrorTextColor NOTIFY errorTextColorChanged FINAL)
    Q_PROPERTY(QColor focusedContainerColor READ focusedContainerColor WRITE setFocusedContainerColor NOTIFY focusedContainerColorChanged FINAL)
    Q_PROPERTY(QColor unfocusedContainerColor READ unfocusedContainerColor WRITE setUnfocusedContainerColor NOTIFY unfocusedContainerColorChanged FINAL)
    Q_PROPERTY(QColor disabledContainerColor READ disabledContainerColor WRITE setDisabledContainerColor NOTIFY disabledContainerColorChanged FINAL)
    Q_PROPERTY(QColor errorContainerColor READ errorContainerColor WRITE setErrorContainerColor NOTIFY errorContainerColorChanged FINAL)
    Q_PROPERTY(QColor focusedIndicatorColor READ focusedIndicatorColor WRITE setFocusedIndicatorColor NOTIFY focusedIndicatorColorChanged FINAL)
    Q_PROPERTY(QColor unfocusedIndicatorColor READ unfocusedIndicatorColor WRITE setUnfocusedIndicatorColor NOTIFY unfocusedIndicatorColorChanged FINAL)
    Q_PROPERTY(QColor disabledIndicatorColor READ disabledIndicatorColor WRITE setDisabledIndicatorColor NOTIFY disabledIndicatorColorChanged FINAL)
    Q_PROPERTY(QColor errorIndicatorColor READ errorIndicatorColor WRITE setErrorIndicatorColor NOTIFY errorIndicatorColorChanged FINAL)
    Q_PROPERTY(QColor focusedLeadingIconColor READ focusedLeadingIconColor WRITE setFocusedLeadingIconColor NOTIFY focusedLeadingIconColorChanged FINAL)
    Q_PROPERTY(QColor unfocusedLeadingIconColor READ unfocusedLeadingIconColor WRITE setUnfocusedLeadingIconColor NOTIFY unfocusedLeadingIconColorChanged FINAL)
    Q_PROPERTY(QColor disabledLeadingIconColor READ disabledLeadingIconColor WRITE setDisabledLeadingIconColor NOTIFY disabledLeadingIconColorChanged FINAL)
    Q_PROPERTY(QColor errorLeadingIconColor READ errorLeadingIconColor WRITE setErrorLeadingIconColor NOTIFY errorLeadingIconColorChanged FINAL)
    Q_PROPERTY(QColor focusedTrailingIconColor READ focusedTrailingIconColor WRITE setFocusedTrailingIconColor NOTIFY focusedTrailingIconColorChanged FINAL)
    Q_PROPERTY(QColor unfocusedTrailingIconColor READ unfocusedTrailingIconColor WRITE setUnfocusedTrailingIconColor NOTIFY unfocusedTrailingIconColorChanged FINAL)
    Q_PROPERTY(QColor disabledTrailingIconColor READ disabledTrailingIconColor WRITE setDisabledTrailingIconColor NOTIFY disabledTrailingIconColorChanged FINAL)
    Q_PROPERTY(QColor errorTrailingIconColor READ errorTrailingIconColor WRITE setErrorTrailingIconColor NOTIFY errorTrailingIconColorChanged FINAL)
    Q_PROPERTY(QColor focusedLabelColor READ focusedLabelColor WRITE setFocusedLabelColor NOTIFY focusedLabelColorChanged FINAL)
    Q_PROPERTY(QColor unfocusedLabelColor READ unfocusedLabelColor WRITE setUnfocusedLabelColor NOTIFY unfocusedLabelColorChanged FINAL)
    Q_PROPERTY(QColor disabledLabelColor READ disabledLabelColor WRITE setDisabledLabelColor NOTIFY disabledLabelColorChanged FINAL)
    Q_PROPERTY(QColor errorLabelColor READ errorLabelColor WRITE setErrorLabelColor NOTIFY errorLabelColorChanged FINAL)
    Q_PROPERTY(QColor focusedPlaceholderColor READ focusedPlaceholderColor WRITE setFocusedPlaceholderColor NOTIFY focusedPlaceholderColorChanged FINAL)
    Q_PROPERTY(QColor unfocusedPlaceholderColor READ unfocusedPlaceholderColor WRITE setUnfocusedPlaceholderColor NOTIFY unfocusedPlaceholderColorChanged FINAL)
    Q_PROPERTY(QColor disabledPlaceholderColor READ disabledPlaceholderColor WRITE setDisabledPlaceholderColor NOTIFY disabledPlaceholderColorChanged FINAL)
    Q_PROPERTY(QColor errorPlaceholderColor READ errorPlaceholderColor WRITE setErrorPlaceholderColor NOTIFY errorPlaceholderColorChanged FINAL)
    Q_PROPERTY(QColor focusedSupportingTextColor READ focusedSupportingTextColor WRITE setFocusedSupportingTextColor NOTIFY focusedSupportingTextColorChanged FINAL)
    Q_PROPERTY(QColor unfocusedSupportingTextColor READ unfocusedSupportingTextColor WRITE setUnfocusedSupportingTextColor NOTIFY unfocusedSupportingTextColorChanged FINAL)
    Q_PROPERTY(QColor disabledSupportingTextColor READ disabledSupportingTextColor WRITE setDisabledSupportingTextColor NOTIFY disabledSupportingTextColorChanged FINAL)
    Q_PROPERTY(QColor errorSupportingTextColor READ errorSupportingTextColor WRITE setErrorSupportingTextColor NOTIFY errorSupportingTextColorChanged FINAL)
    Q_PROPERTY(QColor focusedPrefixColor READ focusedPrefixColor WRITE setFocusedPrefixColor NOTIFY focusedPrefixColorChanged FINAL)
    Q_PROPERTY(QColor unfocusedPrefixColor READ unfocusedPrefixColor WRITE setUnfocusedPrefixColor NOTIFY unfocusedPrefixColorChanged FINAL)
    Q_PROPERTY(QColor disabledPrefixColor READ disabledPrefixColor WRITE setDisabledPrefixColor NOTIFY disabledPrefixColorChanged FINAL)
    Q_PROPERTY(QColor errorPrefixColor READ errorPrefixColor WRITE setErrorPrefixColor NOTIFY errorPrefixColorChanged FINAL)
    Q_PROPERTY(QColor focusedSuffixColor READ focusedSuffixColor WRITE setFocusedSuffixColor NOTIFY focusedSuffixColorChanged FINAL)
    Q_PROPERTY(QColor unfocusedSuffixColor READ unfocusedSuffixColor WRITE setUnfocusedSuffixColor NOTIFY unfocusedSuffixColorChanged FINAL)
    Q_PROPERTY(QColor disabledSuffixColor READ disabledSuffixColor WRITE setDisabledSuffixColor NOTIFY disabledSuffixColorChanged FINAL)
    Q_PROPERTY(QColor errorSuffixColor READ errorSuffixColor WRITE setErrorSuffixColor NOTIFY errorSuffixColorChanged FINAL)
    Q_PROPERTY(QColor cursorColor READ cursorColor WRITE setCursorColor NOTIFY cursorColorChanged FINAL)
    Q_PROPERTY(QColor errorCursorColor READ errorCursorColor WRITE setErrorCursorColor NOTIFY errorCursorColorChanged FINAL)
    Q_PROPERTY(QVariant textSelectionColors READ textSelectionColors WRITE setTextSelectionColors NOTIFY textSelectionColorsChanged FINAL)

  public:
    explicit TextFieldColors(QObject *parent = nullptr);
    bool _outlined() const { return m__outlined.get(); }
    void set_outlined(bool value);
    QColor _disabledInk() const { return m__disabledInk.get(); }
    QColor _disabledOutline() const { return m__disabledOutline.get(); }
    QColor _disabledFill() const { return m__disabledFill.get(); }
    QColor focusedTextColor() const { return m_focusedTextColor.get(); }
    void setFocusedTextColor(QColor value);
    QColor unfocusedTextColor() const { return m_unfocusedTextColor.get(); }
    void setUnfocusedTextColor(QColor value);
    QColor disabledTextColor() const { return m_disabledTextColor.get(); }
    void setDisabledTextColor(QColor value);
    QColor errorTextColor() const { return m_errorTextColor.get(); }
    void setErrorTextColor(QColor value);
    QColor focusedContainerColor() const { return m_focusedContainerColor.get(); }
    void setFocusedContainerColor(QColor value);
    QColor unfocusedContainerColor() const { return m_unfocusedContainerColor.get(); }
    void setUnfocusedContainerColor(QColor value);
    QColor disabledContainerColor() const { return m_disabledContainerColor.get(); }
    void setDisabledContainerColor(QColor value);
    QColor errorContainerColor() const { return m_errorContainerColor.get(); }
    void setErrorContainerColor(QColor value);
    QColor focusedIndicatorColor() const { return m_focusedIndicatorColor.get(); }
    void setFocusedIndicatorColor(QColor value);
    QColor unfocusedIndicatorColor() const { return m_unfocusedIndicatorColor.get(); }
    void setUnfocusedIndicatorColor(QColor value);
    QColor disabledIndicatorColor() const { return m_disabledIndicatorColor.get(); }
    void setDisabledIndicatorColor(QColor value);
    QColor errorIndicatorColor() const { return m_errorIndicatorColor.get(); }
    void setErrorIndicatorColor(QColor value);
    QColor focusedLeadingIconColor() const { return m_focusedLeadingIconColor.get(); }
    void setFocusedLeadingIconColor(QColor value);
    QColor unfocusedLeadingIconColor() const { return m_unfocusedLeadingIconColor.get(); }
    void setUnfocusedLeadingIconColor(QColor value);
    QColor disabledLeadingIconColor() const { return m_disabledLeadingIconColor.get(); }
    void setDisabledLeadingIconColor(QColor value);
    QColor errorLeadingIconColor() const { return m_errorLeadingIconColor.get(); }
    void setErrorLeadingIconColor(QColor value);
    QColor focusedTrailingIconColor() const { return m_focusedTrailingIconColor.get(); }
    void setFocusedTrailingIconColor(QColor value);
    QColor unfocusedTrailingIconColor() const { return m_unfocusedTrailingIconColor.get(); }
    void setUnfocusedTrailingIconColor(QColor value);
    QColor disabledTrailingIconColor() const { return m_disabledTrailingIconColor.get(); }
    void setDisabledTrailingIconColor(QColor value);
    QColor errorTrailingIconColor() const { return m_errorTrailingIconColor.get(); }
    void setErrorTrailingIconColor(QColor value);
    QColor focusedLabelColor() const { return m_focusedLabelColor.get(); }
    void setFocusedLabelColor(QColor value);
    QColor unfocusedLabelColor() const { return m_unfocusedLabelColor.get(); }
    void setUnfocusedLabelColor(QColor value);
    QColor disabledLabelColor() const { return m_disabledLabelColor.get(); }
    void setDisabledLabelColor(QColor value);
    QColor errorLabelColor() const { return m_errorLabelColor.get(); }
    void setErrorLabelColor(QColor value);
    QColor focusedPlaceholderColor() const { return m_focusedPlaceholderColor.get(); }
    void setFocusedPlaceholderColor(QColor value);
    QColor unfocusedPlaceholderColor() const { return m_unfocusedPlaceholderColor.get(); }
    void setUnfocusedPlaceholderColor(QColor value);
    QColor disabledPlaceholderColor() const { return m_disabledPlaceholderColor.get(); }
    void setDisabledPlaceholderColor(QColor value);
    QColor errorPlaceholderColor() const { return m_errorPlaceholderColor.get(); }
    void setErrorPlaceholderColor(QColor value);
    QColor focusedSupportingTextColor() const { return m_focusedSupportingTextColor.get(); }
    void setFocusedSupportingTextColor(QColor value);
    QColor unfocusedSupportingTextColor() const { return m_unfocusedSupportingTextColor.get(); }
    void setUnfocusedSupportingTextColor(QColor value);
    QColor disabledSupportingTextColor() const { return m_disabledSupportingTextColor.get(); }
    void setDisabledSupportingTextColor(QColor value);
    QColor errorSupportingTextColor() const { return m_errorSupportingTextColor.get(); }
    void setErrorSupportingTextColor(QColor value);
    QColor focusedPrefixColor() const { return m_focusedPrefixColor.get(); }
    void setFocusedPrefixColor(QColor value);
    QColor unfocusedPrefixColor() const { return m_unfocusedPrefixColor.get(); }
    void setUnfocusedPrefixColor(QColor value);
    QColor disabledPrefixColor() const { return m_disabledPrefixColor.get(); }
    void setDisabledPrefixColor(QColor value);
    QColor errorPrefixColor() const { return m_errorPrefixColor.get(); }
    void setErrorPrefixColor(QColor value);
    QColor focusedSuffixColor() const { return m_focusedSuffixColor.get(); }
    void setFocusedSuffixColor(QColor value);
    QColor unfocusedSuffixColor() const { return m_unfocusedSuffixColor.get(); }
    void setUnfocusedSuffixColor(QColor value);
    QColor disabledSuffixColor() const { return m_disabledSuffixColor.get(); }
    void setDisabledSuffixColor(QColor value);
    QColor errorSuffixColor() const { return m_errorSuffixColor.get(); }
    void setErrorSuffixColor(QColor value);
    QColor cursorColor() const { return m_cursorColor.get(); }
    void setCursorColor(QColor value);
    QColor errorCursorColor() const { return m_errorCursorColor.get(); }
    void setErrorCursorColor(QColor value);
    QVariant textSelectionColors() const { return m_textSelectionColors.get(); }
    void setTextSelectionColors(QVariant value);
    Q_INVOKABLE TextFieldColors *copy(const QVariantMap &overrides = {}) const;

  signals:
    void _outlinedChanged();
    void _disabledInkChanged();
    void _disabledOutlineChanged();
    void _disabledFillChanged();
    void focusedTextColorChanged();
    void unfocusedTextColorChanged();
    void disabledTextColorChanged();
    void errorTextColorChanged();
    void focusedContainerColorChanged();
    void unfocusedContainerColorChanged();
    void disabledContainerColorChanged();
    void errorContainerColorChanged();
    void focusedIndicatorColorChanged();
    void unfocusedIndicatorColorChanged();
    void disabledIndicatorColorChanged();
    void errorIndicatorColorChanged();
    void focusedLeadingIconColorChanged();
    void unfocusedLeadingIconColorChanged();
    void disabledLeadingIconColorChanged();
    void errorLeadingIconColorChanged();
    void focusedTrailingIconColorChanged();
    void unfocusedTrailingIconColorChanged();
    void disabledTrailingIconColorChanged();
    void errorTrailingIconColorChanged();
    void focusedLabelColorChanged();
    void unfocusedLabelColorChanged();
    void disabledLabelColorChanged();
    void errorLabelColorChanged();
    void focusedPlaceholderColorChanged();
    void unfocusedPlaceholderColorChanged();
    void disabledPlaceholderColorChanged();
    void errorPlaceholderColorChanged();
    void focusedSupportingTextColorChanged();
    void unfocusedSupportingTextColorChanged();
    void disabledSupportingTextColorChanged();
    void errorSupportingTextColorChanged();
    void focusedPrefixColorChanged();
    void unfocusedPrefixColorChanged();
    void disabledPrefixColorChanged();
    void errorPrefixColorChanged();
    void focusedSuffixColorChanged();
    void unfocusedSuffixColorChanged();
    void disabledSuffixColorChanged();
    void errorSuffixColorChanged();
    void cursorColorChanged();
    void errorCursorColorChanged();
    void textSelectionColorsChanged();

  private:
    friend class TextFieldDefaults;
    friend class OutlinedTextFieldDefaults;
    enum class Variant { Filled, Outlined, TonalFilled, TonalOutlined };
    explicit TextFieldColors(Variant variant, QObject *parent = nullptr);
    void refresh();

    style::Value<bool> m__outlined;
    const bool m_tonal;
    style::Value<QColor> m__disabledInk;
    style::Value<QColor> m__disabledOutline;
    style::Value<QColor> m__disabledFill;
    style::Value<QColor> m_focusedTextColor;
    style::Value<QColor> m_unfocusedTextColor;
    style::Value<QColor> m_disabledTextColor;
    style::Value<QColor> m_errorTextColor;
    style::Value<QColor> m_focusedContainerColor;
    style::Value<QColor> m_unfocusedContainerColor;
    style::Value<QColor> m_disabledContainerColor;
    style::Value<QColor> m_errorContainerColor;
    style::Value<QColor> m_focusedIndicatorColor;
    style::Value<QColor> m_unfocusedIndicatorColor;
    style::Value<QColor> m_disabledIndicatorColor;
    style::Value<QColor> m_errorIndicatorColor;
    style::Value<QColor> m_focusedLeadingIconColor;
    style::Value<QColor> m_unfocusedLeadingIconColor;
    style::Value<QColor> m_disabledLeadingIconColor;
    style::Value<QColor> m_errorLeadingIconColor;
    style::Value<QColor> m_focusedTrailingIconColor;
    style::Value<QColor> m_unfocusedTrailingIconColor;
    style::Value<QColor> m_disabledTrailingIconColor;
    style::Value<QColor> m_errorTrailingIconColor;
    style::Value<QColor> m_focusedLabelColor;
    style::Value<QColor> m_unfocusedLabelColor;
    style::Value<QColor> m_disabledLabelColor;
    style::Value<QColor> m_errorLabelColor;
    style::Value<QColor> m_focusedPlaceholderColor;
    style::Value<QColor> m_unfocusedPlaceholderColor;
    style::Value<QColor> m_disabledPlaceholderColor;
    style::Value<QColor> m_errorPlaceholderColor;
    style::Value<QColor> m_focusedSupportingTextColor;
    style::Value<QColor> m_unfocusedSupportingTextColor;
    style::Value<QColor> m_disabledSupportingTextColor;
    style::Value<QColor> m_errorSupportingTextColor;
    style::Value<QColor> m_focusedPrefixColor;
    style::Value<QColor> m_unfocusedPrefixColor;
    style::Value<QColor> m_disabledPrefixColor;
    style::Value<QColor> m_errorPrefixColor;
    style::Value<QColor> m_focusedSuffixColor;
    style::Value<QColor> m_unfocusedSuffixColor;
    style::Value<QColor> m_disabledSuffixColor;
    style::Value<QColor> m_errorSuffixColor;
    style::Value<QColor> m_cursorColor;
    style::Value<QColor> m_errorCursorColor;
    button::SpecValue m_textSelectionColors;
};

} // namespace md3e
