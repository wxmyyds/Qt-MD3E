#pragma once

#include <QColor>
#include <QHash>
#include <QObject>
#include <QPointer>
#include <QStringList>
#include <QVariantMap>
#include <QVector>
#include <QtQml/qqmlregistration.h>

class QQmlEngine;
class QJSEngine;

namespace md3e {

class ColorPalette : public QObject {
    Q_OBJECT
    QML_SINGLETON
    QML_NAMED_ELEMENT(ColorScheme)

    Q_PROPERTY(QStringList roleNames READ roleNames CONSTANT)
    Q_PROPERTY(QColor sourceColor READ sourceColor NOTIFY sourceColorChanged)
    Q_PROPERTY(bool dark READ dark NOTIFY darkChanged)
    Q_PROPERTY(QColor primary READ primary WRITE setPrimary NOTIFY roleValueChanged)
    Q_PROPERTY(QColor onPrimary READ onPrimary WRITE setOnPrimary NOTIFY roleValueChanged)
    Q_PROPERTY(QColor primaryContainer READ primaryContainer WRITE setPrimaryContainer NOTIFY roleValueChanged)
    Q_PROPERTY(QColor onPrimaryContainer READ onPrimaryContainer WRITE setOnPrimaryContainer NOTIFY roleValueChanged)
    Q_PROPERTY(QColor primaryFixed READ primaryFixed WRITE setPrimaryFixed NOTIFY roleValueChanged)
    Q_PROPERTY(QColor primaryFixedDim READ primaryFixedDim WRITE setPrimaryFixedDim NOTIFY roleValueChanged)
    Q_PROPERTY(QColor onPrimaryFixed READ onPrimaryFixed WRITE setOnPrimaryFixed NOTIFY roleValueChanged)
    Q_PROPERTY(QColor onPrimaryFixedVariant READ onPrimaryFixedVariant WRITE setOnPrimaryFixedVariant NOTIFY roleValueChanged)
    Q_PROPERTY(QColor secondary READ secondary WRITE setSecondary NOTIFY roleValueChanged)
    Q_PROPERTY(QColor onSecondary READ onSecondary WRITE setOnSecondary NOTIFY roleValueChanged)
    Q_PROPERTY(QColor secondaryContainer READ secondaryContainer WRITE setSecondaryContainer NOTIFY roleValueChanged)
    Q_PROPERTY(QColor onSecondaryContainer READ onSecondaryContainer WRITE setOnSecondaryContainer NOTIFY roleValueChanged)
    Q_PROPERTY(QColor secondaryFixed READ secondaryFixed WRITE setSecondaryFixed NOTIFY roleValueChanged)
    Q_PROPERTY(QColor secondaryFixedDim READ secondaryFixedDim WRITE setSecondaryFixedDim NOTIFY roleValueChanged)
    Q_PROPERTY(QColor onSecondaryFixed READ onSecondaryFixed WRITE setOnSecondaryFixed NOTIFY roleValueChanged)
    Q_PROPERTY(QColor onSecondaryFixedVariant READ onSecondaryFixedVariant WRITE setOnSecondaryFixedVariant NOTIFY roleValueChanged)
    Q_PROPERTY(QColor tertiary READ tertiary WRITE setTertiary NOTIFY roleValueChanged)
    Q_PROPERTY(QColor onTertiary READ onTertiary WRITE setOnTertiary NOTIFY roleValueChanged)
    Q_PROPERTY(QColor tertiaryContainer READ tertiaryContainer WRITE setTertiaryContainer NOTIFY roleValueChanged)
    Q_PROPERTY(QColor onTertiaryContainer READ onTertiaryContainer WRITE setOnTertiaryContainer NOTIFY roleValueChanged)
    Q_PROPERTY(QColor tertiaryFixed READ tertiaryFixed WRITE setTertiaryFixed NOTIFY roleValueChanged)
    Q_PROPERTY(QColor tertiaryFixedDim READ tertiaryFixedDim WRITE setTertiaryFixedDim NOTIFY roleValueChanged)
    Q_PROPERTY(QColor onTertiaryFixed READ onTertiaryFixed WRITE setOnTertiaryFixed NOTIFY roleValueChanged)
    Q_PROPERTY(QColor onTertiaryFixedVariant READ onTertiaryFixedVariant WRITE setOnTertiaryFixedVariant NOTIFY roleValueChanged)
    Q_PROPERTY(QColor error READ error WRITE setError NOTIFY roleValueChanged)
    Q_PROPERTY(QColor onError READ onError WRITE setOnError NOTIFY roleValueChanged)
    Q_PROPERTY(QColor errorContainer READ errorContainer WRITE setErrorContainer NOTIFY roleValueChanged)
    Q_PROPERTY(QColor onErrorContainer READ onErrorContainer WRITE setOnErrorContainer NOTIFY roleValueChanged)
    Q_PROPERTY(QColor surface READ surface WRITE setSurface NOTIFY roleValueChanged)
    Q_PROPERTY(QColor onSurface READ onSurface WRITE setOnSurface NOTIFY roleValueChanged)
    Q_PROPERTY(QColor onSurfaceVariant READ onSurfaceVariant WRITE setOnSurfaceVariant NOTIFY roleValueChanged)
    Q_PROPERTY(QColor surfaceDim READ surfaceDim WRITE setSurfaceDim NOTIFY roleValueChanged)
    Q_PROPERTY(QColor surfaceBright READ surfaceBright WRITE setSurfaceBright NOTIFY roleValueChanged)
    Q_PROPERTY(QColor surfaceContainerLowest READ surfaceContainerLowest WRITE setSurfaceContainerLowest NOTIFY roleValueChanged)
    Q_PROPERTY(QColor surfaceContainerLow READ surfaceContainerLow WRITE setSurfaceContainerLow NOTIFY roleValueChanged)
    Q_PROPERTY(QColor surfaceContainer READ surfaceContainer WRITE setSurfaceContainer NOTIFY roleValueChanged)
    Q_PROPERTY(QColor surfaceContainerHigh READ surfaceContainerHigh WRITE setSurfaceContainerHigh NOTIFY roleValueChanged)
    Q_PROPERTY(QColor surfaceContainerHighest READ surfaceContainerHighest WRITE setSurfaceContainerHighest NOTIFY roleValueChanged)
    Q_PROPERTY(QColor outline READ outline WRITE setOutline NOTIFY roleValueChanged)
    Q_PROPERTY(QColor outlineVariant READ outlineVariant WRITE setOutlineVariant NOTIFY roleValueChanged)
    Q_PROPERTY(QColor inverseSurface READ inverseSurface WRITE setInverseSurface NOTIFY roleValueChanged)
    Q_PROPERTY(QColor inverseOnSurface READ inverseOnSurface WRITE setInverseOnSurface NOTIFY roleValueChanged)
    Q_PROPERTY(QColor inversePrimary READ inversePrimary WRITE setInversePrimary NOTIFY roleValueChanged)
    Q_PROPERTY(QColor shadow READ shadow WRITE setShadow NOTIFY roleValueChanged)
    Q_PROPERTY(QColor scrim READ scrim WRITE setScrim NOTIFY roleValueChanged)
    Q_PROPERTY(QColor surfaceTint READ surfaceTint WRITE setSurfaceTint NOTIFY roleValueChanged)

  public:
    explicit ColorPalette(QObject *parent);
    static ColorPalette *instance();
    static ColorPalette *create(QQmlEngine *engine, QJSEngine *jsEngine);

    QStringList roleNames() const;
    QColor sourceColor() const { return m_sourceColor; }
    bool dark() const { return m_dark; }
    QColor primary() const { return valueAt(0); }
    void setPrimary(const QColor &value) { setRole(QStringLiteral("primary"), value); }
    QColor onPrimary() const { return valueAt(1); }
    void setOnPrimary(const QColor &value) { setRole(QStringLiteral("onPrimary"), value); }
    QColor primaryContainer() const { return valueAt(2); }
    void setPrimaryContainer(const QColor &value) { setRole(QStringLiteral("primaryContainer"), value); }
    QColor onPrimaryContainer() const { return valueAt(3); }
    void setOnPrimaryContainer(const QColor &value) { setRole(QStringLiteral("onPrimaryContainer"), value); }
    QColor primaryFixed() const { return valueAt(4); }
    void setPrimaryFixed(const QColor &value) { setRole(QStringLiteral("primaryFixed"), value); }
    QColor primaryFixedDim() const { return valueAt(5); }
    void setPrimaryFixedDim(const QColor &value) { setRole(QStringLiteral("primaryFixedDim"), value); }
    QColor onPrimaryFixed() const { return valueAt(6); }
    void setOnPrimaryFixed(const QColor &value) { setRole(QStringLiteral("onPrimaryFixed"), value); }
    QColor onPrimaryFixedVariant() const { return valueAt(7); }
    void setOnPrimaryFixedVariant(const QColor &value) { setRole(QStringLiteral("onPrimaryFixedVariant"), value); }
    QColor secondary() const { return valueAt(8); }
    void setSecondary(const QColor &value) { setRole(QStringLiteral("secondary"), value); }
    QColor onSecondary() const { return valueAt(9); }
    void setOnSecondary(const QColor &value) { setRole(QStringLiteral("onSecondary"), value); }
    QColor secondaryContainer() const { return valueAt(10); }
    void setSecondaryContainer(const QColor &value) { setRole(QStringLiteral("secondaryContainer"), value); }
    QColor onSecondaryContainer() const { return valueAt(11); }
    void setOnSecondaryContainer(const QColor &value) { setRole(QStringLiteral("onSecondaryContainer"), value); }
    QColor secondaryFixed() const { return valueAt(12); }
    void setSecondaryFixed(const QColor &value) { setRole(QStringLiteral("secondaryFixed"), value); }
    QColor secondaryFixedDim() const { return valueAt(13); }
    void setSecondaryFixedDim(const QColor &value) { setRole(QStringLiteral("secondaryFixedDim"), value); }
    QColor onSecondaryFixed() const { return valueAt(14); }
    void setOnSecondaryFixed(const QColor &value) { setRole(QStringLiteral("onSecondaryFixed"), value); }
    QColor onSecondaryFixedVariant() const { return valueAt(15); }
    void setOnSecondaryFixedVariant(const QColor &value) { setRole(QStringLiteral("onSecondaryFixedVariant"), value); }
    QColor tertiary() const { return valueAt(16); }
    void setTertiary(const QColor &value) { setRole(QStringLiteral("tertiary"), value); }
    QColor onTertiary() const { return valueAt(17); }
    void setOnTertiary(const QColor &value) { setRole(QStringLiteral("onTertiary"), value); }
    QColor tertiaryContainer() const { return valueAt(18); }
    void setTertiaryContainer(const QColor &value) { setRole(QStringLiteral("tertiaryContainer"), value); }
    QColor onTertiaryContainer() const { return valueAt(19); }
    void setOnTertiaryContainer(const QColor &value) { setRole(QStringLiteral("onTertiaryContainer"), value); }
    QColor tertiaryFixed() const { return valueAt(20); }
    void setTertiaryFixed(const QColor &value) { setRole(QStringLiteral("tertiaryFixed"), value); }
    QColor tertiaryFixedDim() const { return valueAt(21); }
    void setTertiaryFixedDim(const QColor &value) { setRole(QStringLiteral("tertiaryFixedDim"), value); }
    QColor onTertiaryFixed() const { return valueAt(22); }
    void setOnTertiaryFixed(const QColor &value) { setRole(QStringLiteral("onTertiaryFixed"), value); }
    QColor onTertiaryFixedVariant() const { return valueAt(23); }
    void setOnTertiaryFixedVariant(const QColor &value) { setRole(QStringLiteral("onTertiaryFixedVariant"), value); }
    QColor error() const { return valueAt(24); }
    void setError(const QColor &value) { setRole(QStringLiteral("error"), value); }
    QColor onError() const { return valueAt(25); }
    void setOnError(const QColor &value) { setRole(QStringLiteral("onError"), value); }
    QColor errorContainer() const { return valueAt(26); }
    void setErrorContainer(const QColor &value) { setRole(QStringLiteral("errorContainer"), value); }
    QColor onErrorContainer() const { return valueAt(27); }
    void setOnErrorContainer(const QColor &value) { setRole(QStringLiteral("onErrorContainer"), value); }
    QColor surface() const { return valueAt(28); }
    void setSurface(const QColor &value) { setRole(QStringLiteral("surface"), value); }
    QColor onSurface() const { return valueAt(29); }
    void setOnSurface(const QColor &value) { setRole(QStringLiteral("onSurface"), value); }
    QColor onSurfaceVariant() const { return valueAt(30); }
    void setOnSurfaceVariant(const QColor &value) { setRole(QStringLiteral("onSurfaceVariant"), value); }
    QColor surfaceDim() const { return valueAt(31); }
    void setSurfaceDim(const QColor &value) { setRole(QStringLiteral("surfaceDim"), value); }
    QColor surfaceBright() const { return valueAt(32); }
    void setSurfaceBright(const QColor &value) { setRole(QStringLiteral("surfaceBright"), value); }
    QColor surfaceContainerLowest() const { return valueAt(33); }
    void setSurfaceContainerLowest(const QColor &value) { setRole(QStringLiteral("surfaceContainerLowest"), value); }
    QColor surfaceContainerLow() const { return valueAt(34); }
    void setSurfaceContainerLow(const QColor &value) { setRole(QStringLiteral("surfaceContainerLow"), value); }
    QColor surfaceContainer() const { return valueAt(35); }
    void setSurfaceContainer(const QColor &value) { setRole(QStringLiteral("surfaceContainer"), value); }
    QColor surfaceContainerHigh() const { return valueAt(36); }
    void setSurfaceContainerHigh(const QColor &value) { setRole(QStringLiteral("surfaceContainerHigh"), value); }
    QColor surfaceContainerHighest() const { return valueAt(37); }
    void setSurfaceContainerHighest(const QColor &value) { setRole(QStringLiteral("surfaceContainerHighest"), value); }
    QColor outline() const { return valueAt(38); }
    void setOutline(const QColor &value) { setRole(QStringLiteral("outline"), value); }
    QColor outlineVariant() const { return valueAt(39); }
    void setOutlineVariant(const QColor &value) { setRole(QStringLiteral("outlineVariant"), value); }
    QColor inverseSurface() const { return valueAt(40); }
    void setInverseSurface(const QColor &value) { setRole(QStringLiteral("inverseSurface"), value); }
    QColor inverseOnSurface() const { return valueAt(41); }
    void setInverseOnSurface(const QColor &value) { setRole(QStringLiteral("inverseOnSurface"), value); }
    QColor inversePrimary() const { return valueAt(42); }
    void setInversePrimary(const QColor &value) { setRole(QStringLiteral("inversePrimary"), value); }
    QColor shadow() const { return valueAt(43); }
    void setShadow(const QColor &value) { setRole(QStringLiteral("shadow"), value); }
    QColor scrim() const { return valueAt(44); }
    void setScrim(const QColor &value) { setRole(QStringLiteral("scrim"), value); }
    QColor surfaceTint() const { return valueAt(45); }
    void setSurfaceTint(const QColor &value) { setRole(QStringLiteral("surfaceTint"), value); }

    Q_INVOKABLE QColor color(const QString &role) const;
    Q_INVOKABLE bool hasRole(const QString &role) const;
    Q_INVOKABLE QColor defaultColor(const QString &role, bool dark) const;
    Q_INVOKABLE bool setRole(const QString &role, const QColor &color);
    Q_INVOKABLE void clearRole(const QString &role);
    Q_INVOKABLE void clearOverrides();
    Q_INVOKABLE bool applyOverrides(const QVariantMap &roles, bool *ok = nullptr);
    Q_INVOKABLE QVariantMap roleOverrides() const;
    Q_INVOKABLE QVariantMap roles() const;
    Q_INVOKABLE bool resetToDefaults(bool dark);
    bool setBaseRoles(const QVariantMap &roles, bool dark, bool resetOverrides = false,
                      QObject *owner = nullptr);
    static QVariantMap defaultRoles(bool dark, const QColor &seed);
    static QStringList roleNamesList();
    Q_INVOKABLE static QColor mix(const QColor &first, const QColor &second, qreal amount = 0.5);
    Q_INVOKABLE static QColor applyAlpha(const QColor &color, qreal alpha);

  signals:
    void roleValueChanged();
    void overridesChanged();
    void roleChanged(const QString &role);
    void sourceColorChanged();
    void darkChanged();

  private:
    friend class ThemeController;
    struct BaseChanges {
        bool mode;
        bool source;
        bool overrides;
    };
    bool commitBase(const QVariantMap &roles, bool dark, bool resetOverrides, QObject *owner,
                    BaseChanges &changes);
    void publishBase(const BaseChanges &changes);
    QColor valueAt(int index) const;
    QPointer<QObject> m_baseOwner;
    QVector<QColor> m_values;
    QHash<QString, QColor> m_overrides;
    QColor m_sourceColor;
    bool m_dark = true;
};

}
