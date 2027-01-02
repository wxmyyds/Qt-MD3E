#pragma once

#include "PickerDialog.h"
#include "../DatePickerColors/DatePickerColors.h"

namespace md3e {
namespace message { class Viewport; }

class DatePickerDialog : public PickerDialog {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(qreal tonalElevation READ tonalElevation WRITE setTonalElevation NOTIFY tonalElevationChanged FINAL)
    Q_PROPERTY(DatePickerColors *colors READ colors WRITE setColors NOTIFY colorsChanged FINAL)

  public:
    explicit DatePickerDialog(QQuickItem *parent = nullptr);
    ~DatePickerDialog() override;
    qreal tonalElevation() const { return m_tone; }
    void setTonalElevation(qreal value);
    DatePickerColors *colors() const { return m_colors; }
    void setColors(DatePickerColors *value);

  signals:
    void tonalElevationChanged();
    void colorsChanged();

  protected:
    void updatePolish() override;

  private slots:
    void watchBody();
    void bodySizeChanged();

  private:
    QSizeF layout(qreal maximumWidth) override;
    void revealFocus();
    void resetScroll();
    message::Viewport *const m_viewport;
    QPointer<QQuickItem> m_picker;
    QList<QMetaObject::Connection> m_observers;
    QMetaObject::Connection m_focusObserver;
    button::Reference<DatePickerColors> m_colors;
    qreal m_tone = 0;
    bool m_sizing = false;
};

} // namespace md3e
