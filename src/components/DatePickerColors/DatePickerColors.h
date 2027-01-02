#pragma once

#include "../Button/ButtonReference.h"

#include "../Style/StyleValues.h"
#include "../TextFieldColors/TextFieldColors.h"

namespace md3e {

class DatePickerColors : public QObject {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(QColor _disabledInk READ _disabledInk NOTIFY _disabledInkChanged FINAL)
    Q_PROPERTY(QColor containerColor READ containerColor WRITE setContainerColor NOTIFY containerColorChanged FINAL)
    Q_PROPERTY(QColor titleContentColor READ titleContentColor WRITE setTitleContentColor NOTIFY titleContentColorChanged FINAL)
    Q_PROPERTY(QColor headlineContentColor READ headlineContentColor WRITE setHeadlineContentColor NOTIFY headlineContentColorChanged FINAL)
    Q_PROPERTY(QColor weekdayContentColor READ weekdayContentColor WRITE setWeekdayContentColor NOTIFY weekdayContentColorChanged FINAL)
    Q_PROPERTY(QColor subheadContentColor READ subheadContentColor WRITE setSubheadContentColor NOTIFY subheadContentColorChanged FINAL)
    Q_PROPERTY(QColor navigationContentColor READ navigationContentColor WRITE setNavigationContentColor NOTIFY navigationContentColorChanged FINAL)
    Q_PROPERTY(QColor yearContentColor READ yearContentColor WRITE setYearContentColor NOTIFY yearContentColorChanged FINAL)
    Q_PROPERTY(QColor disabledYearContentColor READ disabledYearContentColor WRITE setDisabledYearContentColor NOTIFY disabledYearContentColorChanged FINAL)
    Q_PROPERTY(QColor currentYearContentColor READ currentYearContentColor WRITE setCurrentYearContentColor NOTIFY currentYearContentColorChanged FINAL)
    Q_PROPERTY(QColor selectedYearContentColor READ selectedYearContentColor WRITE setSelectedYearContentColor NOTIFY selectedYearContentColorChanged FINAL)
    Q_PROPERTY(QColor disabledSelectedYearContentColor READ disabledSelectedYearContentColor WRITE setDisabledSelectedYearContentColor NOTIFY disabledSelectedYearContentColorChanged FINAL)
    Q_PROPERTY(QColor selectedYearContainerColor READ selectedYearContainerColor WRITE setSelectedYearContainerColor NOTIFY selectedYearContainerColorChanged FINAL)
    Q_PROPERTY(QColor disabledSelectedYearContainerColor READ disabledSelectedYearContainerColor WRITE setDisabledSelectedYearContainerColor NOTIFY disabledSelectedYearContainerColorChanged FINAL)
    Q_PROPERTY(QColor dayContentColor READ dayContentColor WRITE setDayContentColor NOTIFY dayContentColorChanged FINAL)
    Q_PROPERTY(QColor disabledDayContentColor READ disabledDayContentColor WRITE setDisabledDayContentColor NOTIFY disabledDayContentColorChanged FINAL)
    Q_PROPERTY(QColor selectedDayContentColor READ selectedDayContentColor WRITE setSelectedDayContentColor NOTIFY selectedDayContentColorChanged FINAL)
    Q_PROPERTY(QColor disabledSelectedDayContentColor READ disabledSelectedDayContentColor WRITE setDisabledSelectedDayContentColor NOTIFY disabledSelectedDayContentColorChanged FINAL)
    Q_PROPERTY(QColor selectedDayContainerColor READ selectedDayContainerColor WRITE setSelectedDayContainerColor NOTIFY selectedDayContainerColorChanged FINAL)
    Q_PROPERTY(QColor disabledSelectedDayContainerColor READ disabledSelectedDayContainerColor WRITE setDisabledSelectedDayContainerColor NOTIFY disabledSelectedDayContainerColorChanged FINAL)
    Q_PROPERTY(QColor todayContentColor READ todayContentColor WRITE setTodayContentColor NOTIFY todayContentColorChanged FINAL)
    Q_PROPERTY(QColor todayDateBorderColor READ todayDateBorderColor WRITE setTodayDateBorderColor NOTIFY todayDateBorderColorChanged FINAL)
    Q_PROPERTY(QColor dayInSelectionRangeContentColor READ dayInSelectionRangeContentColor WRITE setDayInSelectionRangeContentColor NOTIFY dayInSelectionRangeContentColorChanged FINAL)
    Q_PROPERTY(QColor dayInSelectionRangeContainerColor READ dayInSelectionRangeContainerColor WRITE setDayInSelectionRangeContainerColor NOTIFY dayInSelectionRangeContainerColorChanged FINAL)
    Q_PROPERTY(QColor dividerColor READ dividerColor WRITE setDividerColor NOTIFY dividerColorChanged FINAL)
    Q_PROPERTY(TextFieldColors * dateTextFieldColors READ dateTextFieldColors WRITE setDateTextFieldColors NOTIFY dateTextFieldColorsChanged FINAL)

  public:
    explicit DatePickerColors(QObject *parent = nullptr);
    QColor _disabledInk() const { return m__disabledInk.get(); }
    QColor containerColor() const { return m_containerColor.get(); }
    void setContainerColor(QColor value);
    QColor titleContentColor() const { return m_titleContentColor.get(); }
    void setTitleContentColor(QColor value);
    QColor headlineContentColor() const { return m_headlineContentColor.get(); }
    void setHeadlineContentColor(QColor value);
    QColor weekdayContentColor() const { return m_weekdayContentColor.get(); }
    void setWeekdayContentColor(QColor value);
    QColor subheadContentColor() const { return m_subheadContentColor.get(); }
    void setSubheadContentColor(QColor value);
    QColor navigationContentColor() const { return m_navigationContentColor.get(); }
    void setNavigationContentColor(QColor value);
    QColor yearContentColor() const { return m_yearContentColor.get(); }
    void setYearContentColor(QColor value);
    QColor disabledYearContentColor() const { return m_disabledYearContentColor.get(); }
    void setDisabledYearContentColor(QColor value);
    QColor currentYearContentColor() const { return m_currentYearContentColor.get(); }
    void setCurrentYearContentColor(QColor value);
    QColor selectedYearContentColor() const { return m_selectedYearContentColor.get(); }
    void setSelectedYearContentColor(QColor value);
    QColor disabledSelectedYearContentColor() const { return m_disabledSelectedYearContentColor.get(); }
    void setDisabledSelectedYearContentColor(QColor value);
    QColor selectedYearContainerColor() const { return m_selectedYearContainerColor.get(); }
    void setSelectedYearContainerColor(QColor value);
    QColor disabledSelectedYearContainerColor() const { return m_disabledSelectedYearContainerColor.get(); }
    void setDisabledSelectedYearContainerColor(QColor value);
    QColor dayContentColor() const { return m_dayContentColor.get(); }
    void setDayContentColor(QColor value);
    QColor disabledDayContentColor() const { return m_disabledDayContentColor.get(); }
    void setDisabledDayContentColor(QColor value);
    QColor selectedDayContentColor() const { return m_selectedDayContentColor.get(); }
    void setSelectedDayContentColor(QColor value);
    QColor disabledSelectedDayContentColor() const { return m_disabledSelectedDayContentColor.get(); }
    void setDisabledSelectedDayContentColor(QColor value);
    QColor selectedDayContainerColor() const { return m_selectedDayContainerColor.get(); }
    void setSelectedDayContainerColor(QColor value);
    QColor disabledSelectedDayContainerColor() const { return m_disabledSelectedDayContainerColor.get(); }
    void setDisabledSelectedDayContainerColor(QColor value);
    QColor todayContentColor() const { return m_todayContentColor.get(); }
    void setTodayContentColor(QColor value);
    QColor todayDateBorderColor() const { return m_todayDateBorderColor.get(); }
    void setTodayDateBorderColor(QColor value);
    QColor dayInSelectionRangeContentColor() const { return m_dayInSelectionRangeContentColor.get(); }
    void setDayInSelectionRangeContentColor(QColor value);
    QColor dayInSelectionRangeContainerColor() const { return m_dayInSelectionRangeContainerColor.get(); }
    void setDayInSelectionRangeContainerColor(QColor value);
    QColor dividerColor() const { return m_dividerColor.get(); }
    void setDividerColor(QColor value);
    TextFieldColors *dateTextFieldColors() const { return m_dateTextFieldColors; }
    void setDateTextFieldColors(TextFieldColors *value);
    Q_INVOKABLE DatePickerColors *copy(const QVariantMap &overrides = {}) const;

  signals:
    void _disabledInkChanged();
    void containerColorChanged();
    void titleContentColorChanged();
    void headlineContentColorChanged();
    void weekdayContentColorChanged();
    void subheadContentColorChanged();
    void navigationContentColorChanged();
    void yearContentColorChanged();
    void disabledYearContentColorChanged();
    void currentYearContentColorChanged();
    void selectedYearContentColorChanged();
    void disabledSelectedYearContentColorChanged();
    void selectedYearContainerColorChanged();
    void disabledSelectedYearContainerColorChanged();
    void dayContentColorChanged();
    void disabledDayContentColorChanged();
    void selectedDayContentColorChanged();
    void disabledSelectedDayContentColorChanged();
    void selectedDayContainerColorChanged();
    void disabledSelectedDayContainerColorChanged();
    void todayContentColorChanged();
    void todayDateBorderColorChanged();
    void dayInSelectionRangeContentColorChanged();
    void dayInSelectionRangeContainerColorChanged();
    void dividerColorChanged();
    void dateTextFieldColorsChanged();

  private:
    void refresh();
    style::Value<QColor> m__disabledInk;
    style::Value<QColor> m_containerColor;
    style::Value<QColor> m_titleContentColor;
    style::Value<QColor> m_headlineContentColor;
    style::Value<QColor> m_weekdayContentColor;
    style::Value<QColor> m_subheadContentColor;
    style::Value<QColor> m_navigationContentColor;
    style::Value<QColor> m_yearContentColor;
    style::Value<QColor> m_disabledYearContentColor;
    style::Value<QColor> m_currentYearContentColor;
    style::Value<QColor> m_selectedYearContentColor;
    style::Value<QColor> m_disabledSelectedYearContentColor;
    style::Value<QColor> m_selectedYearContainerColor;
    style::Value<QColor> m_disabledSelectedYearContainerColor;
    style::Value<QColor> m_dayContentColor;
    style::Value<QColor> m_disabledDayContentColor;
    style::Value<QColor> m_selectedDayContentColor;
    style::Value<QColor> m_disabledSelectedDayContentColor;
    style::Value<QColor> m_selectedDayContainerColor;
    style::Value<QColor> m_disabledSelectedDayContainerColor;
    style::Value<QColor> m_todayContentColor;
    style::Value<QColor> m_todayDateBorderColor;
    style::Value<QColor> m_dayInSelectionRangeContentColor;
    style::Value<QColor> m_dayInSelectionRangeContainerColor;
    style::Value<QColor> m_dividerColor;
    button::Reference<TextFieldColors> m_dateTextFieldColors;
};

} // namespace md3e
