#pragma once

#include <QColor>
#include <QObject>
#include <QVariant>
#include <QtQml/qqmlregistration.h>

class QQmlEngine;
class QJSEngine;

namespace md3e {

class Appearance : public QObject {
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    Q_PROPERTY(QString name READ name CONSTANT FINAL)
    Q_PROPERTY(QString version READ version CONSTANT FINAL)
    Q_PROPERTY(QColor dividerColor READ dividerColor NOTIFY dividerColorChanged FINAL)
    Q_PROPERTY(QObject *spacing READ spacing CONSTANT FINAL)
    Q_PROPERTY(QObject *shapes READ shapes CONSTANT FINAL)
    Q_PROPERTY(QObject *elevation READ elevation CONSTANT FINAL)
    Q_PROPERTY(QObject *rounding READ rounding CONSTANT FINAL)
    Q_PROPERTY(QObject *curves READ curves CONSTANT FINAL)
    Q_PROPERTY(QObject *durations READ durations CONSTANT FINAL)
    Q_PROPERTY(QObject *navigationRail READ navigationRail CONSTANT FINAL)
    Q_PROPERTY(QObject *navigationBar READ navigationBar CONSTANT FINAL)
    Q_PROPERTY(QObject *progressIndicator READ progressIndicator CONSTANT FINAL)
    Q_PROPERTY(QObject *loadingIndicator READ loadingIndicator CONSTANT FINAL)
    Q_PROPERTY(QObject *list READ list CONSTANT FINAL)
    Q_PROPERTY(QObject *divider READ divider CONSTANT FINAL)
    Q_PROPERTY(QObject *snackbar READ snackbar CONSTANT FINAL)
    Q_PROPERTY(QObject *slider READ slider CONSTANT FINAL)
    Q_PROPERTY(QObject *sideSheet READ sideSheet CONSTANT FINAL)
    Q_PROPERTY(QObject *bottomSheet READ bottomSheet CONSTANT FINAL)
    Q_PROPERTY(QObject *dialog READ dialog CONSTANT FINAL)
    Q_PROPERTY(QObject *toolbar READ toolbar CONSTANT FINAL)
    Q_PROPERTY(QObject *appBar READ appBar CONSTANT FINAL)
    Q_PROPERTY(QObject *search READ search CONSTANT FINAL)
    Q_PROPERTY(QObject *scrollField READ scrollField CONSTANT FINAL)
    Q_PROPERTY(QObject *timePicker READ timePicker CONSTANT FINAL)
    Q_PROPERTY(QObject *datePicker READ datePicker CONSTANT FINAL)
    Q_PROPERTY(QObject *chip READ chip CONSTANT FINAL)
    Q_PROPERTY(QObject *textField READ textField CONSTANT FINAL)
    Q_PROPERTY(QObject *tabs READ tabs CONSTANT FINAL)
    Q_PROPERTY(QObject *switchControl READ switchControl CONSTANT FINAL)
    Q_PROPERTY(QObject *radioButton READ radioButton CONSTANT FINAL)
    Q_PROPERTY(QObject *checkBox READ checkBox CONSTANT FINAL)
    Q_PROPERTY(QObject *carousel READ carousel CONSTANT FINAL)
    Q_PROPERTY(QObject *card READ card CONSTANT FINAL)
    Q_PROPERTY(QObject *badge READ badge CONSTANT FINAL)
    Q_PROPERTY(QObject *tooltip READ tooltip CONSTANT FINAL)
    Q_PROPERTY(QObject *fab READ fab CONSTANT FINAL)
    Q_PROPERTY(QObject *menu READ menu CONSTANT FINAL)
    Q_PROPERTY(QObject *fabMenu READ fabMenu CONSTANT FINAL)
    Q_PROPERTY(QObject *splitButton READ splitButton CONSTANT FINAL)
    Q_PROPERTY(QObject *buttonGroup READ buttonGroup CONSTANT FINAL)
    Q_PROPERTY(QObject *button READ button CONSTANT FINAL)
    Q_PROPERTY(QObject *iconButton READ iconButton CONSTANT FINAL)
    Q_PROPERTY(QObject *defaultSpatial READ defaultSpatial CONSTANT FINAL)
    Q_PROPERTY(QObject *fastSpatial READ fastSpatial CONSTANT FINAL)
    Q_PROPERTY(QObject *fastEffects READ fastEffects CONSTANT FINAL)
    Q_PROPERTY(QObject *slowEffects READ slowEffects CONSTANT FINAL)
    Q_PROPERTY(QObject *animation READ animation CONSTANT FINAL)
    Q_PROPERTY(QObject *interaction READ interaction CONSTANT FINAL)

  public:
    static Appearance *instance();
    static Appearance *create(QQmlEngine *, QJSEngine *);
    static QVariant token(const char *path);
    Q_INVOKABLE QColor contentColorFor(const QColor &background) const;
    QString name() const { return QStringLiteral("MD3E.Theme"); }
    QString version() const { return QStringLiteral("0.1.0"); }
    QColor dividerColor() const;
    QObject *spacing() const;
    QObject *shapes() const;
    QObject *elevation() const;
    QObject *rounding() const;
    QObject *curves() const;
    QObject *durations() const;
    QObject *navigationRail() const;
    QObject *navigationBar() const;
    QObject *progressIndicator() const;
    QObject *loadingIndicator() const;
    QObject *list() const;
    QObject *divider() const;
    QObject *snackbar() const;
    QObject *slider() const;
    QObject *sideSheet() const;
    QObject *bottomSheet() const;
    QObject *dialog() const;
    QObject *toolbar() const;
    QObject *appBar() const;
    QObject *search() const;
    QObject *scrollField() const;
    QObject *timePicker() const;
    QObject *datePicker() const;
    QObject *chip() const;
    QObject *textField() const;
    QObject *tabs() const;
    QObject *switchControl() const;
    QObject *radioButton() const;
    QObject *checkBox() const;
    QObject *carousel() const;
    QObject *card() const;
    QObject *badge() const;
    QObject *tooltip() const;
    QObject *fab() const;
    QObject *menu() const;
    QObject *fabMenu() const;
    QObject *splitButton() const;
    QObject *buttonGroup() const;
    QObject *button() const;
    QObject *iconButton() const;
    QObject *defaultSpatial() const;
    QObject *fastSpatial() const;
    QObject *fastEffects() const;
    QObject *slowEffects() const;
    QObject *animation() const;
    QObject *interaction() const;

  signals:
    void tokensChanged();
    void dividerColorChanged();

  private:
    Appearance();
    mutable QObject *m_spacing = nullptr;
    mutable QObject *m_shapes = nullptr;
    mutable QObject *m_elevation = nullptr;
    mutable QObject *m_rounding = nullptr;
    mutable QObject *m_curves = nullptr;
    mutable QObject *m_durations = nullptr;
    mutable QObject *m_navigationRail = nullptr;
    mutable QObject *m_navigationBar = nullptr;
    mutable QObject *m_progressIndicator = nullptr;
    mutable QObject *m_loadingIndicator = nullptr;
    mutable QObject *m_list = nullptr;
    mutable QObject *m_divider = nullptr;
    mutable QObject *m_snackbar = nullptr;
    mutable QObject *m_slider = nullptr;
    mutable QObject *m_sideSheet = nullptr;
    mutable QObject *m_bottomSheet = nullptr;
    mutable QObject *m_dialog = nullptr;
    mutable QObject *m_toolbar = nullptr;
    mutable QObject *m_appBar = nullptr;
    mutable QObject *m_search = nullptr;
    mutable QObject *m_scrollField = nullptr;
    mutable QObject *m_timePicker = nullptr;
    mutable QObject *m_datePicker = nullptr;
    mutable QObject *m_chip = nullptr;
    mutable QObject *m_textField = nullptr;
    mutable QObject *m_tabs = nullptr;
    mutable QObject *m_switchControl = nullptr;
    mutable QObject *m_radioButton = nullptr;
    mutable QObject *m_checkBox = nullptr;
    mutable QObject *m_carousel = nullptr;
    mutable QObject *m_card = nullptr;
    mutable QObject *m_badge = nullptr;
    mutable QObject *m_tooltip = nullptr;
    mutable QObject *m_fab = nullptr;
    mutable QObject *m_menu = nullptr;
    mutable QObject *m_fabMenu = nullptr;
    mutable QObject *m_splitButton = nullptr;
    mutable QObject *m_buttonGroup = nullptr;
    mutable QObject *m_button = nullptr;
    mutable QObject *m_iconButton = nullptr;
    mutable QObject *m_defaultSpatial = nullptr;
    mutable QObject *m_fastSpatial = nullptr;
    mutable QObject *m_fastEffects = nullptr;
    mutable QObject *m_slowEffects = nullptr;
    mutable QObject *m_animation = nullptr;
};

} // namespace md3e
