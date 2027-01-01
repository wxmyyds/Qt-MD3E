#pragma once

#include "../Style/StyleValues.h"

namespace md3e {

class SelectableChipColors : public QObject {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(QColor _disabledInk READ _disabledInk NOTIFY _disabledInkChanged FINAL)
    Q_PROPERTY(QColor _disabledFill READ _disabledFill NOTIFY _disabledFillChanged FINAL)
    Q_PROPERTY(QColor containerColor READ containerColor WRITE setContainerColor NOTIFY containerColorChanged FINAL)
    Q_PROPERTY(QColor labelColor READ labelColor WRITE setLabelColor NOTIFY labelColorChanged FINAL)
    Q_PROPERTY(QColor leadingIconColor READ leadingIconColor WRITE setLeadingIconColor NOTIFY leadingIconColorChanged FINAL)
    Q_PROPERTY(QColor trailingIconColor READ trailingIconColor WRITE setTrailingIconColor NOTIFY trailingIconColorChanged FINAL)
    Q_PROPERTY(QColor disabledContainerColor READ disabledContainerColor WRITE setDisabledContainerColor NOTIFY disabledContainerColorChanged FINAL)
    Q_PROPERTY(QColor disabledLabelColor READ disabledLabelColor WRITE setDisabledLabelColor NOTIFY disabledLabelColorChanged FINAL)
    Q_PROPERTY(QColor disabledLeadingIconColor READ disabledLeadingIconColor WRITE setDisabledLeadingIconColor NOTIFY disabledLeadingIconColorChanged FINAL)
    Q_PROPERTY(QColor disabledTrailingIconColor READ disabledTrailingIconColor WRITE setDisabledTrailingIconColor NOTIFY disabledTrailingIconColorChanged FINAL)
    Q_PROPERTY(QColor selectedContainerColor READ selectedContainerColor WRITE setSelectedContainerColor NOTIFY selectedContainerColorChanged FINAL)
    Q_PROPERTY(QColor disabledSelectedContainerColor READ disabledSelectedContainerColor WRITE setDisabledSelectedContainerColor NOTIFY disabledSelectedContainerColorChanged FINAL)
    Q_PROPERTY(QColor selectedLabelColor READ selectedLabelColor WRITE setSelectedLabelColor NOTIFY selectedLabelColorChanged FINAL)
    Q_PROPERTY(QColor selectedLeadingIconColor READ selectedLeadingIconColor WRITE setSelectedLeadingIconColor NOTIFY selectedLeadingIconColorChanged FINAL)
    Q_PROPERTY(QColor selectedTrailingIconColor READ selectedTrailingIconColor WRITE setSelectedTrailingIconColor NOTIFY selectedTrailingIconColorChanged FINAL)

  public:
    enum class Variant { Standard, Tonal, Elevated, ElevatedTonal };
    explicit SelectableChipColors(QObject *parent = nullptr);
    explicit SelectableChipColors(Variant variant, QObject *parent = nullptr);
    QColor _disabledInk() const { return m__disabledInk.get(); }
    QColor _disabledFill() const { return m__disabledFill.get(); }
    QColor containerColor() const { return m_containerColor.get(); }
    void setContainerColor(QColor value);
    QColor labelColor() const { return m_labelColor.get(); }
    void setLabelColor(QColor value);
    QColor leadingIconColor() const { return m_leadingIconColor.get(); }
    void setLeadingIconColor(QColor value);
    QColor trailingIconColor() const { return m_trailingIconColor.get(); }
    void setTrailingIconColor(QColor value);
    QColor disabledContainerColor() const { return m_disabledContainerColor.get(); }
    void setDisabledContainerColor(QColor value);
    QColor disabledLabelColor() const { return m_disabledLabelColor.get(); }
    void setDisabledLabelColor(QColor value);
    QColor disabledLeadingIconColor() const { return m_disabledLeadingIconColor.get(); }
    void setDisabledLeadingIconColor(QColor value);
    QColor disabledTrailingIconColor() const { return m_disabledTrailingIconColor.get(); }
    void setDisabledTrailingIconColor(QColor value);
    QColor selectedContainerColor() const { return m_selectedContainerColor.get(); }
    void setSelectedContainerColor(QColor value);
    QColor disabledSelectedContainerColor() const { return m_disabledSelectedContainerColor.get(); }
    void setDisabledSelectedContainerColor(QColor value);
    QColor selectedLabelColor() const { return m_selectedLabelColor.get(); }
    void setSelectedLabelColor(QColor value);
    QColor selectedLeadingIconColor() const { return m_selectedLeadingIconColor.get(); }
    void setSelectedLeadingIconColor(QColor value);
    QColor selectedTrailingIconColor() const { return m_selectedTrailingIconColor.get(); }
    void setSelectedTrailingIconColor(QColor value);
    Q_INVOKABLE QColor resolveContainer(bool enabled, bool selected) const;
    Q_INVOKABLE QColor resolveLabel(bool enabled, bool selected) const;
    Q_INVOKABLE QColor resolveLeading(bool enabled, bool selected) const;
    Q_INVOKABLE QColor resolveTrailing(bool enabled, bool selected) const;
    Q_INVOKABLE SelectableChipColors *copy(const QVariantMap &overrides = {}) const;

  signals:
    void _disabledInkChanged();
    void _disabledFillChanged();
    void containerColorChanged();
    void labelColorChanged();
    void leadingIconColorChanged();
    void trailingIconColorChanged();
    void disabledContainerColorChanged();
    void disabledLabelColorChanged();
    void disabledLeadingIconColorChanged();
    void disabledTrailingIconColorChanged();
    void selectedContainerColorChanged();
    void disabledSelectedContainerColorChanged();
    void selectedLabelColorChanged();
    void selectedLeadingIconColorChanged();
    void selectedTrailingIconColorChanged();

  private:
    void refresh();
    const Variant m_variant;
    style::Value<QColor> m__disabledInk;
    style::Value<QColor> m__disabledFill;
    style::Value<QColor> m_containerColor;
    style::Value<QColor> m_labelColor;
    style::Value<QColor> m_leadingIconColor;
    style::Value<QColor> m_trailingIconColor;
    style::Value<QColor> m_disabledContainerColor;
    style::Value<QColor> m_disabledLabelColor;
    style::Value<QColor> m_disabledLeadingIconColor;
    style::Value<QColor> m_disabledTrailingIconColor;
    style::Value<QColor> m_selectedContainerColor;
    style::Value<QColor> m_disabledSelectedContainerColor;
    style::Value<QColor> m_selectedLabelColor;
    style::Value<QColor> m_selectedLeadingIconColor;
    style::Value<QColor> m_selectedTrailingIconColor;
};

} // namespace md3e
