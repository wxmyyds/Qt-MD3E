#pragma once

#include <QColor>
#include <QHash>
#include <QObject>
#include <QString>
#include <QStringList>
#include <QVariantMap>
#include <QVector>
#include <QtQml/qqmlregistration.h>

class QQmlEngine;
class QJSEngine;

namespace md3e {

// Live MD3 semantic palette for MD3E.Color. Raw m3 roles default to the
// Clavis project palette (spec 2021, seed #669cb1) per Light/Dark mode and can
// be replaced by any ColorEngine through MD3E.Theme. Derived col* roles mirror
// the source project Appearance.colors formulas. Every raw or derived role can
// also be overridden explicitly through setRole() or the property setter; the
// overrides always win over computed values.
class ColorPalette : public QObject {
    Q_OBJECT
    QML_SINGLETON
    QML_NAMED_ELEMENT(ColorScheme)

    Q_PROPERTY(QStringList roleNames READ roleNames CONSTANT)
    Q_PROPERTY(QColor sourceColor READ sourceColor WRITE setSourceColor NOTIFY sourceColorChanged)
    Q_PROPERTY(bool dark READ dark WRITE setDark NOTIFY darkChanged)
    Q_PROPERTY(qreal backgroundTransparency READ backgroundTransparency WRITE setBackgroundTransparency NOTIFY appearanceChanged)
    Q_PROPERTY(qreal contentTransparency READ contentTransparency WRITE setContentTransparency NOTIFY appearanceChanged)
    Q_PROPERTY(QObject *colors READ colors CONSTANT)
    Q_PROPERTY(QObject *m3colors READ colors CONSTANT)
    Q_PROPERTY(QColor m3background READ m3background WRITE set_m3background NOTIFY roleValueChanged)
    Q_PROPERTY(QColor m3onBackground READ m3onBackground WRITE set_m3onBackground NOTIFY roleValueChanged)
    Q_PROPERTY(QColor m3surface READ m3surface WRITE set_m3surface NOTIFY roleValueChanged)
    Q_PROPERTY(QColor m3onSurface READ m3onSurface WRITE set_m3onSurface NOTIFY roleValueChanged)
    Q_PROPERTY(QColor m3surfaceVariant READ m3surfaceVariant WRITE set_m3surfaceVariant NOTIFY roleValueChanged)
    Q_PROPERTY(QColor m3onSurfaceVariant READ m3onSurfaceVariant WRITE set_m3onSurfaceVariant NOTIFY roleValueChanged)
    Q_PROPERTY(QColor m3surfaceDim READ m3surfaceDim WRITE set_m3surfaceDim NOTIFY roleValueChanged)
    Q_PROPERTY(QColor m3surfaceBright READ m3surfaceBright WRITE set_m3surfaceBright NOTIFY roleValueChanged)
    Q_PROPERTY(QColor m3surfaceContainerLowest READ m3surfaceContainerLowest WRITE set_m3surfaceContainerLowest NOTIFY roleValueChanged)
    Q_PROPERTY(QColor m3surfaceContainerLow READ m3surfaceContainerLow WRITE set_m3surfaceContainerLow NOTIFY roleValueChanged)
    Q_PROPERTY(QColor m3surfaceContainer READ m3surfaceContainer WRITE set_m3surfaceContainer NOTIFY roleValueChanged)
    Q_PROPERTY(QColor m3surfaceContainerHigh READ m3surfaceContainerHigh WRITE set_m3surfaceContainerHigh NOTIFY roleValueChanged)
    Q_PROPERTY(QColor m3surfaceContainerHighest READ m3surfaceContainerHighest WRITE set_m3surfaceContainerHighest NOTIFY roleValueChanged)
    Q_PROPERTY(QColor m3surfaceTint READ m3surfaceTint WRITE set_m3surfaceTint NOTIFY roleValueChanged)
    Q_PROPERTY(QColor m3inverseSurface READ m3inverseSurface WRITE set_m3inverseSurface NOTIFY roleValueChanged)
    Q_PROPERTY(QColor m3inverseOnSurface READ m3inverseOnSurface WRITE set_m3inverseOnSurface NOTIFY roleValueChanged)
    Q_PROPERTY(QColor m3inversePrimary READ m3inversePrimary WRITE set_m3inversePrimary NOTIFY roleValueChanged)
    Q_PROPERTY(QColor m3outline READ m3outline WRITE set_m3outline NOTIFY roleValueChanged)
    Q_PROPERTY(QColor m3outlineVariant READ m3outlineVariant WRITE set_m3outlineVariant NOTIFY roleValueChanged)
    Q_PROPERTY(QColor m3scrim READ m3scrim WRITE set_m3scrim NOTIFY roleValueChanged)
    Q_PROPERTY(QColor m3shadow READ m3shadow WRITE set_m3shadow NOTIFY roleValueChanged)
    Q_PROPERTY(QColor m3primary READ m3primary WRITE set_m3primary NOTIFY roleValueChanged)
    Q_PROPERTY(QColor m3onPrimary READ m3onPrimary WRITE set_m3onPrimary NOTIFY roleValueChanged)
    Q_PROPERTY(QColor m3primaryContainer READ m3primaryContainer WRITE set_m3primaryContainer NOTIFY roleValueChanged)
    Q_PROPERTY(QColor m3onPrimaryContainer READ m3onPrimaryContainer WRITE set_m3onPrimaryContainer NOTIFY roleValueChanged)
    Q_PROPERTY(QColor m3primaryFixed READ m3primaryFixed WRITE set_m3primaryFixed NOTIFY roleValueChanged)
    Q_PROPERTY(QColor m3primaryFixedDim READ m3primaryFixedDim WRITE set_m3primaryFixedDim NOTIFY roleValueChanged)
    Q_PROPERTY(QColor m3onPrimaryFixed READ m3onPrimaryFixed WRITE set_m3onPrimaryFixed NOTIFY roleValueChanged)
    Q_PROPERTY(QColor m3onPrimaryFixedVariant READ m3onPrimaryFixedVariant WRITE set_m3onPrimaryFixedVariant NOTIFY roleValueChanged)
    Q_PROPERTY(QColor m3secondary READ m3secondary WRITE set_m3secondary NOTIFY roleValueChanged)
    Q_PROPERTY(QColor m3onSecondary READ m3onSecondary WRITE set_m3onSecondary NOTIFY roleValueChanged)
    Q_PROPERTY(QColor m3secondaryContainer READ m3secondaryContainer WRITE set_m3secondaryContainer NOTIFY roleValueChanged)
    Q_PROPERTY(QColor m3onSecondaryContainer READ m3onSecondaryContainer WRITE set_m3onSecondaryContainer NOTIFY roleValueChanged)
    Q_PROPERTY(QColor m3secondaryFixed READ m3secondaryFixed WRITE set_m3secondaryFixed NOTIFY roleValueChanged)
    Q_PROPERTY(QColor m3secondaryFixedDim READ m3secondaryFixedDim WRITE set_m3secondaryFixedDim NOTIFY roleValueChanged)
    Q_PROPERTY(QColor m3onSecondaryFixed READ m3onSecondaryFixed WRITE set_m3onSecondaryFixed NOTIFY roleValueChanged)
    Q_PROPERTY(QColor m3onSecondaryFixedVariant READ m3onSecondaryFixedVariant WRITE set_m3onSecondaryFixedVariant NOTIFY roleValueChanged)
    Q_PROPERTY(QColor m3tertiary READ m3tertiary WRITE set_m3tertiary NOTIFY roleValueChanged)
    Q_PROPERTY(QColor m3onTertiary READ m3onTertiary WRITE set_m3onTertiary NOTIFY roleValueChanged)
    Q_PROPERTY(QColor m3tertiaryContainer READ m3tertiaryContainer WRITE set_m3tertiaryContainer NOTIFY roleValueChanged)
    Q_PROPERTY(QColor m3onTertiaryContainer READ m3onTertiaryContainer WRITE set_m3onTertiaryContainer NOTIFY roleValueChanged)
    Q_PROPERTY(QColor m3tertiaryFixed READ m3tertiaryFixed WRITE set_m3tertiaryFixed NOTIFY roleValueChanged)
    Q_PROPERTY(QColor m3tertiaryFixedDim READ m3tertiaryFixedDim WRITE set_m3tertiaryFixedDim NOTIFY roleValueChanged)
    Q_PROPERTY(QColor m3onTertiaryFixed READ m3onTertiaryFixed WRITE set_m3onTertiaryFixed NOTIFY roleValueChanged)
    Q_PROPERTY(QColor m3onTertiaryFixedVariant READ m3onTertiaryFixedVariant WRITE set_m3onTertiaryFixedVariant NOTIFY roleValueChanged)
    Q_PROPERTY(QColor m3error READ m3error WRITE set_m3error NOTIFY roleValueChanged)
    Q_PROPERTY(QColor m3onError READ m3onError WRITE set_m3onError NOTIFY roleValueChanged)
    Q_PROPERTY(QColor m3errorContainer READ m3errorContainer WRITE set_m3errorContainer NOTIFY roleValueChanged)
    Q_PROPERTY(QColor m3onErrorContainer READ m3onErrorContainer WRITE set_m3onErrorContainer NOTIFY roleValueChanged)
    Q_PROPERTY(QColor colSubtext READ colSubtext WRITE set_colSubtext NOTIFY roleValueChanged)
    Q_PROPERTY(QColor colLayer0Base READ colLayer0Base WRITE set_colLayer0Base NOTIFY roleValueChanged)
    Q_PROPERTY(QColor colLayer0 READ colLayer0 WRITE set_colLayer0 NOTIFY roleValueChanged)
    Q_PROPERTY(QColor colOnLayer0 READ colOnLayer0 WRITE set_colOnLayer0 NOTIFY roleValueChanged)
    Q_PROPERTY(QColor colLayer0Hover READ colLayer0Hover WRITE set_colLayer0Hover NOTIFY roleValueChanged)
    Q_PROPERTY(QColor colLayer0Active READ colLayer0Active WRITE set_colLayer0Active NOTIFY roleValueChanged)
    Q_PROPERTY(QColor colLayer0Border READ colLayer0Border WRITE set_colLayer0Border NOTIFY roleValueChanged)
    Q_PROPERTY(QColor colLayer1Base READ colLayer1Base WRITE set_colLayer1Base NOTIFY roleValueChanged)
    Q_PROPERTY(QColor colLayer1 READ colLayer1 WRITE set_colLayer1 NOTIFY roleValueChanged)
    Q_PROPERTY(QColor colOnLayer1 READ colOnLayer1 WRITE set_colOnLayer1 NOTIFY roleValueChanged)
    Q_PROPERTY(QColor colOnLayer1Inactive READ colOnLayer1Inactive WRITE set_colOnLayer1Inactive NOTIFY roleValueChanged)
    Q_PROPERTY(QColor colLayer1Hover READ colLayer1Hover WRITE set_colLayer1Hover NOTIFY roleValueChanged)
    Q_PROPERTY(QColor colLayer1Active READ colLayer1Active WRITE set_colLayer1Active NOTIFY roleValueChanged)
    Q_PROPERTY(QColor colLayer2Base READ colLayer2Base WRITE set_colLayer2Base NOTIFY roleValueChanged)
    Q_PROPERTY(QColor colLayer2 READ colLayer2 WRITE set_colLayer2 NOTIFY roleValueChanged)
    Q_PROPERTY(QColor colLayer2Hover READ colLayer2Hover WRITE set_colLayer2Hover NOTIFY roleValueChanged)
    Q_PROPERTY(QColor colLayer2Active READ colLayer2Active WRITE set_colLayer2Active NOTIFY roleValueChanged)
    Q_PROPERTY(QColor colLayer2Disabled READ colLayer2Disabled WRITE set_colLayer2Disabled NOTIFY roleValueChanged)
    Q_PROPERTY(QColor colOnLayer2 READ colOnLayer2 WRITE set_colOnLayer2 NOTIFY roleValueChanged)
    Q_PROPERTY(QColor colOnLayer2Disabled READ colOnLayer2Disabled WRITE set_colOnLayer2Disabled NOTIFY roleValueChanged)
    Q_PROPERTY(QColor colLayer3Base READ colLayer3Base WRITE set_colLayer3Base NOTIFY roleValueChanged)
    Q_PROPERTY(QColor colLayer3 READ colLayer3 WRITE set_colLayer3 NOTIFY roleValueChanged)
    Q_PROPERTY(QColor colLayer3Hover READ colLayer3Hover WRITE set_colLayer3Hover NOTIFY roleValueChanged)
    Q_PROPERTY(QColor colLayer3Active READ colLayer3Active WRITE set_colLayer3Active NOTIFY roleValueChanged)
    Q_PROPERTY(QColor colOnLayer3 READ colOnLayer3 WRITE set_colOnLayer3 NOTIFY roleValueChanged)
    Q_PROPERTY(QColor colLayer4Base READ colLayer4Base WRITE set_colLayer4Base NOTIFY roleValueChanged)
    Q_PROPERTY(QColor colLayer4 READ colLayer4 WRITE set_colLayer4 NOTIFY roleValueChanged)
    Q_PROPERTY(QColor colLayer4Hover READ colLayer4Hover WRITE set_colLayer4Hover NOTIFY roleValueChanged)
    Q_PROPERTY(QColor colLayer4Active READ colLayer4Active WRITE set_colLayer4Active NOTIFY roleValueChanged)
    Q_PROPERTY(QColor colOnLayer4 READ colOnLayer4 WRITE set_colOnLayer4 NOTIFY roleValueChanged)
    Q_PROPERTY(QColor colPrimary READ colPrimary WRITE set_colPrimary NOTIFY roleValueChanged)
    Q_PROPERTY(QColor colOnPrimary READ colOnPrimary WRITE set_colOnPrimary NOTIFY roleValueChanged)
    Q_PROPERTY(QColor colPrimaryHover READ colPrimaryHover WRITE set_colPrimaryHover NOTIFY roleValueChanged)
    Q_PROPERTY(QColor colPrimaryActive READ colPrimaryActive WRITE set_colPrimaryActive NOTIFY roleValueChanged)
    Q_PROPERTY(QColor colPrimaryContainer READ colPrimaryContainer WRITE set_colPrimaryContainer NOTIFY roleValueChanged)
    Q_PROPERTY(QColor colOnPrimaryContainer READ colOnPrimaryContainer WRITE set_colOnPrimaryContainer NOTIFY roleValueChanged)
    Q_PROPERTY(QColor colPrimaryContainerHover READ colPrimaryContainerHover WRITE set_colPrimaryContainerHover NOTIFY roleValueChanged)
    Q_PROPERTY(QColor colPrimaryContainerActive READ colPrimaryContainerActive WRITE set_colPrimaryContainerActive NOTIFY roleValueChanged)
    Q_PROPERTY(QColor colPrimaryFixed READ colPrimaryFixed WRITE set_colPrimaryFixed NOTIFY roleValueChanged)
    Q_PROPERTY(QColor colPrimaryFixedDim READ colPrimaryFixedDim WRITE set_colPrimaryFixedDim NOTIFY roleValueChanged)
    Q_PROPERTY(QColor colOnPrimaryFixed READ colOnPrimaryFixed WRITE set_colOnPrimaryFixed NOTIFY roleValueChanged)
    Q_PROPERTY(QColor colOnPrimaryFixedVariant READ colOnPrimaryFixedVariant WRITE set_colOnPrimaryFixedVariant NOTIFY roleValueChanged)
    Q_PROPERTY(QColor colSecondary READ colSecondary WRITE set_colSecondary NOTIFY roleValueChanged)
    Q_PROPERTY(QColor colOnSecondary READ colOnSecondary WRITE set_colOnSecondary NOTIFY roleValueChanged)
    Q_PROPERTY(QColor colSecondaryHover READ colSecondaryHover WRITE set_colSecondaryHover NOTIFY roleValueChanged)
    Q_PROPERTY(QColor colSecondaryActive READ colSecondaryActive WRITE set_colSecondaryActive NOTIFY roleValueChanged)
    Q_PROPERTY(QColor colSecondaryContainer READ colSecondaryContainer WRITE set_colSecondaryContainer NOTIFY roleValueChanged)
    Q_PROPERTY(QColor colOnSecondaryContainer READ colOnSecondaryContainer WRITE set_colOnSecondaryContainer NOTIFY roleValueChanged)
    Q_PROPERTY(QColor colSecondaryContainerHover READ colSecondaryContainerHover WRITE set_colSecondaryContainerHover NOTIFY roleValueChanged)
    Q_PROPERTY(QColor colSecondaryContainerActive READ colSecondaryContainerActive WRITE set_colSecondaryContainerActive NOTIFY roleValueChanged)
    Q_PROPERTY(QColor colSecondaryFixed READ colSecondaryFixed WRITE set_colSecondaryFixed NOTIFY roleValueChanged)
    Q_PROPERTY(QColor colSecondaryFixedDim READ colSecondaryFixedDim WRITE set_colSecondaryFixedDim NOTIFY roleValueChanged)
    Q_PROPERTY(QColor colOnSecondaryFixed READ colOnSecondaryFixed WRITE set_colOnSecondaryFixed NOTIFY roleValueChanged)
    Q_PROPERTY(QColor colOnSecondaryFixedVariant READ colOnSecondaryFixedVariant WRITE set_colOnSecondaryFixedVariant NOTIFY roleValueChanged)
    Q_PROPERTY(QColor colTertiary READ colTertiary WRITE set_colTertiary NOTIFY roleValueChanged)
    Q_PROPERTY(QColor colOnTertiary READ colOnTertiary WRITE set_colOnTertiary NOTIFY roleValueChanged)
    Q_PROPERTY(QColor colTertiaryHover READ colTertiaryHover WRITE set_colTertiaryHover NOTIFY roleValueChanged)
    Q_PROPERTY(QColor colTertiaryActive READ colTertiaryActive WRITE set_colTertiaryActive NOTIFY roleValueChanged)
    Q_PROPERTY(QColor colTertiaryContainer READ colTertiaryContainer WRITE set_colTertiaryContainer NOTIFY roleValueChanged)
    Q_PROPERTY(QColor colOnTertiaryContainer READ colOnTertiaryContainer WRITE set_colOnTertiaryContainer NOTIFY roleValueChanged)
    Q_PROPERTY(QColor colTertiaryContainerHover READ colTertiaryContainerHover WRITE set_colTertiaryContainerHover NOTIFY roleValueChanged)
    Q_PROPERTY(QColor colTertiaryContainerActive READ colTertiaryContainerActive WRITE set_colTertiaryContainerActive NOTIFY roleValueChanged)
    Q_PROPERTY(QColor colTertiaryFixed READ colTertiaryFixed WRITE set_colTertiaryFixed NOTIFY roleValueChanged)
    Q_PROPERTY(QColor colTertiaryFixedDim READ colTertiaryFixedDim WRITE set_colTertiaryFixedDim NOTIFY roleValueChanged)
    Q_PROPERTY(QColor colOnTertiaryFixed READ colOnTertiaryFixed WRITE set_colOnTertiaryFixed NOTIFY roleValueChanged)
    Q_PROPERTY(QColor colOnTertiaryFixedVariant READ colOnTertiaryFixedVariant WRITE set_colOnTertiaryFixedVariant NOTIFY roleValueChanged)
    Q_PROPERTY(QColor colBackgroundSurfaceContainer READ colBackgroundSurfaceContainer WRITE set_colBackgroundSurfaceContainer NOTIFY roleValueChanged)
    Q_PROPERTY(QColor colSurfaceContainerLow READ colSurfaceContainerLow WRITE set_colSurfaceContainerLow NOTIFY roleValueChanged)
    Q_PROPERTY(QColor colSurfaceContainer READ colSurfaceContainer WRITE set_colSurfaceContainer NOTIFY roleValueChanged)
    Q_PROPERTY(QColor colSurfaceContainerHigh READ colSurfaceContainerHigh WRITE set_colSurfaceContainerHigh NOTIFY roleValueChanged)
    Q_PROPERTY(QColor colSurfaceContainerHighest READ colSurfaceContainerHighest WRITE set_colSurfaceContainerHighest NOTIFY roleValueChanged)
    Q_PROPERTY(QColor colSurfaceContainerHighestHover READ colSurfaceContainerHighestHover WRITE set_colSurfaceContainerHighestHover NOTIFY roleValueChanged)
    Q_PROPERTY(QColor colSurfaceContainerHighestActive READ colSurfaceContainerHighestActive WRITE set_colSurfaceContainerHighestActive NOTIFY roleValueChanged)
    Q_PROPERTY(QColor colOnSurface READ colOnSurface WRITE set_colOnSurface NOTIFY roleValueChanged)
    Q_PROPERTY(QColor colOnSurfaceVariant READ colOnSurfaceVariant WRITE set_colOnSurfaceVariant NOTIFY roleValueChanged)
    Q_PROPERTY(QColor colInversePrimary READ colInversePrimary WRITE set_colInversePrimary NOTIFY roleValueChanged)
    Q_PROPERTY(QColor colOnImage READ colOnImage WRITE set_colOnImage NOTIFY roleValueChanged)
    Q_PROPERTY(QColor colOnImageMuted READ colOnImageMuted WRITE set_colOnImageMuted NOTIFY roleValueChanged)
    Q_PROPERTY(QColor colWeatherCardSurface READ colWeatherCardSurface WRITE set_colWeatherCardSurface NOTIFY roleValueChanged)
    Q_PROPERTY(QColor colOnWeatherCardSurface READ colOnWeatherCardSurface WRITE set_colOnWeatherCardSurface NOTIFY roleValueChanged)
    Q_PROPERTY(QColor colOnWeatherCardSurfaceVariant READ colOnWeatherCardSurfaceVariant WRITE set_colOnWeatherCardSurfaceVariant NOTIFY roleValueChanged)
    Q_PROPERTY(QColor colTooltip READ colTooltip WRITE set_colTooltip NOTIFY roleValueChanged)
    Q_PROPERTY(QColor colOnTooltip READ colOnTooltip WRITE set_colOnTooltip NOTIFY roleValueChanged)
    Q_PROPERTY(QColor colScrim READ colScrim WRITE set_colScrim NOTIFY roleValueChanged)
    Q_PROPERTY(QColor colShadow READ colShadow WRITE set_colShadow NOTIFY roleValueChanged)
    Q_PROPERTY(QColor colOutline READ colOutline WRITE set_colOutline NOTIFY roleValueChanged)
    Q_PROPERTY(QColor colOutlineVariant READ colOutlineVariant WRITE set_colOutlineVariant NOTIFY roleValueChanged)
    Q_PROPERTY(QColor colError READ colError WRITE set_colError NOTIFY roleValueChanged)
    Q_PROPERTY(QColor colOnError READ colOnError WRITE set_colOnError NOTIFY roleValueChanged)
    Q_PROPERTY(QColor colErrorHover READ colErrorHover WRITE set_colErrorHover NOTIFY roleValueChanged)
    Q_PROPERTY(QColor colErrorActive READ colErrorActive WRITE set_colErrorActive NOTIFY roleValueChanged)
    Q_PROPERTY(QColor colErrorContainer READ colErrorContainer WRITE set_colErrorContainer NOTIFY roleValueChanged)
    Q_PROPERTY(QColor colOnErrorContainer READ colOnErrorContainer WRITE set_colOnErrorContainer NOTIFY roleValueChanged)
    Q_PROPERTY(QColor colErrorContainerHover READ colErrorContainerHover WRITE set_colErrorContainerHover NOTIFY roleValueChanged)
    Q_PROPERTY(QColor colErrorContainerActive READ colErrorContainerActive WRITE set_colErrorContainerActive NOTIFY roleValueChanged)

  public:
    explicit ColorPalette(QObject *parent);
    static ColorPalette *instance();
    static ColorPalette *create(QQmlEngine *engine, QJSEngine *jsEngine);

    QStringList roleNames() const;
    QColor sourceColor() const;
    void setSourceColor(const QColor &color);
    bool dark() const;
    void setDark(bool dark);
    qreal backgroundTransparency() const;
    void setBackgroundTransparency(qreal value);
    qreal contentTransparency() const;
    void setContentTransparency(qreal value);
    QObject *colors();
    QColor m3background() const;
    void set_m3background(const QColor &color);
    QColor m3onBackground() const;
    void set_m3onBackground(const QColor &color);
    QColor m3surface() const;
    void set_m3surface(const QColor &color);
    QColor m3onSurface() const;
    void set_m3onSurface(const QColor &color);
    QColor m3surfaceVariant() const;
    void set_m3surfaceVariant(const QColor &color);
    QColor m3onSurfaceVariant() const;
    void set_m3onSurfaceVariant(const QColor &color);
    QColor m3surfaceDim() const;
    void set_m3surfaceDim(const QColor &color);
    QColor m3surfaceBright() const;
    void set_m3surfaceBright(const QColor &color);
    QColor m3surfaceContainerLowest() const;
    void set_m3surfaceContainerLowest(const QColor &color);
    QColor m3surfaceContainerLow() const;
    void set_m3surfaceContainerLow(const QColor &color);
    QColor m3surfaceContainer() const;
    void set_m3surfaceContainer(const QColor &color);
    QColor m3surfaceContainerHigh() const;
    void set_m3surfaceContainerHigh(const QColor &color);
    QColor m3surfaceContainerHighest() const;
    void set_m3surfaceContainerHighest(const QColor &color);
    QColor m3surfaceTint() const;
    void set_m3surfaceTint(const QColor &color);
    QColor m3inverseSurface() const;
    void set_m3inverseSurface(const QColor &color);
    QColor m3inverseOnSurface() const;
    void set_m3inverseOnSurface(const QColor &color);
    QColor m3inversePrimary() const;
    void set_m3inversePrimary(const QColor &color);
    QColor m3outline() const;
    void set_m3outline(const QColor &color);
    QColor m3outlineVariant() const;
    void set_m3outlineVariant(const QColor &color);
    QColor m3scrim() const;
    void set_m3scrim(const QColor &color);
    QColor m3shadow() const;
    void set_m3shadow(const QColor &color);
    QColor m3primary() const;
    void set_m3primary(const QColor &color);
    QColor m3onPrimary() const;
    void set_m3onPrimary(const QColor &color);
    QColor m3primaryContainer() const;
    void set_m3primaryContainer(const QColor &color);
    QColor m3onPrimaryContainer() const;
    void set_m3onPrimaryContainer(const QColor &color);
    QColor m3primaryFixed() const;
    void set_m3primaryFixed(const QColor &color);
    QColor m3primaryFixedDim() const;
    void set_m3primaryFixedDim(const QColor &color);
    QColor m3onPrimaryFixed() const;
    void set_m3onPrimaryFixed(const QColor &color);
    QColor m3onPrimaryFixedVariant() const;
    void set_m3onPrimaryFixedVariant(const QColor &color);
    QColor m3secondary() const;
    void set_m3secondary(const QColor &color);
    QColor m3onSecondary() const;
    void set_m3onSecondary(const QColor &color);
    QColor m3secondaryContainer() const;
    void set_m3secondaryContainer(const QColor &color);
    QColor m3onSecondaryContainer() const;
    void set_m3onSecondaryContainer(const QColor &color);
    QColor m3secondaryFixed() const;
    void set_m3secondaryFixed(const QColor &color);
    QColor m3secondaryFixedDim() const;
    void set_m3secondaryFixedDim(const QColor &color);
    QColor m3onSecondaryFixed() const;
    void set_m3onSecondaryFixed(const QColor &color);
    QColor m3onSecondaryFixedVariant() const;
    void set_m3onSecondaryFixedVariant(const QColor &color);
    QColor m3tertiary() const;
    void set_m3tertiary(const QColor &color);
    QColor m3onTertiary() const;
    void set_m3onTertiary(const QColor &color);
    QColor m3tertiaryContainer() const;
    void set_m3tertiaryContainer(const QColor &color);
    QColor m3onTertiaryContainer() const;
    void set_m3onTertiaryContainer(const QColor &color);
    QColor m3tertiaryFixed() const;
    void set_m3tertiaryFixed(const QColor &color);
    QColor m3tertiaryFixedDim() const;
    void set_m3tertiaryFixedDim(const QColor &color);
    QColor m3onTertiaryFixed() const;
    void set_m3onTertiaryFixed(const QColor &color);
    QColor m3onTertiaryFixedVariant() const;
    void set_m3onTertiaryFixedVariant(const QColor &color);
    QColor m3error() const;
    void set_m3error(const QColor &color);
    QColor m3onError() const;
    void set_m3onError(const QColor &color);
    QColor m3errorContainer() const;
    void set_m3errorContainer(const QColor &color);
    QColor m3onErrorContainer() const;
    void set_m3onErrorContainer(const QColor &color);
    QColor colSubtext() const;
    void set_colSubtext(const QColor &color);
    QColor colLayer0Base() const;
    void set_colLayer0Base(const QColor &color);
    QColor colLayer0() const;
    void set_colLayer0(const QColor &color);
    QColor colOnLayer0() const;
    void set_colOnLayer0(const QColor &color);
    QColor colLayer0Hover() const;
    void set_colLayer0Hover(const QColor &color);
    QColor colLayer0Active() const;
    void set_colLayer0Active(const QColor &color);
    QColor colLayer0Border() const;
    void set_colLayer0Border(const QColor &color);
    QColor colLayer1Base() const;
    void set_colLayer1Base(const QColor &color);
    QColor colLayer1() const;
    void set_colLayer1(const QColor &color);
    QColor colOnLayer1() const;
    void set_colOnLayer1(const QColor &color);
    QColor colOnLayer1Inactive() const;
    void set_colOnLayer1Inactive(const QColor &color);
    QColor colLayer1Hover() const;
    void set_colLayer1Hover(const QColor &color);
    QColor colLayer1Active() const;
    void set_colLayer1Active(const QColor &color);
    QColor colLayer2Base() const;
    void set_colLayer2Base(const QColor &color);
    QColor colLayer2() const;
    void set_colLayer2(const QColor &color);
    QColor colLayer2Hover() const;
    void set_colLayer2Hover(const QColor &color);
    QColor colLayer2Active() const;
    void set_colLayer2Active(const QColor &color);
    QColor colLayer2Disabled() const;
    void set_colLayer2Disabled(const QColor &color);
    QColor colOnLayer2() const;
    void set_colOnLayer2(const QColor &color);
    QColor colOnLayer2Disabled() const;
    void set_colOnLayer2Disabled(const QColor &color);
    QColor colLayer3Base() const;
    void set_colLayer3Base(const QColor &color);
    QColor colLayer3() const;
    void set_colLayer3(const QColor &color);
    QColor colLayer3Hover() const;
    void set_colLayer3Hover(const QColor &color);
    QColor colLayer3Active() const;
    void set_colLayer3Active(const QColor &color);
    QColor colOnLayer3() const;
    void set_colOnLayer3(const QColor &color);
    QColor colLayer4Base() const;
    void set_colLayer4Base(const QColor &color);
    QColor colLayer4() const;
    void set_colLayer4(const QColor &color);
    QColor colLayer4Hover() const;
    void set_colLayer4Hover(const QColor &color);
    QColor colLayer4Active() const;
    void set_colLayer4Active(const QColor &color);
    QColor colOnLayer4() const;
    void set_colOnLayer4(const QColor &color);
    QColor colPrimary() const;
    void set_colPrimary(const QColor &color);
    QColor colOnPrimary() const;
    void set_colOnPrimary(const QColor &color);
    QColor colPrimaryHover() const;
    void set_colPrimaryHover(const QColor &color);
    QColor colPrimaryActive() const;
    void set_colPrimaryActive(const QColor &color);
    QColor colPrimaryContainer() const;
    void set_colPrimaryContainer(const QColor &color);
    QColor colOnPrimaryContainer() const;
    void set_colOnPrimaryContainer(const QColor &color);
    QColor colPrimaryContainerHover() const;
    void set_colPrimaryContainerHover(const QColor &color);
    QColor colPrimaryContainerActive() const;
    void set_colPrimaryContainerActive(const QColor &color);
    QColor colPrimaryFixed() const;
    void set_colPrimaryFixed(const QColor &color);
    QColor colPrimaryFixedDim() const;
    void set_colPrimaryFixedDim(const QColor &color);
    QColor colOnPrimaryFixed() const;
    void set_colOnPrimaryFixed(const QColor &color);
    QColor colOnPrimaryFixedVariant() const;
    void set_colOnPrimaryFixedVariant(const QColor &color);
    QColor colSecondary() const;
    void set_colSecondary(const QColor &color);
    QColor colOnSecondary() const;
    void set_colOnSecondary(const QColor &color);
    QColor colSecondaryHover() const;
    void set_colSecondaryHover(const QColor &color);
    QColor colSecondaryActive() const;
    void set_colSecondaryActive(const QColor &color);
    QColor colSecondaryContainer() const;
    void set_colSecondaryContainer(const QColor &color);
    QColor colOnSecondaryContainer() const;
    void set_colOnSecondaryContainer(const QColor &color);
    QColor colSecondaryContainerHover() const;
    void set_colSecondaryContainerHover(const QColor &color);
    QColor colSecondaryContainerActive() const;
    void set_colSecondaryContainerActive(const QColor &color);
    QColor colSecondaryFixed() const;
    void set_colSecondaryFixed(const QColor &color);
    QColor colSecondaryFixedDim() const;
    void set_colSecondaryFixedDim(const QColor &color);
    QColor colOnSecondaryFixed() const;
    void set_colOnSecondaryFixed(const QColor &color);
    QColor colOnSecondaryFixedVariant() const;
    void set_colOnSecondaryFixedVariant(const QColor &color);
    QColor colTertiary() const;
    void set_colTertiary(const QColor &color);
    QColor colOnTertiary() const;
    void set_colOnTertiary(const QColor &color);
    QColor colTertiaryHover() const;
    void set_colTertiaryHover(const QColor &color);
    QColor colTertiaryActive() const;
    void set_colTertiaryActive(const QColor &color);
    QColor colTertiaryContainer() const;
    void set_colTertiaryContainer(const QColor &color);
    QColor colOnTertiaryContainer() const;
    void set_colOnTertiaryContainer(const QColor &color);
    QColor colTertiaryContainerHover() const;
    void set_colTertiaryContainerHover(const QColor &color);
    QColor colTertiaryContainerActive() const;
    void set_colTertiaryContainerActive(const QColor &color);
    QColor colTertiaryFixed() const;
    void set_colTertiaryFixed(const QColor &color);
    QColor colTertiaryFixedDim() const;
    void set_colTertiaryFixedDim(const QColor &color);
    QColor colOnTertiaryFixed() const;
    void set_colOnTertiaryFixed(const QColor &color);
    QColor colOnTertiaryFixedVariant() const;
    void set_colOnTertiaryFixedVariant(const QColor &color);
    QColor colBackgroundSurfaceContainer() const;
    void set_colBackgroundSurfaceContainer(const QColor &color);
    QColor colSurfaceContainerLow() const;
    void set_colSurfaceContainerLow(const QColor &color);
    QColor colSurfaceContainer() const;
    void set_colSurfaceContainer(const QColor &color);
    QColor colSurfaceContainerHigh() const;
    void set_colSurfaceContainerHigh(const QColor &color);
    QColor colSurfaceContainerHighest() const;
    void set_colSurfaceContainerHighest(const QColor &color);
    QColor colSurfaceContainerHighestHover() const;
    void set_colSurfaceContainerHighestHover(const QColor &color);
    QColor colSurfaceContainerHighestActive() const;
    void set_colSurfaceContainerHighestActive(const QColor &color);
    QColor colOnSurface() const;
    void set_colOnSurface(const QColor &color);
    QColor colOnSurfaceVariant() const;
    void set_colOnSurfaceVariant(const QColor &color);
    QColor colInversePrimary() const;
    void set_colInversePrimary(const QColor &color);
    QColor colOnImage() const;
    void set_colOnImage(const QColor &color);
    QColor colOnImageMuted() const;
    void set_colOnImageMuted(const QColor &color);
    QColor colWeatherCardSurface() const;
    void set_colWeatherCardSurface(const QColor &color);
    QColor colOnWeatherCardSurface() const;
    void set_colOnWeatherCardSurface(const QColor &color);
    QColor colOnWeatherCardSurfaceVariant() const;
    void set_colOnWeatherCardSurfaceVariant(const QColor &color);
    QColor colTooltip() const;
    void set_colTooltip(const QColor &color);
    QColor colOnTooltip() const;
    void set_colOnTooltip(const QColor &color);
    QColor colScrim() const;
    void set_colScrim(const QColor &color);
    QColor colShadow() const;
    void set_colShadow(const QColor &color);
    QColor colOutline() const;
    void set_colOutline(const QColor &color);
    QColor colOutlineVariant() const;
    void set_colOutlineVariant(const QColor &color);
    QColor colError() const;
    void set_colError(const QColor &color);
    QColor colOnError() const;
    void set_colOnError(const QColor &color);
    QColor colErrorHover() const;
    void set_colErrorHover(const QColor &color);
    QColor colErrorActive() const;
    void set_colErrorActive(const QColor &color);
    QColor colErrorContainer() const;
    void set_colErrorContainer(const QColor &color);
    QColor colOnErrorContainer() const;
    void set_colOnErrorContainer(const QColor &color);
    QColor colErrorContainerHover() const;
    void set_colErrorContainerHover(const QColor &color);
    QColor colErrorContainerActive() const;
    void set_colErrorContainerActive(const QColor &color);

    // Lookup by snake_case role, m3<Role> or col<Role> property name.
    Q_INVOKABLE QColor color(const QString &role) const;
    Q_INVOKABLE bool hasRole(const QString &role) const;
    Q_INVOKABLE QColor defaultColor(const QString &role, bool dark) const;

    // Sets an explicit override (raw m3 role or derived col role). Setting a
    // raw role also clears nothing else; derived roles recompute from it.
    Q_INVOKABLE bool setRole(const QString &role, const QColor &color);
    Q_INVOKABLE void clearRole(const QString &role);
    Q_INVOKABLE void clearOverrides();

    // Applies a snake_case/col role map as explicit overrides. Returns true if
    // every entry was recognised and valid; ok reports the same result.
    Q_INVOKABLE bool applyOverrides(const QVariantMap &roles, bool *ok = nullptr);
    Q_INVOKABLE QVariantMap roleOverrides() const;

    // Replaces the raw base roles from an engine result (snake_case map) and
    // resets roles absent from the map to the built-in default for the mode.
    // Explicit derived-role overrides are kept unless clearOverrides is called.
    void setBaseRoles(const QVariantMap &roles, bool dark);
    Q_INVOKABLE void resetToDefaults(bool dark);

    // The raw base palette as snake_case role -> #rrggbb, source_color included.
    Q_INVOKABLE QVariantMap roles() const;

    static QString roleToProperty(const QString &role);
    static QString propertyToRole(const QString &property);
    static QStringList roleNamesList();
    static QStringList propertyNamesList();
    static QString snakeToM3(const QString &role);
    static const QVector<QColor> &defaultDark();
    static const QVector<QColor> &defaultLight();

    Q_INVOKABLE static QColor mix(const QColor &first, const QColor &second, qreal amount = 0.5);
    Q_INVOKABLE static QColor transparentize(const QColor &color, qreal amount = 1.0);
    Q_INVOKABLE static QColor applyAlpha(const QColor &color, qreal alpha);
    Q_INVOKABLE static QColor solveOverlayColor(const QColor &base, const QColor &target, qreal opacity);

  signals:
    void roleValueChanged();
    void roleChanged(const QString &role);
    void sourceColorChanged();
    void darkChanged();
    void appearanceChanged();

  private:
    QColor raw(const char *role) const;
    QColor derived(const char *name) const;
    QColor overrideFor(const char *name) const;
    void setOverride(const QString &name, const QColor &color);

    QVector<QColor> m_values;
    QHash<QString, QColor> m_overrides;
    QColor m_sourceColor;
    bool m_dark = true;
    qreal m_backgroundTransparency = 0.0;
    qreal m_contentTransparency = 0.0;
};

} // namespace md3e
