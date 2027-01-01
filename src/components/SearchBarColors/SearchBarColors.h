#pragma once

#include "../Button/ButtonReference.h"

#include "../Style/StyleValues.h"
#include "../TextFieldColors/TextFieldColors.h"

namespace md3e {

class SearchBarColors : public QObject {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(QColor containerColor READ containerColor WRITE setContainerColor NOTIFY containerColorChanged FINAL)
    Q_PROPERTY(QColor dividerColor READ dividerColor WRITE setDividerColor NOTIFY dividerColorChanged FINAL)
    Q_PROPERTY(TextFieldColors * inputFieldColors READ inputFieldColors WRITE setInputFieldColors NOTIFY inputFieldColorsChanged FINAL)

  public:
    explicit SearchBarColors(QObject *parent = nullptr);
    QColor containerColor() const { return m_containerColor.get(); }
    void setContainerColor(QColor value);
    QColor dividerColor() const { return m_dividerColor.get(); }
    void setDividerColor(QColor value);
    TextFieldColors *inputFieldColors() const { return m_inputFieldColors; }
    void setInputFieldColors(TextFieldColors *value);
    Q_INVOKABLE SearchBarColors *copy(const QVariantMap &overrides = {}) const;

  signals:
    void containerColorChanged();
    void dividerColorChanged();
    void inputFieldColorsChanged();

  private:
    friend class SearchBarDefaults;
    friend class SearchTopAppBarColors;
    enum class Variant { Standard, Contained, AppBar };
    explicit SearchBarColors(Variant variant, QObject *parent = nullptr);
    void refresh();
    const Variant m_variant;
    style::Value<QColor> m_containerColor;
    style::Value<QColor> m_dividerColor;
    button::Reference<TextFieldColors> m_inputFieldColors;
};

} // namespace md3e
