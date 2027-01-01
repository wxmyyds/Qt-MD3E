#pragma once

#include "../Style/StyleValues.h"

namespace md3e {

class ListItemColors : public QObject {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(QColor _disabledInk READ _disabledInk NOTIFY _disabledInkChanged FINAL)
    Q_PROPERTY(QColor containerColor READ containerColor WRITE setContainerColor NOTIFY containerColorChanged FINAL)
    Q_PROPERTY(QColor contentColor READ contentColor WRITE setContentColor NOTIFY contentColorChanged FINAL)
    Q_PROPERTY(QColor leadingContentColor READ leadingContentColor WRITE setLeadingContentColor NOTIFY leadingContentColorChanged FINAL)
    Q_PROPERTY(QColor trailingContentColor READ trailingContentColor WRITE setTrailingContentColor NOTIFY trailingContentColorChanged FINAL)
    Q_PROPERTY(QColor overlineContentColor READ overlineContentColor WRITE setOverlineContentColor NOTIFY overlineContentColorChanged FINAL)
    Q_PROPERTY(QColor supportingContentColor READ supportingContentColor WRITE setSupportingContentColor NOTIFY supportingContentColorChanged FINAL)
    Q_PROPERTY(QColor disabledContainerColor READ disabledContainerColor WRITE setDisabledContainerColor NOTIFY disabledContainerColorChanged FINAL)
    Q_PROPERTY(QColor disabledContentColor READ disabledContentColor WRITE setDisabledContentColor NOTIFY disabledContentColorChanged FINAL)
    Q_PROPERTY(QColor disabledLeadingContentColor READ disabledLeadingContentColor WRITE setDisabledLeadingContentColor NOTIFY disabledLeadingContentColorChanged FINAL)
    Q_PROPERTY(QColor disabledTrailingContentColor READ disabledTrailingContentColor WRITE setDisabledTrailingContentColor NOTIFY disabledTrailingContentColorChanged FINAL)
    Q_PROPERTY(QColor disabledOverlineContentColor READ disabledOverlineContentColor WRITE setDisabledOverlineContentColor NOTIFY disabledOverlineContentColorChanged FINAL)
    Q_PROPERTY(QColor disabledSupportingContentColor READ disabledSupportingContentColor WRITE setDisabledSupportingContentColor NOTIFY disabledSupportingContentColorChanged FINAL)
    Q_PROPERTY(QColor selectedContainerColor READ selectedContainerColor WRITE setSelectedContainerColor NOTIFY selectedContainerColorChanged FINAL)
    Q_PROPERTY(QColor selectedContentColor READ selectedContentColor WRITE setSelectedContentColor NOTIFY selectedContentColorChanged FINAL)
    Q_PROPERTY(QColor selectedLeadingContentColor READ selectedLeadingContentColor WRITE setSelectedLeadingContentColor NOTIFY selectedLeadingContentColorChanged FINAL)
    Q_PROPERTY(QColor selectedTrailingContentColor READ selectedTrailingContentColor WRITE setSelectedTrailingContentColor NOTIFY selectedTrailingContentColorChanged FINAL)
    Q_PROPERTY(QColor selectedOverlineContentColor READ selectedOverlineContentColor WRITE setSelectedOverlineContentColor NOTIFY selectedOverlineContentColorChanged FINAL)
    Q_PROPERTY(QColor selectedSupportingContentColor READ selectedSupportingContentColor WRITE setSelectedSupportingContentColor NOTIFY selectedSupportingContentColorChanged FINAL)
    Q_PROPERTY(QColor draggedContainerColor READ draggedContainerColor WRITE setDraggedContainerColor NOTIFY draggedContainerColorChanged FINAL)
    Q_PROPERTY(QColor draggedContentColor READ draggedContentColor WRITE setDraggedContentColor NOTIFY draggedContentColorChanged FINAL)
    Q_PROPERTY(QColor draggedLeadingContentColor READ draggedLeadingContentColor WRITE setDraggedLeadingContentColor NOTIFY draggedLeadingContentColorChanged FINAL)
    Q_PROPERTY(QColor draggedTrailingContentColor READ draggedTrailingContentColor WRITE setDraggedTrailingContentColor NOTIFY draggedTrailingContentColorChanged FINAL)
    Q_PROPERTY(QColor draggedOverlineContentColor READ draggedOverlineContentColor WRITE setDraggedOverlineContentColor NOTIFY draggedOverlineContentColorChanged FINAL)
    Q_PROPERTY(QColor draggedSupportingContentColor READ draggedSupportingContentColor WRITE setDraggedSupportingContentColor NOTIFY draggedSupportingContentColorChanged FINAL)

  public:
    explicit ListItemColors(QObject *parent = nullptr);
    QColor _disabledInk() const { return m__disabledInk.get(); }
    QColor containerColor() const { return m_containerColor.get(); }
    void setContainerColor(QColor value);
    QColor contentColor() const { return m_contentColor.get(); }
    void setContentColor(QColor value);
    QColor leadingContentColor() const { return m_leadingContentColor.get(); }
    void setLeadingContentColor(QColor value);
    QColor trailingContentColor() const { return m_trailingContentColor.get(); }
    void setTrailingContentColor(QColor value);
    QColor overlineContentColor() const { return m_overlineContentColor.get(); }
    void setOverlineContentColor(QColor value);
    QColor supportingContentColor() const { return m_supportingContentColor.get(); }
    void setSupportingContentColor(QColor value);
    QColor disabledContainerColor() const { return m_disabledContainerColor.get(); }
    void setDisabledContainerColor(QColor value);
    QColor disabledContentColor() const { return m_disabledContentColor.get(); }
    void setDisabledContentColor(QColor value);
    QColor disabledLeadingContentColor() const { return m_disabledLeadingContentColor.get(); }
    void setDisabledLeadingContentColor(QColor value);
    QColor disabledTrailingContentColor() const { return m_disabledTrailingContentColor.get(); }
    void setDisabledTrailingContentColor(QColor value);
    QColor disabledOverlineContentColor() const { return m_disabledOverlineContentColor.get(); }
    void setDisabledOverlineContentColor(QColor value);
    QColor disabledSupportingContentColor() const { return m_disabledSupportingContentColor.get(); }
    void setDisabledSupportingContentColor(QColor value);
    QColor selectedContainerColor() const { return m_selectedContainerColor.get(); }
    void setSelectedContainerColor(QColor value);
    QColor selectedContentColor() const { return m_selectedContentColor.get(); }
    void setSelectedContentColor(QColor value);
    QColor selectedLeadingContentColor() const { return m_selectedLeadingContentColor.get(); }
    void setSelectedLeadingContentColor(QColor value);
    QColor selectedTrailingContentColor() const { return m_selectedTrailingContentColor.get(); }
    void setSelectedTrailingContentColor(QColor value);
    QColor selectedOverlineContentColor() const { return m_selectedOverlineContentColor.get(); }
    void setSelectedOverlineContentColor(QColor value);
    QColor selectedSupportingContentColor() const { return m_selectedSupportingContentColor.get(); }
    void setSelectedSupportingContentColor(QColor value);
    QColor draggedContainerColor() const { return m_draggedContainerColor.get(); }
    void setDraggedContainerColor(QColor value);
    QColor draggedContentColor() const { return m_draggedContentColor.get(); }
    void setDraggedContentColor(QColor value);
    QColor draggedLeadingContentColor() const { return m_draggedLeadingContentColor.get(); }
    void setDraggedLeadingContentColor(QColor value);
    QColor draggedTrailingContentColor() const { return m_draggedTrailingContentColor.get(); }
    void setDraggedTrailingContentColor(QColor value);
    QColor draggedOverlineContentColor() const { return m_draggedOverlineContentColor.get(); }
    void setDraggedOverlineContentColor(QColor value);
    QColor draggedSupportingContentColor() const { return m_draggedSupportingContentColor.get(); }
    void setDraggedSupportingContentColor(QColor value);
    Q_INVOKABLE QColor resolveContainer(bool enabled, bool selected, bool dragged) const;
    Q_INVOKABLE QColor resolveRole(const QString &role, bool enabled, bool selected, bool dragged) const;
    Q_INVOKABLE ListItemColors *copy(const QVariantMap &overrides = {}) const;

  signals:
    void _disabledInkChanged();
    void containerColorChanged();
    void contentColorChanged();
    void leadingContentColorChanged();
    void trailingContentColorChanged();
    void overlineContentColorChanged();
    void supportingContentColorChanged();
    void disabledContainerColorChanged();
    void disabledContentColorChanged();
    void disabledLeadingContentColorChanged();
    void disabledTrailingContentColorChanged();
    void disabledOverlineContentColorChanged();
    void disabledSupportingContentColorChanged();
    void selectedContainerColorChanged();
    void selectedContentColorChanged();
    void selectedLeadingContentColorChanged();
    void selectedTrailingContentColorChanged();
    void selectedOverlineContentColorChanged();
    void selectedSupportingContentColorChanged();
    void draggedContainerColorChanged();
    void draggedContentColorChanged();
    void draggedLeadingContentColorChanged();
    void draggedTrailingContentColorChanged();
    void draggedOverlineContentColorChanged();
    void draggedSupportingContentColorChanged();

  private:
    void refresh();
    style::Value<QColor> m__disabledInk;
    style::Value<QColor> m_containerColor;
    style::Value<QColor> m_contentColor;
    style::Value<QColor> m_leadingContentColor;
    style::Value<QColor> m_trailingContentColor;
    style::Value<QColor> m_overlineContentColor;
    style::Value<QColor> m_supportingContentColor;
    style::Value<QColor> m_disabledContainerColor;
    style::Value<QColor> m_disabledContentColor;
    style::Value<QColor> m_disabledLeadingContentColor;
    style::Value<QColor> m_disabledTrailingContentColor;
    style::Value<QColor> m_disabledOverlineContentColor;
    style::Value<QColor> m_disabledSupportingContentColor;
    style::Value<QColor> m_selectedContainerColor;
    style::Value<QColor> m_selectedContentColor;
    style::Value<QColor> m_selectedLeadingContentColor;
    style::Value<QColor> m_selectedTrailingContentColor;
    style::Value<QColor> m_selectedOverlineContentColor;
    style::Value<QColor> m_selectedSupportingContentColor;
    style::Value<QColor> m_draggedContainerColor;
    style::Value<QColor> m_draggedContentColor;
    style::Value<QColor> m_draggedLeadingContentColor;
    style::Value<QColor> m_draggedTrailingContentColor;
    style::Value<QColor> m_draggedOverlineContentColor;
    style::Value<QColor> m_draggedSupportingContentColor;
};

} // namespace md3e
