#include "Appearance.h"
#include "Fonts.h"
#include "ThemeController.h"
#include "Typography.h"

#include <QEasingCurve>
#include <QCoreApplication>
#include <QMetaProperty>
#include <QQmlEngine>
#include <QPointer>
#include <cmath>
#include <optional>
#include <type_traits>

namespace md3e {
namespace {

class TokenGroup : public QObject {
    Q_OBJECT
  public:
    explicit TokenGroup(QObject *parent) : QObject(parent)
    {
        connect(this, &TokenGroup::edited, Appearance::instance(), &Appearance::tokensChanged);
    }

  signals:
    void edited();

  protected:
    template<typename T, typename Group>
    bool store(std::optional<T> &slot, const T &value, const T &previous, void (Group::*)())
    {
        slot = value;
        return previous != value;
    }

    // Token groups outlive QML pages. Do not retain a raw pointer to a
    // page's typography or motion override after the page has gone away.
    struct ObjectOverride {
        QPointer<QObject> object;
        QMetaObject::Connection destroyed;
        explicit operator bool() const { return !object.isNull(); }
        QObject *operator*() const { return object.data(); }
    };

    template<typename Group>
    bool store(ObjectOverride &slot, QObject *value, QObject *previous, void (Group::*notify)())
    {
        if (slot.object == value)
            return false;
        disconnect(slot.destroyed);
        slot.object = value;
        if (value) {
            slot.destroyed = connect(value, &QObject::destroyed, this, [this, notify] {
                if (!QCoreApplication::closingDown()) {
                    (static_cast<Group *>(this)->*notify)();
                    emit edited();
                }
            });
        }
        return previous != value;
    }
};

// A write overrides only the named token. Other defaults continue to track
// their sources (palette, typography, spacing or neighboring geometry).
#define TOKEN(Type, name, Setter, ...)                                         \
    Q_PROPERTY(Type name READ name WRITE set##Setter NOTIFY name##Changed FINAL) \
    Q_SIGNAL void name##Changed();                                              \
    Type name() const { return m_##name ? *m_##name : (__VA_ARGS__); }           \
    void set##Setter(Type value)                                                \
    {                                                                           \
        using Group = std::remove_pointer_t<decltype(this)>;                    \
        if (store(m_##name, value, name(), &Group::name##Changed)) {            \
            emit name##Changed();                                               \
            emit edited();                                                      \
        }                                                                       \
    }                                                                           \
  private:                                                                      \
    std::conditional_t<std::is_same_v<Type, QObject *>, ObjectOverride,          \
                       std::optional<Type>> m_##name;                           \
  public:

#define CONSTANT_TOKEN(Type, name, ...)                                        \
    Q_PROPERTY(Type name READ name CONSTANT FINAL)                               \
    Type name() const { return __VA_ARGS__; }

#define ROLE(name, Setter, role)                                                \
    TOKEN(QColor, name, Setter, ThemeController::instance()->colors()->role())

// Ten Hermite segments fit the Qt 6.8 Bezier spline limit. Keep the exact
// endpoint even for spatial curves whose step response overshoots.
QVariantList springCurve(int duration, qreal stiffness, qreal ratio)
{
    const qreal decay = std::sqrt(stiffness) * ratio;
    const qreal frequency = std::sqrt(qMax(0.0, stiffness - decay * decay));
    constexpr int steps = 10;
    const qreal dt = duration / (1000.0 * steps);
    QVariantList points;
    points.reserve(6 * steps);
    qreal y = 0, slope = 0;
    for (int i = 1; i <= steps; ++i) {
        const qreal t = i * dt;
        const qreal e = std::exp(-decay * t);
        const qreal s = frequency ? std::sin(frequency * t) / frequency : t;
        const qreal value = i == steps || e == 0 ? 1 : 1 - e * (std::cos(frequency * t) + decay * s);
        const qreal tangent = i == steps ? 0 : e * stiffness * s * dt / 3;
        points << (i - 2.0 / 3) / steps << y + slope << (i - 1.0 / 3) / steps
               << value - tangent << qreal(i) / steps << value;
        y = value;
        slope = tangent;
    }
    return points;
}

class MotionSpring : public TokenGroup {
    Q_OBJECT
  public:
    MotionSpring(QObject *parent, int ms, qreal k, qreal ratio) : TokenGroup(parent)
    {
        m_duration = ms;
        m_stiffness = k;
        m_dampingRatio = ratio;
        const auto refresh = [this] {
            m_curve = springCurve(duration(), stiffness(), dampingRatio());
            emit curveChanged();
        };
        connect(this, &MotionSpring::durationChanged, this, refresh);
        connect(this, &MotionSpring::stiffnessChanged, this, refresh);
        connect(this, &MotionSpring::dampingRatioChanged, this, refresh);
        refresh();
    }
    Q_PROPERTY(int duration READ duration WRITE setDuration NOTIFY durationChanged FINAL)
    Q_PROPERTY(qreal stiffness READ stiffness WRITE setStiffness NOTIFY stiffnessChanged FINAL)
    Q_PROPERTY(qreal dampingRatio READ dampingRatio WRITE setDampingRatio NOTIFY dampingRatioChanged FINAL)
    int duration() const { return m_duration; }
    qreal stiffness() const { return m_stiffness; }
    qreal dampingRatio() const { return m_dampingRatio; }
    void setDuration(int ms)
    {
        if (ms < 0 || ms == m_duration) return;
        m_duration = ms;
        emit durationChanged();
        emit edited();
    }
    void setStiffness(qreal k)
    {
        if (k <= 0 || k == m_stiffness || !std::isfinite(std::sqrt(k) * m_dampingRatio))
            return;
        m_stiffness = k;
        emit stiffnessChanged();
        emit edited();
    }
    void setDampingRatio(qreal ratio)
    {
        if (ratio < 0 || ratio == m_dampingRatio || !std::isfinite(ratio * std::sqrt(m_stiffness)))
            return;
        m_dampingRatio = ratio;
        emit dampingRatioChanged();
        emit edited();
    }
    Q_SIGNAL void durationChanged();
    Q_SIGNAL void stiffnessChanged();
    Q_SIGNAL void dampingRatioChanged();
    Q_PROPERTY(QVariantList curve READ curve NOTIFY curveChanged FINAL)
    QVariantList curve() const { return m_curve; }
    Q_SIGNAL void curveChanged();

  private:
    int m_duration;
    qreal m_stiffness, m_dampingRatio;
    QVariantList m_curve;
};

class AnimationSpec : public QObject {
    Q_OBJECT
    Q_PROPERTY(int duration MEMBER m_duration CONSTANT FINAL)
    Q_PROPERTY(int type MEMBER m_type CONSTANT FINAL)
    Q_PROPERTY(QVariantList bezierCurve MEMBER m_curve CONSTANT FINAL)
  public:
    AnimationSpec(QObject *parent, int duration, const QVariantList &curve)
        : QObject(parent), m_duration(duration), m_curve(curve) {}

  private:
    const int m_duration, m_type = QEasingCurve::BezierSpline;
    const QVariantList m_curve;
};

class SpacingTokens : public TokenGroup {
    Q_OBJECT
  public:
    using TokenGroup::TokenGroup;

    TOKEN(int, xSmall, XSmall, 4)
    TOKEN(int, small, Small, 8)
    TOKEN(int, medium, Medium, 16)
    TOKEN(int, large, Large, 24)
};

class ShapesTokens : public TokenGroup {
    Q_OBJECT
  public:
    using TokenGroup::TokenGroup;

    TOKEN(int, none, None, 0)
    TOKEN(int, extraSmall, ExtraSmall, 4)
    TOKEN(int, small, Small, 8)
    TOKEN(int, medium, Medium, 12)
    TOKEN(int, large, Large, 16)
    TOKEN(int, largeIncreased, LargeIncreased, 20)
    TOKEN(int, extraLarge, ExtraLarge, 28)
    TOKEN(int, extraLargeIncreased, ExtraLargeIncreased, 32)
    TOKEN(int, extraExtraLarge, ExtraExtraLarge, 48)
    TOKEN(int, full, Full, 9999)
};

class ElevationTokens : public TokenGroup {
    Q_OBJECT
  public:
    using TokenGroup::TokenGroup;

    CONSTANT_TOKEN(int, level0, 0)
    CONSTANT_TOKEN(int, level1, 1)
    CONSTANT_TOKEN(int, level2, 3)
    CONSTANT_TOKEN(int, level3, 6)
    CONSTANT_TOKEN(int, level4, 8)
    CONSTANT_TOKEN(int, level5, 12)
};

class RoundingTokens : public TokenGroup {
    Q_OBJECT
  public:
    using TokenGroup::TokenGroup;

    TOKEN(int, extraSmall, ExtraSmall, 4)
    TOKEN(int, small, Small, 12)
    TOKEN(int, normal, Normal, 17)
    TOKEN(int, large, Large, 23)
    TOKEN(int, extraLarge, ExtraLarge, 28)
    TOKEN(int, veryLarge, VeryLarge, 30)
    TOKEN(int, group, Group, 16)
    TOKEN(int, seam, Seam, 4)
    TOKEN(int, full, Full, 9999)
};

class CurvesTokens : public TokenGroup {
    Q_OBJECT
  public:
    using TokenGroup::TokenGroup;

    CONSTANT_TOKEN(QVariantList, fastOutSlowIn, QVariantList{0.4, 0, 0.2, 1, 1, 1})
    CONSTANT_TOKEN(QVariantList, standard, QVariantList{0.2, 0, 0, 1, 1, 1})
    CONSTANT_TOKEN(QVariantList, standardAccel, QVariantList{0.3, 0, 1, 1, 1, 1})
    CONSTANT_TOKEN(QVariantList, standardDecel, QVariantList{0, 0, 0, 1, 1, 1})
    CONSTANT_TOKEN(QVariantList, emphasized, QVariantList{0.05, 0, 0.1333, 0.06, 0.1667, 0.4, 0.2083, 0.82, 0.25, 1, 1, 1})
    CONSTANT_TOKEN(QVariantList, emphasizedAccel, QVariantList{0.3, 0, 0.8, 0.15, 1, 1})
    CONSTANT_TOKEN(QVariantList, emphasizedDecel, QVariantList{0.05, 0.7, 0.1, 1, 1, 1})
    CONSTANT_TOKEN(QVariantList, expressiveFastSpatial, QVariantList{0.42, 1.67, 0.21, 0.9, 1, 1})
    CONSTANT_TOKEN(QVariantList, expressiveDefaultSpatial, QVariantList{0.38, 1.21, 0.22, 1, 1, 1})
    CONSTANT_TOKEN(QVariantList, expressiveSlowSpatial, QVariantList{0.39, 1.29, 0.35, 0.98, 1, 1})
    CONSTANT_TOKEN(QVariantList, expressiveFastEffects, QVariantList{0.31, 0.94, 0.34, 1, 1, 1})
    CONSTANT_TOKEN(QVariantList, expressiveDefaultEffects, QVariantList{0.34, 0.8, 0.34, 1, 1, 1})
    CONSTANT_TOKEN(QVariantList, expressiveSlowEffects, QVariantList{0.34, 0.88, 0.34, 1, 1, 1})
};

class DurationsTokens : public TokenGroup {
    Q_OBJECT
  public:
    using TokenGroup::TokenGroup;

    CONSTANT_TOKEN(int, small, 200)
    CONSTANT_TOKEN(int, normal, 400)
    CONSTANT_TOKEN(int, large, 600)
    CONSTANT_TOKEN(int, extraLarge, 1000)
    CONSTANT_TOKEN(int, expressiveFastSpatial, 350)
    CONSTANT_TOKEN(int, expressiveDefaultSpatial, 500)
    CONSTANT_TOKEN(int, expressiveSlowSpatial, 650)
    CONSTANT_TOKEN(int, expressiveFastEffects, 150)
    CONSTANT_TOKEN(int, expressiveDefaultEffects, 200)
    CONSTANT_TOKEN(int, expressiveSlowEffects, 300)
};

class NavigationRailTokens : public TokenGroup {
    Q_OBJECT
  public:
    explicit NavigationRailTokens(QObject *parent) : TokenGroup(parent)
    {
        connect(ThemeController::instance()->colors(), &ColorPalette::roleValueChanged, this, [this] {
            if (!m_containerColor) emit containerColorChanged();
            if (!m_modalColor) emit modalColorChanged();
            if (!m_scrimColor) emit scrimColorChanged();
            if (!m_activeIndicatorColor) emit activeIndicatorColorChanged();
            if (!m_activeIconColor) emit activeIconColorChanged();
            if (!m_activeLabelColor) emit activeLabelColorChanged();
            if (!m_inactiveIconColor) emit inactiveIconColorChanged();
            if (!m_inactiveLabelColor) emit inactiveLabelColorChanged();
            if (!m_stateLayerColor) emit stateLayerColorChanged();
            if (!m_focusIndicatorColor) emit focusIndicatorColorChanged();
        });
    }

    TOKEN(qreal, collapsedWidth, CollapsedWidth, 96)
    TOKEN(qreal, narrowWidth, NarrowWidth, 80)
    TOKEN(qreal, minimumWidth, MinimumWidth, 220)
    TOKEN(qreal, maximumWidth, MaximumWidth, 360)
    TOKEN(qreal, expandedWidth, ExpandedWidth, 256)
    TOKEN(qreal, topSpace, TopSpace, 44)
    TOKEN(qreal, headerSpace, HeaderSpace, 40)
    TOKEN(qreal, headerGap, HeaderGap, 8)
    TOKEN(qreal, itemSpacing, ItemSpacing, 4)
    TOKEN(qreal, edgeInset, EdgeInset, 20)
    TOKEN(qreal, fullWidthInset, FullWidthInset, 16)
    TOKEN(qreal, modalRadius, ModalRadius, 16)
    TOKEN(qreal, scrimOpacity, ScrimOpacity, 0.32)
    TOKEN(qreal, sectionTop, SectionTop, 12)
    TOKEN(qreal, sectionBottom, SectionBottom, 8)
    TOKEN(int, minimumItems, MinimumItems, 3)
    TOKEN(int, maximumItems, MaximumItems, 7)
    TOKEN(qreal, minimumTarget, MinimumTarget, 48)
    TOKEN(qreal, containerHeight, ContainerHeight, 64)
    TOKEN(qreal, shortHeight, ShortHeight, 56)
    TOKEN(qreal, iconSize, IconSize, 24)
    TOKEN(qreal, verticalIndicatorWidth, VerticalIndicatorWidth, 56)
    TOKEN(qreal, verticalIndicatorHeight, VerticalIndicatorHeight, 32)
    TOKEN(qreal, verticalVerticalPadding, VerticalVerticalPadding, 6)
    TOKEN(qreal, verticalIconLabelSpace, VerticalIconLabelSpace, 4)
    TOKEN(qreal, verticalHorizontalPadding, VerticalHorizontalPadding, 8)
    TOKEN(qreal, horizontalIndicatorHeight, HorizontalIndicatorHeight, 56)
    TOKEN(qreal, horizontalVerticalPadding, HorizontalVerticalPadding, 0)
    TOKEN(qreal, horizontalLeadingSpace, HorizontalLeadingSpace, 16)
    TOKEN(qreal, horizontalTrailingSpace, HorizontalTrailingSpace, 16)
    TOKEN(qreal, horizontalIconLabelSpace, HorizontalIconLabelSpace, 8)
    TOKEN(qreal, labelLineHeight, LabelLineHeight, 16)
    TOKEN(qreal, expandedLabelHeight, ExpandedLabelHeight, 20)
    TOKEN(qreal, labelTracking, LabelTracking, 0)
    TOKEN(qreal, focusThickness, FocusThickness, 3)
    TOKEN(qreal, focusOffset, FocusOffset, 2)
    TOKEN(qreal, disabledOpacity, DisabledOpacity, 0.38)
    TOKEN(QObject *, typography, Typography, Typography::instance()->labelMedium())
    TOKEN(QObject *, expandedTypography, ExpandedTypography, Typography::instance()->labelLarge())
    TOKEN(QObject *, indicatorMotion, IndicatorMotion, Appearance::instance()->fastSpatial())
    TOKEN(QObject *, effectsMotion, EffectsMotion, Appearance::instance()->fastEffects())
    TOKEN(QObject *, expansionMotion, ExpansionMotion, Appearance::instance()->animation()->property("expressiveDefaultSpatial").value<QObject *>())
    ROLE(containerColor, ContainerColor, surface)
    ROLE(modalColor, ModalColor, surfaceContainer)
    ROLE(scrimColor, ScrimColor, scrim)
    ROLE(activeIndicatorColor, ActiveIndicatorColor, secondaryContainer)
    ROLE(activeIconColor, ActiveIconColor, onSecondaryContainer)
    ROLE(activeLabelColor, ActiveLabelColor, secondary)
    ROLE(inactiveIconColor, InactiveIconColor, onSurfaceVariant)
    ROLE(inactiveLabelColor, InactiveLabelColor, onSurfaceVariant)
    ROLE(stateLayerColor, StateLayerColor, onSecondaryContainer)
    ROLE(focusIndicatorColor, FocusIndicatorColor, secondary)
};

class NavigationBarTokens : public TokenGroup {
    Q_OBJECT
  public:
    explicit NavigationBarTokens(QObject *parent) : TokenGroup(parent)
    {
        connect(ThemeController::instance()->colors(), &ColorPalette::roleValueChanged, this, [this] {
            if (!m_containerColor) emit containerColorChanged();
            if (!m_activeIndicatorColor) emit activeIndicatorColorChanged();
            if (!m_activeIconColor) emit activeIconColorChanged();
            if (!m_activeLabelColor) emit activeLabelColorChanged();
            if (!m_inactiveIconColor) emit inactiveIconColorChanged();
            if (!m_inactiveLabelColor) emit inactiveLabelColorChanged();
            if (!m_stateLayerColor) emit stateLayerColorChanged();
            if (!m_focusIndicatorColor) emit focusIndicatorColorChanged();
        });
    }

    TOKEN(qreal, defaultWidth, DefaultWidth, 360)
    TOKEN(qreal, containerHeight, ContainerHeight, 64)
    TOKEN(qreal, minimumTarget, MinimumTarget, 48)
    TOKEN(qreal, iconSize, IconSize, 24)
    TOKEN(qreal, verticalIndicatorWidth, VerticalIndicatorWidth, 56)
    TOKEN(qreal, verticalIndicatorHeight, VerticalIndicatorHeight, 32)
    TOKEN(qreal, verticalVerticalPadding, VerticalVerticalPadding, 6)
    TOKEN(qreal, verticalIconLabelSpace, VerticalIconLabelSpace, 4)
    TOKEN(qreal, verticalHorizontalPadding, VerticalHorizontalPadding, 8)
    TOKEN(qreal, horizontalIndicatorHeight, HorizontalIndicatorHeight, 40)
    TOKEN(qreal, horizontalVerticalPadding, HorizontalVerticalPadding, 12)
    TOKEN(qreal, labelLineHeight, LabelLineHeight, 16)
    TOKEN(qreal, labelTracking, LabelTracking, 0)
    TOKEN(qreal, horizontalLeadingSpace, HorizontalLeadingSpace, 16)
    TOKEN(qreal, horizontalTrailingSpace, HorizontalTrailingSpace, 16)
    TOKEN(qreal, horizontalIconLabelSpace, HorizontalIconLabelSpace, 4)
    TOKEN(qreal, focusThickness, FocusThickness, 3)
    TOKEN(qreal, focusOffset, FocusOffset, 2)
    TOKEN(qreal, disabledOpacity, DisabledOpacity, 0.38)
    TOKEN(int, minimumItems, MinimumItems, 3)
    TOKEN(int, maximumVerticalItems, MaximumVerticalItems, 5)
    TOKEN(int, maximumHorizontalItems, MaximumHorizontalItems, 6)
    TOKEN(QObject *, typography, Typography, Typography::instance()->labelMedium())
    TOKEN(QObject *, indicatorMotion, IndicatorMotion, Appearance::instance()->fastSpatial())
    TOKEN(QObject *, effectsMotion, EffectsMotion, Appearance::instance()->fastEffects())
    ROLE(containerColor, ContainerColor, surfaceContainer)
    ROLE(activeIndicatorColor, ActiveIndicatorColor, secondaryContainer)
    ROLE(activeIconColor, ActiveIconColor, onSecondaryContainer)
    ROLE(activeLabelColor, ActiveLabelColor, secondary)
    ROLE(inactiveIconColor, InactiveIconColor, onSurfaceVariant)
    ROLE(inactiveLabelColor, InactiveLabelColor, onSurfaceVariant)
    ROLE(stateLayerColor, StateLayerColor, onSecondaryContainer)
    ROLE(focusIndicatorColor, FocusIndicatorColor, secondary)
};

class ProgressIndicatorTokens : public TokenGroup {
    Q_OBJECT
  public:
    explicit ProgressIndicatorTokens(QObject *parent) : TokenGroup(parent)
    {
        connect(ThemeController::instance()->colors(), &ColorPalette::roleValueChanged, this, [this] {
            if (!m_indicatorColor) emit indicatorColorChanged();
            if (!m_trackColor) emit trackColorChanged();
        });
    }

    TOKEN(qreal, linearDefaultWidth, LinearDefaultWidth, 240)
    TOKEN(qreal, minimumLinearWidth, MinimumLinearWidth, 40)
    TOKEN(qreal, linearEdgeInset, LinearEdgeInset, 4)
    TOKEN(qreal, activeThickness, ActiveThickness, 4)
    TOKEN(qreal, trackThickness, TrackThickness, 4)
    TOKEN(qreal, gapSize, GapSize, 4)
    TOKEN(qreal, stopSize, StopSize, 4)
    TOKEN(qreal, linearWaveAmplitude, LinearWaveAmplitude, 3)
    TOKEN(qreal, linearWavelength, LinearWavelength, 40)
    TOKEN(qreal, linearIndeterminateWavelength, LinearIndeterminateWavelength, 20)
    TOKEN(qreal, circularBaseDiameter, CircularBaseDiameter, 36)
    TOKEN(qreal, circularWavyBaseDiameter, CircularWavyBaseDiameter, 40.8)
    TOKEN(qreal, minimumCircularSize, MinimumCircularSize, 24)
    TOKEN(qreal, maximumCircularSize, MaximumCircularSize, 240)
    TOKEN(qreal, circularWaveAmplitude, CircularWaveAmplitude, 1.6)
    TOKEN(qreal, circularWavelength, CircularWavelength, 15)
    TOKEN(int, linearCycleDuration, LinearCycleDuration, 1750)
    TOKEN(int, circularCycleDuration, CircularCycleDuration, 6000)
    TOKEN(int, amplitudeDuration, AmplitudeDuration, 500)
    TOKEN(int, progressDuration, ProgressDuration, 500)
    ROLE(indicatorColor, IndicatorColor, primary)
    ROLE(trackColor, TrackColor, secondaryContainer)
};

class LoadingIndicatorTokens : public TokenGroup {
    Q_OBJECT
  public:
    explicit LoadingIndicatorTokens(QObject *parent) : TokenGroup(parent)
    {
        connect(ThemeController::instance()->colors(), &ColorPalette::roleValueChanged, this, [this] {
            if (!m_indicatorColor) emit indicatorColorChanged();
            if (!m_containedIndicatorColor) emit containedIndicatorColorChanged();
            if (!m_containedContainerColor) emit containedContainerColorChanged();
        });
    }

    TOKEN(qreal, containerSize, ContainerSize, 48)
    TOKEN(qreal, indicatorSize, IndicatorSize, 38)
    TOKEN(qreal, minimumSize, MinimumSize, 24)
    TOKEN(qreal, maximumSize, MaximumSize, 240)
    TOKEN(int, morphInterval, MorphInterval, 650)
    TOKEN(int, rotationDuration, RotationDuration, 4666)
    TOKEN(qreal, morphStiffness, MorphStiffness, 200)
    TOKEN(qreal, morphDamping, MorphDamping, 0.6)
    ROLE(indicatorColor, IndicatorColor, primary)
    ROLE(containedIndicatorColor, ContainedIndicatorColor, onPrimaryContainer)
    ROLE(containedContainerColor, ContainedContainerColor, primaryContainer)
};

class ListTokens : public TokenGroup {
    Q_OBJECT
  public:
    explicit ListTokens(QObject *parent) : TokenGroup(parent)
    {
        connect(static_cast<SpacingTokens *>(Appearance::instance()->spacing()), &SpacingTokens::mediumChanged, this,
                [this] { if (!m_horizontalPadding) emit horizontalPaddingChanged(); });
        connect(ThemeController::instance()->colors(), &ColorPalette::roleValueChanged, this, [this] {
            if (!m_containerColor) emit containerColorChanged();
            if (!m_selectedColor) emit selectedColorChanged();
            if (!m_labelColor) emit labelColorChanged();
            if (!m_supportingColor) emit supportingColorChanged();
            if (!m_selectedContentColor) emit selectedContentColorChanged();
        });
    }

    TOKEN(qreal, horizontalPadding, HorizontalPadding, Appearance::instance()->spacing()->property("medium").value<qreal>())
    TOKEN(qreal, verticalPadding, VerticalPadding, 10)
    TOKEN(qreal, gap, Gap, 12)
    TOKEN(qreal, segmentedGap, SegmentedGap, 2)
    TOKEN(qreal, innerRadius, InnerRadius, 4)
    TOKEN(qreal, outerRadius, OuterRadius, 16)
    TOKEN(qreal, hoverRadius, HoverRadius, 12)
    TOKEN(qreal, iconSize, IconSize, 20)
    TOKEN(qreal, avatarSize, AvatarSize, 40)
    TOKEN(qreal, oneLineHeight, OneLineHeight, 56)
    TOKEN(qreal, twoLineHeight, TwoLineHeight, 72)
    TOKEN(qreal, threeLineHeight, ThreeLineHeight, 88)
    TOKEN(qreal, labelHeight, LabelHeight, 24)
    TOKEN(qreal, supportingHeight, SupportingHeight, 20)
    TOKEN(qreal, captionHeight, CaptionHeight, 16)
    TOKEN(qreal, disabledOpacity, DisabledOpacity, 0.38)
    TOKEN(qreal, focusThickness, FocusThickness, 3)
    TOKEN(qreal, draggedElevation, DraggedElevation, 8)
    ROLE(containerColor, ContainerColor, surface)
    ROLE(selectedColor, SelectedColor, secondaryContainer)
    ROLE(labelColor, LabelColor, onSurface)
    ROLE(supportingColor, SupportingColor, onSurfaceVariant)
    ROLE(selectedContentColor, SelectedContentColor, onSecondaryContainer)
};

class DividerTokens : public TokenGroup {
    Q_OBJECT
  public:
    explicit DividerTokens(QObject *parent) : TokenGroup(parent)
    {
        connect(static_cast<SpacingTokens *>(Appearance::instance()->spacing()), &SpacingTokens::mediumChanged, this,
                [this] { if (!m_inset) emit insetChanged(); });
        connect(static_cast<SpacingTokens *>(Appearance::instance()->spacing()), &SpacingTokens::smallChanged, this,
                [this] { if (!m_margin) emit marginChanged(); });
        connect(static_cast<SpacingTokens *>(Appearance::instance()->spacing()), &SpacingTokens::xSmallChanged, this,
                [this] { if (!m_supportingTextGap) emit supportingTextGapChanged(); });
        connect(ThemeController::instance()->colors(), &ColorPalette::roleValueChanged, this, [this] {
            if (!m_color) emit colorChanged();
        });
    }

    ROLE(color, Color, outlineVariant)
    TOKEN(qreal, thickness, Thickness, 1)
    TOKEN(qreal, inset, Inset, Appearance::instance()->spacing()->property("medium").value<qreal>())
    TOKEN(qreal, margin, Margin, Appearance::instance()->spacing()->property("small").value<qreal>())
    TOKEN(qreal, supportingTextGap, SupportingTextGap, Appearance::instance()->spacing()->property("xSmall").value<qreal>())
};

class SnackbarTokens : public TokenGroup {
    Q_OBJECT
  public:
    explicit SnackbarTokens(QObject *parent) : TokenGroup(parent)
    {
        connect(ThemeController::instance()->colors(), &ColorPalette::roleValueChanged, this, [this] {
            if (!m_shadowColor) emit shadowColorChanged();
            if (!m_containerColor) emit containerColorChanged();
            if (!m_contentColor) emit contentColorChanged();
            if (!m_actionColor) emit actionColorChanged();
            if (!m_dismissActionContentColor) emit dismissActionContentColorChanged();
        });
    }

    TOKEN(qreal, singleLineHeight, SingleLineHeight, 48)
    TOKEN(qreal, twoLineHeight, TwoLineHeight, 68)
    TOKEN(qreal, maximumWidth, MaximumWidth, 600)
    TOKEN(qreal, margin, Margin, 12)
    TOKEN(qreal, padding, Padding, 16)
    TOKEN(qreal, actionPadding, ActionPadding, 8)
    TOKEN(qreal, actionBottom, ActionBottom, 4)
    TOKEN(qreal, lineHeight, LineHeight, 20)
    TOKEN(qreal, iconSize, IconSize, 24)
    TOKEN(qreal, shape, Shape, 4)
    TOKEN(qreal, elevation, Elevation, 6)
    ROLE(shadowColor, ShadowColor, shadow)
    ROLE(containerColor, ContainerColor, inverseSurface)
    ROLE(contentColor, ContentColor, inverseOnSurface)
    ROLE(actionColor, ActionColor, inversePrimary)
    ROLE(dismissActionContentColor, DismissActionContentColor, inverseOnSurface)
    TOKEN(QObject *, supportingText, SupportingText, Typography::instance()->bodyMedium())
    TOKEN(QObject *, actionLabel, ActionLabel, Typography::instance()->labelLarge())
    TOKEN(QObject *, fade, Fade, Appearance::instance()->animation()->property("expressiveFastEffects").value<QObject *>())
    TOKEN(QObject *, scale, Scale, Appearance::instance()->animation()->property("expressiveFastSpatial").value<QObject *>())
    TOKEN(qreal, hiddenScale, HiddenScale, 0.8)
};

class SliderTokens : public TokenGroup {
    Q_OBJECT
  public:
    explicit SliderTokens(QObject *parent) : TokenGroup(parent)
    {
        connect(ThemeController::instance()->colors(), &ColorPalette::roleValueChanged, this, [this] {
            if (!m_handleColor) emit handleColorChanged();
            if (!m_activeTrackColor) emit activeTrackColorChanged();
            if (!m_inactiveTrackColor) emit inactiveTrackColorChanged();
            if (!m_activeTickColor) emit activeTickColorChanged();
            if (!m_inactiveTickColor) emit inactiveTickColorChanged();
            if (!m_disabledColor) emit disabledColorChanged();
            if (!m_disabledActiveTickColor) emit disabledActiveTickColorChanged();
            if (!m_valueIndicatorColor) emit valueIndicatorColorChanged();
            if (!m_valueIndicatorTextColor) emit valueIndicatorTextColorChanged();
            if (!m_focusColor) emit focusColorChanged();
        });
    }

    TOKEN(QVariantList, trackHeights, TrackHeights, QVariantList{16, 24, 40, 56, 96})
    TOKEN(QVariantList, handleHeights, HandleHeights, QVariantList{44, 44, 52, 68, 108})
    TOKEN(QVariantList, trackCorners, TrackCorners, QVariantList{8, 8, 12, 16, 28})
    TOKEN(QVariantList, iconSizes, IconSizes, QVariantList{0, 0, 24, 24, 32})
    TOKEN(QVariantList, iconPaddings, IconPaddings, QVariantList{0, 0, 6, 6, 8})
    TOKEN(qreal, handleWidth, HandleWidth, 4)
    TOKEN(qreal, activeHandleWidth, ActiveHandleWidth, 2)
    TOKEN(qreal, handleGap, HandleGap, 6)
    TOKEN(qreal, focusGap, FocusGap, 8)
    TOKEN(qreal, innerCorner, InnerCorner, 2)
    TOKEN(qreal, stopSize, StopSize, 4)
    TOKEN(qreal, stopInset, StopInset, 4)
    TOKEN(qreal, minimumTarget, MinimumTarget, 48)
    TOKEN(qreal, defaultLength, DefaultLength, 240)
    TOKEN(qreal, valueIndicatorWidth, ValueIndicatorWidth, 48)
    TOKEN(qreal, valueIndicatorHeight, ValueIndicatorHeight, 44)
    TOKEN(qreal, valueIndicatorGap, ValueIndicatorGap, 12)
    TOKEN(qreal, focusOffset, FocusOffset, 2)
    TOKEN(qreal, focusThickness, FocusThickness, 3)
    TOKEN(qreal, disabledActiveOpacity, DisabledActiveOpacity, 0.38)
    TOKEN(qreal, disabledInactiveOpacity, DisabledInactiveOpacity, 0.12)
    TOKEN(qreal, disabledHandleOpacity, DisabledHandleOpacity, 0.38)
    ROLE(handleColor, HandleColor, primary)
    ROLE(activeTrackColor, ActiveTrackColor, primary)
    ROLE(inactiveTrackColor, InactiveTrackColor, secondaryContainer)
    ROLE(activeTickColor, ActiveTickColor, secondaryContainer)
    ROLE(inactiveTickColor, InactiveTickColor, primary)
    ROLE(disabledColor, DisabledColor, onSurface)
    ROLE(disabledActiveTickColor, DisabledActiveTickColor, onSurface)
    ROLE(valueIndicatorColor, ValueIndicatorColor, inverseSurface)
    ROLE(valueIndicatorTextColor, ValueIndicatorTextColor, inverseOnSurface)
    ROLE(focusColor, FocusColor, secondary)
    TOKEN(QObject *, valueIndicatorFont, ValueIndicatorFont, Typography::instance()->labelLarge())
    TOKEN(QObject *, motion, Motion, Appearance::instance()->animation()->property("expressiveFastEffects").value<QObject *>())
};

class SideSheetTokens : public TokenGroup {
    Q_OBJECT
  public:
    explicit SideSheetTokens(QObject *parent) : TokenGroup(parent)
    {
        connect(ThemeController::instance()->colors(), &ColorPalette::roleValueChanged, this, [this] {
            if (!m_standardColor) emit standardColorChanged();
            if (!m_modalColor) emit modalColorChanged();
            if (!m_contentColor) emit contentColorChanged();
            if (!m_headlineColor) emit headlineColorChanged();
            if (!m_iconColor) emit iconColorChanged();
            if (!m_dividerColor) emit dividerColorChanged();
            if (!m_scrimColor) emit scrimColorChanged();
        });
    }

    TOKEN(qreal, width, Width, 256)
    TOKEN(qreal, maxWidth, MaxWidth, 400)
    TOKEN(qreal, margin, Margin, 16)
    TOKEN(qreal, corner, Corner, 16)
    TOKEN(qreal, padding, Padding, 24)
    TOKEN(qreal, navigationPadding, NavigationPadding, 16)
    TOKEN(qreal, gap, Gap, 12)
    TOKEN(qreal, iconSize, IconSize, 24)
    TOKEN(qreal, headerHeight, HeaderHeight, 72)
    TOKEN(QObject *, headline, Headline, Typography::instance()->titleLarge())
    TOKEN(qreal, headlineLineHeight, HeadlineLineHeight, 28)
    TOKEN(qreal, actionsHeight, ActionsHeight, 72)
    TOKEN(qreal, actionsTop, ActionsTop, 16)
    TOKEN(qreal, actionsBottom, ActionsBottom, 24)
    ROLE(standardColor, StandardColor, surface)
    ROLE(modalColor, ModalColor, surfaceContainerLow)
    ROLE(contentColor, ContentColor, onSurface)
    ROLE(headlineColor, HeadlineColor, onSurfaceVariant)
    ROLE(iconColor, IconColor, onSurfaceVariant)
    ROLE(dividerColor, DividerColor, outlineVariant)
    ROLE(scrimColor, ScrimColor, scrim)
    TOKEN(qreal, scrimOpacity, ScrimOpacity, 0.32)
    TOKEN(QObject *, showMotion, ShowMotion, Appearance::instance()->animation()->property("expressiveDefaultSpatial").value<QObject *>())
    TOKEN(QObject *, hideMotion, HideMotion, Appearance::instance()->animation()->property("expressiveFastSpatial").value<QObject *>())
    TOKEN(QObject *, scrimMotion, ScrimMotion, Appearance::instance()->animation()->property("expressiveEffects").value<QObject *>())
};

class BottomSheetTokens : public TokenGroup {
    Q_OBJECT
  public:
    explicit BottomSheetTokens(QObject *parent) : TokenGroup(parent)
    {
        connect(ThemeController::instance()->colors(), &ColorPalette::roleValueChanged, this, [this] {
            if (!m_containerColor) emit containerColorChanged();
            if (!m_contentColor) emit contentColorChanged();
            if (!m_handleColor) emit handleColorChanged();
            if (!m_focusColor) emit focusColorChanged();
            if (!m_scrimColor) emit scrimColorChanged();
            if (!m_shadowColor) emit shadowColorChanged();
        });
    }

    TOKEN(qreal, maxWidth, MaxWidth, 640)
    TOKEN(qreal, wideBreakpoint, WideBreakpoint, 640)
    TOKEN(qreal, compactMargin, CompactMargin, 72)
    TOKEN(qreal, wideMargin, WideMargin, 56)
    TOKEN(qreal, corner, Corner, 28)
    TOKEN(qreal, handleWidth, HandleWidth, 32)
    TOKEN(qreal, handleHeight, HandleHeight, 4)
    TOKEN(qreal, handlePadding, HandlePadding, 22)
    TOKEN(qreal, handleTarget, HandleTarget, 48)
    TOKEN(qreal, handleOpacity, HandleOpacity, 0.4)
    TOKEN(qreal, focusOffset, FocusOffset, 2)
    TOKEN(qreal, focusThickness, FocusThickness, 3)
    TOKEN(qreal, scrimOpacity, ScrimOpacity, 0.32)
    TOKEN(qreal, tonalElevation, TonalElevation, 1)
    TOKEN(qreal, positionalThreshold, PositionalThreshold, 56)
    TOKEN(qreal, velocityThreshold, VelocityThreshold, 125)
    ROLE(containerColor, ContainerColor, surfaceContainerLow)
    ROLE(contentColor, ContentColor, onSurface)
    ROLE(handleColor, HandleColor, onSurfaceVariant)
    ROLE(focusColor, FocusColor, secondary)
    ROLE(scrimColor, ScrimColor, scrim)
    ROLE(shadowColor, ShadowColor, shadow)
    TOKEN(QObject *, showMotion, ShowMotion, Appearance::instance()->animation()->property("expressiveDefaultSpatial").value<QObject *>())
    TOKEN(QObject *, hideMotion, HideMotion, Appearance::instance()->animation()->property("expressiveFastEffects").value<QObject *>())
    TOKEN(QObject *, scrimMotion, ScrimMotion, Appearance::instance()->animation()->property("expressiveEffects").value<QObject *>())
};

class DialogTokens : public TokenGroup {
    Q_OBJECT
  public:
    explicit DialogTokens(QObject *parent) : TokenGroup(parent)
    {
        connect(static_cast<DividerTokens *>(Appearance::instance()->divider()), &DividerTokens::thicknessChanged, this,
                [this] { if (!m_divider) emit dividerChanged(); });
    }

    TOKEN(qreal, compactLimit, CompactLimit, 600)
    TOKEN(qreal, minWidth, MinWidth, 280)
    TOKEN(qreal, maxWidth, MaxWidth, 560)
    TOKEN(qreal, preferredWidth, PreferredWidth, 360)
    TOKEN(qreal, margin, Margin, 24)
    TOKEN(qreal, wideMargin, WideMargin, 56)
    TOKEN(qreal, padding, Padding, 24)
    TOKEN(qreal, gap, Gap, 16)
    TOKEN(qreal, actionGap, ActionGap, 8)
    TOKEN(qreal, radius, Radius, 28)
    TOKEN(qreal, icon, Icon, 24)
    TOKEN(qreal, iconSize, IconSize, 24)
    TOKEN(qreal, headerHeight, HeaderHeight, 56)
    TOKEN(qreal, divider, Divider, Appearance::instance()->divider()->property("thickness").value<qreal>())
    TOKEN(qreal, scrimOpacity, ScrimOpacity, 0.32)
    TOKEN(qreal, enterScale, EnterScale, 0.9)
    TOKEN(int, spatialDuration, SpatialDuration, Appearance::instance()->durations()->property("expressiveFastSpatial").value<int>())
    TOKEN(int, duration, Duration, Appearance::instance()->durations()->property("expressiveFastEffects").value<int>())
};

class ToolbarTokens : public TokenGroup {
    Q_OBJECT
  public:
    explicit ToolbarTokens(QObject *parent) : TokenGroup(parent)
    {
        connect(ThemeController::instance()->colors(), &ColorPalette::roleValueChanged, this, [this] {
            if (!m_standardContainerColor) emit standardContainerColorChanged();
            if (!m_standardContentColor) emit standardContentColorChanged();
            if (!m_standardSelectedContainerColor) emit standardSelectedContainerColorChanged();
            if (!m_standardSelectedContentColor) emit standardSelectedContentColorChanged();
            if (!m_vibrantContainerColor) emit vibrantContainerColorChanged();
            if (!m_vibrantContentColor) emit vibrantContentColorChanged();
            if (!m_vibrantSelectedContainerColor) emit vibrantSelectedContainerColorChanged();
            if (!m_vibrantSelectedContentColor) emit vibrantSelectedContentColorChanged();
            if (!m_standardFabContainerColor) emit standardFabContainerColorChanged();
            if (!m_standardFabContentColor) emit standardFabContentColorChanged();
            if (!m_vibrantFabContainerColor) emit vibrantFabContainerColorChanged();
            if (!m_vibrantFabContentColor) emit vibrantFabContentColorChanged();
            if (!m_disabledColor) emit disabledColorChanged();
            if (!m_focusColor) emit focusColorChanged();
            if (!m_shadowColor) emit shadowColorChanged();
        });
    }

    TOKEN(qreal, containerSize, ContainerSize, 64)
    TOKEN(qreal, dockedPadding, DockedPadding, 16)
    TOKEN(qreal, dockedSpacing, DockedSpacing, 32)
    TOKEN(qreal, floatingPadding, FloatingPadding, 8)
    TOKEN(qreal, itemSpacing, ItemSpacing, 4)
    TOKEN(qreal, floatingShape, FloatingShape, 9999)
    TOKEN(qreal, horizontalMargin, HorizontalMargin, 16)
    TOKEN(qreal, verticalMargin, VerticalMargin, 24)
    TOKEN(qreal, floatingElevation, FloatingElevation, 0)
    TOKEN(qreal, floatingWithFabElevation, FloatingWithFabElevation, 1)
    TOKEN(qreal, fabGap, FabGap, 8)
    TOKEN(qreal, fabSize, FabSize, 56)
    TOKEN(qreal, mediumFabSize, MediumFabSize, 80)
    TOKEN(qreal, fabRadius, FabRadius, 16)
    TOKEN(qreal, mediumFabRadius, MediumFabRadius, 20)
    TOKEN(qreal, fabIcon, FabIcon, 24)
    TOKEN(qreal, mediumFabIcon, MediumFabIcon, 28)
    TOKEN(qreal, fabElevation, FabElevation, 3)
    TOKEN(qreal, fabHoverElevation, FabHoverElevation, 6)
    TOKEN(qreal, mediumFabElevation, MediumFabElevation, 3)
    TOKEN(qreal, mediumFabHoverElevation, MediumFabHoverElevation, 6)
    TOKEN(qreal, scrollThreshold, ScrollThreshold, 40)
    TOKEN(qreal, focusThickness, FocusThickness, 3)
    TOKEN(qreal, focusOffset, FocusOffset, 2)
    TOKEN(qreal, disabledOpacity, DisabledOpacity, 0.38)
    TOKEN(qreal, disabledContainerOpacity, DisabledContainerOpacity, 0.10)
    ROLE(standardContainerColor, StandardContainerColor, surfaceContainer)
    ROLE(standardContentColor, StandardContentColor, onSurface)
    ROLE(standardSelectedContainerColor, StandardSelectedContainerColor, secondaryContainer)
    ROLE(standardSelectedContentColor, StandardSelectedContentColor, onSecondaryContainer)
    ROLE(vibrantContainerColor, VibrantContainerColor, primaryContainer)
    ROLE(vibrantContentColor, VibrantContentColor, onPrimaryContainer)
    ROLE(vibrantSelectedContainerColor, VibrantSelectedContainerColor, surfaceContainer)
    ROLE(vibrantSelectedContentColor, VibrantSelectedContentColor, onSurface)
    ROLE(standardFabContainerColor, StandardFabContainerColor, primaryContainer)
    ROLE(standardFabContentColor, StandardFabContentColor, onPrimaryContainer)
    ROLE(vibrantFabContainerColor, VibrantFabContainerColor, tertiaryContainer)
    ROLE(vibrantFabContentColor, VibrantFabContentColor, onTertiaryContainer)
    ROLE(disabledColor, DisabledColor, onSurface)
    ROLE(focusColor, FocusColor, secondary)
    ROLE(shadowColor, ShadowColor, shadow)
    Q_INVOKABLE QColor contentColorFor(const QColor &background) const
    {
        return Appearance::instance()->contentColorFor(background);
    }
};

class AppBarTokens : public TokenGroup {
    Q_OBJECT
  public:
    explicit AppBarTokens(QObject *parent) : TokenGroup(parent)
    {
        connect(ThemeController::instance()->colors(), &ColorPalette::roleValueChanged, this, [this] {
            if (!m_containerColor) emit containerColorChanged();
            if (!m_scrolledContainerColor) emit scrolledContainerColorChanged();
            if (!m_navigationIconColor) emit navigationIconColorChanged();
            if (!m_actionIconColor) emit actionIconColorChanged();
            if (!m_titleColor) emit titleColorChanged();
            if (!m_subtitleColor) emit subtitleColorChanged();
            if (!m_searchContainerColor) emit searchContainerColorChanged();
            if (!m_scrolledSearchContainerColor) emit scrolledSearchContainerColorChanged();
        });
    }

    TOKEN(int, smallHeight, SmallHeight, 64)
    TOKEN(int, mediumHeight, MediumHeight, 112)
    TOKEN(int, mediumWithSubtitleHeight, MediumWithSubtitleHeight, 136)
    TOKEN(int, largeHeight, LargeHeight, 120)
    TOKEN(int, largeWithSubtitleHeight, LargeWithSubtitleHeight, 152)
    TOKEN(int, edge, Edge, 4)
    TOKEN(int, titleInset, TitleInset, 16)
    TOKEN(int, titleBottom, TitleBottom, 12)
    TOKEN(int, mediumTitleBottom, MediumTitleBottom, 24)
    TOKEN(int, largeTitleBottom, LargeTitleBottom, 28)
    TOKEN(int, searchGap, SearchGap, 8)
    TOKEN(int, searchBreakpoint, SearchBreakpoint, 312)
    TOKEN(qreal, searchWidthFraction, SearchWidthFraction, 0.5)
    TOKEN(int, smallTitleLineHeight, SmallTitleLineHeight, 28)
    TOKEN(int, smallSubtitleLineHeight, SmallSubtitleLineHeight, 16)
    TOKEN(int, mediumTitleLineHeight, MediumTitleLineHeight, 36)
    TOKEN(int, mediumSubtitleLineHeight, MediumSubtitleLineHeight, 20)
    TOKEN(int, largeTitleLineHeight, LargeTitleLineHeight, 44)
    TOKEN(int, largeSubtitleLineHeight, LargeSubtitleLineHeight, 24)
    TOKEN(QObject *, smallTitle, SmallTitle, Typography::instance()->titleLarge())
    TOKEN(QObject *, smallSubtitle, SmallSubtitle, Typography::instance()->labelMedium())
    TOKEN(QObject *, mediumTitle, MediumTitle, Typography::instance()->headlineMedium())
    TOKEN(QObject *, mediumSubtitle, MediumSubtitle, Typography::instance()->labelLarge())
    TOKEN(QObject *, largeTitle, LargeTitle, Typography::instance()->displaySmall())
    TOKEN(QObject *, largeSubtitle, LargeSubtitle, Typography::instance()->titleMedium())
    ROLE(containerColor, ContainerColor, surface)
    ROLE(scrolledContainerColor, ScrolledContainerColor, surfaceContainer)
    ROLE(navigationIconColor, NavigationIconColor, onSurface)
    ROLE(actionIconColor, ActionIconColor, onSurfaceVariant)
    ROLE(titleColor, TitleColor, onSurface)
    ROLE(subtitleColor, SubtitleColor, onSurfaceVariant)
    ROLE(searchContainerColor, SearchContainerColor, surfaceContainer)
    ROLE(scrolledSearchContainerColor, ScrolledSearchContainerColor, surfaceContainerHighest)
    TOKEN(QObject *, motion, Motion, Appearance::instance()->animation()->property("expressiveEffects").value<QObject *>())
};

class SearchTokens : public TokenGroup {
    Q_OBJECT
  public:
    explicit SearchTokens(QObject *parent) : TokenGroup(parent)
    {
        connect(ThemeController::instance()->colors(), &ColorPalette::roleValueChanged, this, [this] {
            if (!m_scrimColor) emit scrimColorChanged();
            if (!m_containerColor) emit containerColorChanged();
            if (!m_fullScreenColor) emit fullScreenColorChanged();
            if (!m_inputColor) emit inputColorChanged();
            if (!m_supportingColor) emit supportingColorChanged();
            if (!m_leadingIconColor) emit leadingIconColorChanged();
            if (!m_trailingIconColor) emit trailingIconColorChanged();
            if (!m_focusColor) emit focusColorChanged();
            if (!m_cursorColor) emit cursorColorChanged();
            if (!m_selectionColor) emit selectionColorChanged();
            if (!m_selectedTextColor) emit selectedTextColorChanged();
            if (!m_shadowColor) emit shadowColorChanged();
        });
    }

    TOKEN(qreal, barHeight, BarHeight, 56)
    TOKEN(qreal, minWidth, MinWidth, 360)
    TOKEN(qreal, maxWidth, MaxWidth, 720)
    TOKEN(qreal, margin, Margin, 24)
    TOKEN(qreal, expandedMargin, ExpandedMargin, 12)
    TOKEN(qreal, verticalPadding, VerticalPadding, 8)
    TOKEN(qreal, actionSize, ActionSize, 48)
    TOKEN(qreal, iconSize, IconSize, 24)
    TOKEN(qreal, avatarSize, AvatarSize, 30)
    TOKEN(qreal, actionPadding, ActionPadding, 4)
    TOKEN(qreal, textPadding, TextPadding, 16)
    TOKEN(qreal, resultsRadius, ResultsRadius, 12)
    TOKEN(qreal, resultsGap, ResultsGap, 2)
    TOKEN(qreal, minResultsHeight, MinResultsHeight, 240)
    TOKEN(qreal, maxResultsRatio, MaxResultsRatio, 2.0 / 3)
    TOKEN(qreal, withGapMaxResultsRatio, WithGapMaxResultsRatio, 1.0 / 2)
    TOKEN(qreal, dockedShape, DockedShape, 28)
    TOKEN(qreal, fullScreenHorizontalPadding, FullScreenHorizontalPadding, 8)
    TOKEN(qreal, focusOffset, FocusOffset, 2)
    TOKEN(qreal, focusThickness, FocusThickness, 3)
    TOKEN(qreal, disabledOpacity, DisabledOpacity, 0.38)
    TOKEN(qreal, scrimOpacity, ScrimOpacity, 0.32)
    ROLE(scrimColor, ScrimColor, scrim)
    ROLE(containerColor, ContainerColor, surfaceContainerHigh)
    ROLE(fullScreenColor, FullScreenColor, surfaceContainerLow)
    ROLE(inputColor, InputColor, onSurface)
    ROLE(supportingColor, SupportingColor, onSurfaceVariant)
    ROLE(leadingIconColor, LeadingIconColor, onSurface)
    ROLE(trailingIconColor, TrailingIconColor, onSurfaceVariant)
    ROLE(focusColor, FocusColor, secondary)
    ROLE(cursorColor, CursorColor, primary)
    ROLE(selectionColor, SelectionColor, primaryContainer)
    ROLE(selectedTextColor, SelectedTextColor, onPrimaryContainer)
    ROLE(shadowColor, ShadowColor, shadow)
    TOKEN(QObject *, textStyle, TextStyle, Typography::instance()->bodyLarge())
    TOKEN(QObject *, motion, Motion, Appearance::instance()->animation()->property("expressiveFastSpatial").value<QObject *>())
    TOKEN(int, contentFadeDuration, ContentFadeDuration, 100)
    TOKEN(int, contentFadeDelay, ContentFadeDelay, 50)
};

class ScrollFieldTokens : public TokenGroup {
    Q_OBJECT
  public:
    explicit ScrollFieldTokens(QObject *parent) : TokenGroup(parent)
    {
        connect(ThemeController::instance()->colors(), &ColorPalette::roleValueChanged, this, [this] {
            if (!m_containerColor) emit containerColorChanged();
            if (!m_contentColor) emit contentColorChanged();
            if (!m_selectedContentColor) emit selectedContentColorChanged();
            if (!m_disabledColor) emit disabledColorChanged();
            if (!m_interactionColor) emit interactionColorChanged();
            if (!m_focusIndicatorColor) emit focusIndicatorColorChanged();
        });
    }

    TOKEN(QVariantList, minWidths, MinWidths, QVariantList{100, 120, 186})
    TOKEN(QVariantList, horizontalPadding, HorizontalPadding, QVariantList{16, 16, 24})
    TOKEN(qreal, minimumHeight, MinimumHeight, 120)
    TOKEN(qreal, containerHeight, ContainerHeight, 120)
    TOKEN(qreal, itemHeight, ItemHeight, 52)
    TOKEN(qreal, minimumTarget, MinimumTarget, 48)
    TOKEN(qreal, radius, Radius, 16)
    TOKEN(qreal, outlineWidth, OutlineWidth, 2)
    TOKEN(qreal, focusOffset, FocusOffset, 2)
    TOKEN(qreal, focusThickness, FocusThickness, 3)
    TOKEN(qreal, disabledOpacity, DisabledOpacity, 0.38)
    ROLE(containerColor, ContainerColor, surfaceContainerLowest)
    ROLE(contentColor, ContentColor, outline)
    ROLE(selectedContentColor, SelectedContentColor, onSurface)
    ROLE(disabledColor, DisabledColor, onSurface)
    ROLE(interactionColor, InteractionColor, onSurface)
    ROLE(focusIndicatorColor, FocusIndicatorColor, secondary)
    TOKEN(QObject *, selectedStyle, SelectedStyle, Typography::instance()->displayLarge())
    TOKEN(int, selectedWeight, SelectedWeight, QFont::Medium)
    TOKEN(QObject *, unselectedStyle, UnselectedStyle, Typography::instance()->displayMedium())
    TOKEN(QObject *, selectionMotion, SelectionMotion, Appearance::instance()->animation()->property("expressiveFastSpatial").value<QObject *>())
    TOKEN(QObject *, snapMotion, SnapMotion, Appearance::instance()->animation()->property("expressiveFastEffects").value<QObject *>())
};

class TimePickerTokens : public TokenGroup {
    Q_OBJECT
  public:
    explicit TimePickerTokens(QObject *parent) : TokenGroup(parent)
    {
        connect(this, &TimePickerTokens::targetChanged, this, [this] { if (!m_scrollHeight) emit scrollHeightChanged(); });
        connect(this, &TimePickerTokens::activeHeightChanged, this, [this] { if (!m_scrollHeight) emit scrollHeightChanged(); });
    }

    TOKEN(qreal, fieldWidth, FieldWidth, 100)
    TOKEN(qreal, wideFieldWidth, WideFieldWidth, 132)
    TOKEN(qreal, fieldHeight, FieldHeight, 120)
    TOKEN(qreal, fieldRadius, FieldRadius, 16)
    TOKEN(qreal, separator, Separator, 16)
    TOKEN(qreal, target, Target, 48)
    TOKEN(qreal, activeHeight, ActiveHeight, 52)
    TOKEN(qreal, scrollHeight, ScrollHeight, 2 * target() + activeHeight())
    TOKEN(qreal, inlinePeriod, InlinePeriod, 40)
    TOKEN(qreal, modalPeriod, ModalPeriod, 56)
    TOKEN(qreal, periodRadius, PeriodRadius, 12)
    TOKEN(qreal, modalRadius, ModalRadius, 28)
    TOKEN(qreal, gap, Gap, 8)
    TOKEN(qreal, padding, Padding, 12)
    TOKEN(qreal, horizontalGap, HorizontalGap, 52)
    TOKEN(qreal, dialSize, DialSize, 256)
    TOKEN(qreal, handle, Handle, 48)
    TOKEN(qreal, center, Center, 8)
    TOKEN(qreal, track, Track, 2)
    TOKEN(qreal, outline, Outline, 2)
    TOKEN(qreal, focusThickness, FocusThickness, 3)
    TOKEN(qreal, focusOffset, FocusOffset, 2)
    TOKEN(qreal, disabledOpacity, DisabledOpacity, 0.38)
    TOKEN(qreal, scrimOpacity, ScrimOpacity, 0.32)
    TOKEN(qreal, enterScale, EnterScale, 0.9)
    TOKEN(int, spatialDuration, SpatialDuration, Appearance::instance()->durations()->property("expressiveFastSpatial").value<int>())
    TOKEN(int, duration, Duration, Appearance::instance()->durations()->property("expressiveFastEffects").value<int>())
};

class DatePickerTokens : public TokenGroup {
    Q_OBJECT
  public:
    explicit DatePickerTokens(QObject *parent) : TokenGroup(parent)
    {
        connect(this, &DatePickerTokens::cellChanged, this, [this] { if (!m_width) emit widthChanged(); });
        connect(this, &DatePickerTokens::marginChanged, this, [this] { if (!m_width) emit widthChanged(); });
        connect(this, &DatePickerTokens::cellChanged, this, [this] { if (!m_monthOffset) emit monthOffsetChanged(); });
    }

    TOKEN(qreal, cell, Cell, 48)
    TOKEN(qreal, indicator, Indicator, 40)
    TOKEN(qreal, yearWidth, YearWidth, 72)
    TOKEN(qreal, yearHeight, YearHeight, 36)
    TOKEN(qreal, margin, Margin, 12)
    TOKEN(qreal, width, Width, 7 * cell() + 2 * margin())
    TOKEN(qreal, modalHeight, ModalHeight, 568)
    TOKEN(qreal, header, Header, 120)
    TOKEN(qreal, rangeHeader, RangeHeader, 128)
    TOKEN(qreal, dockedHeader, DockedHeader, 64)
    TOKEN(qreal, dockedRadius, DockedRadius, 16)
    TOKEN(qreal, modalRadius, ModalRadius, 28)
    TOKEN(qreal, fieldHeight, FieldHeight, 56)
    TOKEN(qreal, fieldRadius, FieldRadius, 4)
    TOKEN(qreal, outlineWidth, OutlineWidth, 1)
    TOKEN(qreal, focusThickness, FocusThickness, 3)
    TOKEN(qreal, disabledOpacity, DisabledOpacity, 0.38)
    TOKEN(qreal, scrimOpacity, ScrimOpacity, 0.32)
    TOKEN(qreal, enterFraction, EnterFraction, 0.72)
    TOKEN(qreal, monthOffset, MonthOffset, cell())
    TOKEN(int, spatialDuration, SpatialDuration, Appearance::instance()->durations()->property("expressiveFastSpatial").value<int>())
    TOKEN(int, duration, Duration, Appearance::instance()->durations()->property("expressiveFastEffects").value<int>())
};

class ChipTokens : public TokenGroup {
    Q_OBJECT
  public:
    using TokenGroup::TokenGroup;

    TOKEN(qreal, height, Height, 32)
    TOKEN(qreal, minimumTarget, MinimumTarget, 48)
    TOKEN(qreal, radius, Radius, 12)
    TOKEN(qreal, pressedRadius, PressedRadius, 8)
    TOKEN(qreal, iconSize, IconSize, 18)
    TOKEN(qreal, avatarSize, AvatarSize, 24)
    TOKEN(qreal, horizontalSpacing, HorizontalSpacing, 8)
    TOKEN(qreal, compactHorizontalSpacing, CompactHorizontalSpacing, 4)
    TOKEN(qreal, iconPadding, IconPadding, 8)
    TOKEN(qreal, avatarPadding, AvatarPadding, 4)
    TOKEN(qreal, outlineWidth, OutlineWidth, 1)
    TOKEN(qreal, focusThickness, FocusThickness, 3)
    TOKEN(qreal, focusOffset, FocusOffset, 2)
    TOKEN(qreal, disabledContentOpacity, DisabledContentOpacity, 0.38)
    TOKEN(qreal, disabledContainerOpacity, DisabledContainerOpacity, 0.12)
    TOKEN(qreal, restingElevation, RestingElevation, 1)
    TOKEN(qreal, hoveredElevation, HoveredElevation, 3)
    TOKEN(qreal, draggedElevation, DraggedElevation, 8)
};

class TextFieldTokens : public TokenGroup {
    Q_OBJECT
  public:
    explicit TextFieldTokens(QObject *parent) : TokenGroup(parent)
    {
        connect(ThemeController::instance()->colors(), &ColorPalette::roleValueChanged, this, [this] {
            if (!m_filledContainerColor) emit filledContainerColorChanged();
            if (!m_filledUnfocusedIndicatorColor) emit filledUnfocusedIndicatorColorChanged();
            if (!m_unfocusedIndicatorColor) emit unfocusedIndicatorColorChanged();
            if (!m_focusedIndicatorColor) emit focusedIndicatorColorChanged();
            if (!m_focusedLabelColor) emit focusedLabelColorChanged();
            if (!m_outlinedUnfocusedBorderColor) emit outlinedUnfocusedBorderColorChanged();
            if (!m_outlinedBorderColor) emit outlinedBorderColorChanged();
            if (!m_hoverOutlineColor) emit hoverOutlineColorChanged();
            if (!m_errorHoverOutlineColor) emit errorHoverOutlineColorChanged();
            if (!m_containerColor) emit containerColorChanged();
            if (!m_outlineColor) emit outlineColorChanged();
            if (!m_inputColor) emit inputColorChanged();
            if (!m_supportingColor) emit supportingColorChanged();
            if (!m_cursorColor) emit cursorColorChanged();
            if (!m_focusColor) emit focusColorChanged();
            if (!m_selectionColor) emit selectionColorChanged();
            if (!m_selectedTextColor) emit selectedTextColorChanged();
            if (!m_errorColor) emit errorColorChanged();
            if (!m_errorContainerColor) emit errorContainerColorChanged();
            if (!m_errorContentColor) emit errorContentColorChanged();
            if (!m_stateLayerColor) emit stateLayerColorChanged();
            if (!m_errorStateLayerColor) emit errorStateLayerColorChanged();
            if (!m_disabledColor) emit disabledColorChanged();
        });
    }

    TOKEN(qreal, minWidth, MinWidth, 280)
    TOKEN(qreal, minHeight, MinHeight, 56)
    TOKEN(qreal, filledShape, FilledShape, 4)
    TOKEN(qreal, outlinedShape, OutlinedShape, 4)
    TOKEN(qreal, radius, Radius, 12)
    TOKEN(qreal, outlineWidth, OutlineWidth, 1)
    TOKEN(qreal, focusedOutlineWidth, FocusedOutlineWidth, 2)
    TOKEN(qreal, cutoutPadding, CutoutPadding, 4)
    TOKEN(qreal, horizontalPadding, HorizontalPadding, 16)
    TOKEN(qreal, verticalPadding, VerticalPadding, 8)
    TOKEN(qreal, inputPadding, InputPadding, 16)
    TOKEN(qreal, iconSize, IconSize, 24)
    TOKEN(qreal, actionSize, ActionSize, 48)
    TOKEN(qreal, iconEdgePadding, IconEdgePadding, 12)
    TOKEN(qreal, iconGap, IconGap, 16)
    TOKEN(qreal, affixGap, AffixGap, 2)
    TOKEN(qreal, supportingGap, SupportingGap, 4)
    TOKEN(qreal, aboveLabelHorizontalPadding, AboveLabelHorizontalPadding, 4)
    TOKEN(qreal, aboveLabelBottomPadding, AboveLabelBottomPadding, 4)
    TOKEN(qreal, supportingPadding, SupportingPadding, 16)
    TOKEN(qreal, focusInset, FocusInset, 3)
    TOKEN(qreal, focusThickness, FocusThickness, 3)
    TOKEN(qreal, cursorWidth, CursorWidth, 2)
    TOKEN(QObject *, inputStyle, InputStyle, Typography::instance()->bodyLarge())
    TOKEN(QObject *, labelStyle, LabelStyle, Typography::instance()->bodySmall())
    TOKEN(qreal, inputLineHeight, InputLineHeight, 24)
    TOKEN(qreal, labelLineHeight, LabelLineHeight, 16)
    ROLE(filledContainerColor, FilledContainerColor, surfaceContainerHighest)
    ROLE(filledUnfocusedIndicatorColor, FilledUnfocusedIndicatorColor, onSurfaceVariant)
    ROLE(unfocusedIndicatorColor, UnfocusedIndicatorColor, onSurfaceVariant)
    ROLE(focusedIndicatorColor, FocusedIndicatorColor, primary)
    ROLE(focusedLabelColor, FocusedLabelColor, primary)
    ROLE(outlinedUnfocusedBorderColor, OutlinedUnfocusedBorderColor, outline)
    ROLE(outlinedBorderColor, OutlinedBorderColor, outline)
    ROLE(hoverOutlineColor, HoverOutlineColor, onSurface)
    ROLE(errorHoverOutlineColor, ErrorHoverOutlineColor, onErrorContainer)
    ROLE(containerColor, ContainerColor, surfaceContainer)
    ROLE(outlineColor, OutlineColor, outlineVariant)
    ROLE(inputColor, InputColor, onSurface)
    ROLE(supportingColor, SupportingColor, onSurfaceVariant)
    ROLE(cursorColor, CursorColor, primary)
    ROLE(focusColor, FocusColor, primary)
    ROLE(selectionColor, SelectionColor, primaryContainer)
    ROLE(selectedTextColor, SelectedTextColor, onPrimaryContainer)
    ROLE(errorColor, ErrorColor, error)
    ROLE(errorContainerColor, ErrorContainerColor, errorContainer)
    ROLE(errorContentColor, ErrorContentColor, onErrorContainer)
    ROLE(stateLayerColor, StateLayerColor, onSurface)
    ROLE(errorStateLayerColor, ErrorStateLayerColor, onError)
    ROLE(disabledColor, DisabledColor, onSurface)
    TOKEN(qreal, filledDisabledContainerOpacity, FilledDisabledContainerOpacity, 0.04)
    TOKEN(qreal, disabledBorderOpacity, DisabledBorderOpacity, 0.12)
    TOKEN(qreal, disabledOutlineOpacity, DisabledOutlineOpacity, 0.12)
    TOKEN(qreal, disabledContainerOpacity, DisabledContainerOpacity, 0.04)
    TOKEN(qreal, disabledOpacity, DisabledOpacity, 0.38)
    TOKEN(QObject *, spatialMotion, SpatialMotion, Appearance::instance()->fastSpatial())
    TOKEN(QObject *, effectsMotion, EffectsMotion, Appearance::instance()->fastEffects())
    TOKEN(QObject *, placeholderMotion, PlaceholderMotion, Appearance::instance()->slowEffects())
};

class TabsTokens : public TokenGroup {
    Q_OBJECT
  public:
    explicit TabsTokens(QObject *parent) : TokenGroup(parent)
    {
        connect(ThemeController::instance()->colors(), &ColorPalette::roleValueChanged, this, [this] {
            if (!m_containerColor) emit containerColorChanged();
            if (!m_primaryContentColor) emit primaryContentColorChanged();
            if (!m_secondaryContentColor) emit secondaryContentColorChanged();
            if (!m_inactiveColor) emit inactiveColorChanged();
            if (!m_interactionColor) emit interactionColorChanged();
            if (!m_indicatorColor) emit indicatorColorChanged();
            if (!m_focusColor) emit focusColorChanged();
            if (!m_dividerColor) emit dividerColorChanged();
            if (!m_disabledColor) emit disabledColorChanged();
        });
    }

    TOKEN(qreal, height, Height, 48)
    TOKEN(qreal, stackedHeight, StackedHeight, 72)
    TOKEN(qreal, iconSize, IconSize, 24)
    TOKEN(qreal, inlineSpacing, InlineSpacing, 8)
    TOKEN(qreal, stackedBaselineOffset, StackedBaselineOffset, 14)
    TOKEN(qreal, stackedTwoLineBaselineOffset, StackedTwoLineBaselineOffset, 6)
    TOKEN(qreal, stackedIconBaselineDistance, StackedIconBaselineDistance, 20)
    TOKEN(qreal, horizontalPadding, HorizontalPadding, 16)
    TOKEN(qreal, edgePadding, EdgePadding, 52)
    TOKEN(qreal, minTabWidth, MinTabWidth, 90)
    TOKEN(qreal, indicatorInset, IndicatorInset, 0)
    TOKEN(qreal, minIndicatorWidth, MinIndicatorWidth, 24)
    TOKEN(qreal, primaryIndicatorHeight, PrimaryIndicatorHeight, 3)
    TOKEN(qreal, primaryIndicatorRadius, PrimaryIndicatorRadius, 3)
    TOKEN(qreal, secondaryIndicatorHeight, SecondaryIndicatorHeight, 3)
    TOKEN(qreal, focusThickness, FocusThickness, 3)
    TOKEN(qreal, focusInset, FocusInset, 3)
    TOKEN(qreal, focusRadius, FocusRadius, 12)
    TOKEN(QObject *, typography, Typography, Typography::instance()->titleSmall())
    TOKEN(qreal, lineHeight, LineHeight, 20)
    ROLE(containerColor, ContainerColor, surface)
    ROLE(primaryContentColor, PrimaryContentColor, primary)
    ROLE(secondaryContentColor, SecondaryContentColor, onSurface)
    ROLE(inactiveColor, InactiveColor, onSurfaceVariant)
    ROLE(interactionColor, InteractionColor, onSurface)
    ROLE(indicatorColor, IndicatorColor, primary)
    ROLE(focusColor, FocusColor, secondary)
    ROLE(dividerColor, DividerColor, outlineVariant)
    ROLE(disabledColor, DisabledColor, onSurface)
    TOKEN(qreal, disabledOpacity, DisabledOpacity, 0.38)
    TOKEN(QObject *, spatialMotion, SpatialMotion, Appearance::instance()->defaultSpatial())
    TOKEN(QObject *, selectMotion, SelectMotion, Appearance::instance()->animation()->property("expressiveDefaultEffects").value<QObject *>())
    TOKEN(QObject *, deselectMotion, DeselectMotion, Appearance::instance()->animation()->property("expressiveFastEffects").value<QObject *>())
};

class SwitchControlTokens : public TokenGroup {
    Q_OBJECT
  public:
    explicit SwitchControlTokens(QObject *parent) : TokenGroup(parent)
    {
        connect(ThemeController::instance()->colors(), &ColorPalette::roleValueChanged, this, [this] {
            if (!m_focusIndicatorColor) emit focusIndicatorColorChanged();
            if (!m_checkedTrackColor) emit checkedTrackColorChanged();
            if (!m_checkedThumbColor) emit checkedThumbColorChanged();
            if (!m_checkedIconColor) emit checkedIconColorChanged();
            if (!m_checkedActiveThumbColor) emit checkedActiveThumbColorChanged();
            if (!m_checkedStateLayerColor) emit checkedStateLayerColorChanged();
            if (!m_uncheckedTrackColor) emit uncheckedTrackColorChanged();
            if (!m_uncheckedThumbColor) emit uncheckedThumbColorChanged();
            if (!m_uncheckedIconColor) emit uncheckedIconColorChanged();
            if (!m_uncheckedBorderColor) emit uncheckedBorderColorChanged();
            if (!m_uncheckedActiveThumbColor) emit uncheckedActiveThumbColorChanged();
            if (!m_uncheckedStateLayerColor) emit uncheckedStateLayerColorChanged();
            if (!m_surfaceColor) emit surfaceColorChanged();
            if (!m_disabledColor) emit disabledColorChanged();
            if (!m_disabledContainerColor) emit disabledContainerColorChanged();
        });
    }

    TOKEN(qreal, minimumTarget, MinimumTarget, 48)
    TOKEN(qreal, trackWidth, TrackWidth, 52)
    TOKEN(qreal, trackHeight, TrackHeight, 32)
    TOKEN(qreal, outlineWidth, OutlineWidth, 2)
    TOKEN(qreal, uncheckedSize, UncheckedSize, 16)
    TOKEN(qreal, checkedSize, CheckedSize, 24)
    TOKEN(qreal, iconHandleSize, IconHandleSize, 24)
    TOKEN(qreal, pressedSize, PressedSize, 28)
    TOKEN(qreal, iconSize, IconSize, 16)
    TOKEN(qreal, stateLayerSize, StateLayerSize, 40)
    TOKEN(qreal, focusThickness, FocusThickness, 3)
    TOKEN(qreal, focusOffset, FocusOffset, 2)
    ROLE(focusIndicatorColor, FocusIndicatorColor, secondary)
    ROLE(checkedTrackColor, CheckedTrackColor, primary)
    ROLE(checkedThumbColor, CheckedThumbColor, onPrimary)
    ROLE(checkedIconColor, CheckedIconColor, onPrimaryContainer)
    TOKEN(QColor, checkedBorderColor, CheckedBorderColor, QColor(Qt::transparent))
    ROLE(checkedActiveThumbColor, CheckedActiveThumbColor, primaryContainer)
    ROLE(checkedStateLayerColor, CheckedStateLayerColor, primary)
    ROLE(uncheckedTrackColor, UncheckedTrackColor, surfaceContainerHighest)
    ROLE(uncheckedThumbColor, UncheckedThumbColor, outline)
    ROLE(uncheckedIconColor, UncheckedIconColor, surfaceContainerHighest)
    ROLE(uncheckedBorderColor, UncheckedBorderColor, outline)
    ROLE(uncheckedActiveThumbColor, UncheckedActiveThumbColor, onSurfaceVariant)
    ROLE(uncheckedStateLayerColor, UncheckedStateLayerColor, onSurface)
    ROLE(surfaceColor, SurfaceColor, surface)
    ROLE(disabledColor, DisabledColor, onSurface)
    ROLE(disabledContainerColor, DisabledContainerColor, surfaceContainerHighest)
    TOKEN(qreal, disabledTrackOpacity, DisabledTrackOpacity, 0.12)
    TOKEN(qreal, disabledContentOpacity, DisabledContentOpacity, 0.38)
    TOKEN(QObject *, spatialMotion, SpatialMotion, Appearance::instance()->fastSpatial())
    TOKEN(QObject *, colorMotion, ColorMotion, Appearance::instance()->animation()->property("expressiveFastEffects").value<QObject *>())
};

class RadioButtonTokens : public TokenGroup {
    Q_OBJECT
  public:
    explicit RadioButtonTokens(QObject *parent) : TokenGroup(parent)
    {
        connect(ThemeController::instance()->colors(), &ColorPalette::roleValueChanged, this, [this] {
            if (!m_selectedColor) emit selectedColorChanged();
            if (!m_unselectedColor) emit unselectedColorChanged();
            if (!m_interactionColor) emit interactionColorChanged();
            if (!m_disabledColor) emit disabledColorChanged();
            if (!m_focusIndicatorColor) emit focusIndicatorColorChanged();
        });
    }

    TOKEN(qreal, minimumTarget, MinimumTarget, 48)
    TOKEN(qreal, stateLayerSize, StateLayerSize, 40)
    TOKEN(qreal, iconSize, IconSize, 20)
    TOKEN(qreal, iconPadding, IconPadding, 2)
    TOKEN(qreal, strokeWidth, StrokeWidth, 2)
    TOKEN(qreal, dotSize, DotSize, 12)
    TOKEN(qreal, disabledOpacity, DisabledOpacity, 0.38)
    TOKEN(qreal, focusThickness, FocusThickness, 3)
    TOKEN(qreal, focusOffset, FocusOffset, 2)
    ROLE(selectedColor, SelectedColor, primary)
    ROLE(unselectedColor, UnselectedColor, onSurfaceVariant)
    ROLE(interactionColor, InteractionColor, onSurface)
    ROLE(disabledColor, DisabledColor, onSurface)
    ROLE(focusIndicatorColor, FocusIndicatorColor, secondary)
    TOKEN(QObject *, dotMotion, DotMotion, Appearance::instance()->fastSpatial())
    TOKEN(QObject *, colorMotion, ColorMotion, Appearance::instance()->animation()->property("expressiveDefaultEffects").value<QObject *>())
};

class CheckBoxTokens : public TokenGroup {
    Q_OBJECT
  public:
    using TokenGroup::TokenGroup;

    TOKEN(qreal, minimumTarget, MinimumTarget, 48)
    TOKEN(qreal, stateLayerSize, StateLayerSize, 40)
    TOKEN(qreal, size, Size, 18)
    TOKEN(qreal, radius, Radius, 2)
    TOKEN(qreal, outlineWidth, OutlineWidth, 2)
    TOKEN(qreal, markWidth, MarkWidth, 2)
    TOKEN(qreal, focusThickness, FocusThickness, 3)
    TOKEN(qreal, focusOffset, FocusOffset, 2)
    TOKEN(qreal, disabledOpacity, DisabledOpacity, 0.38)
    TOKEN(int, transitionDuration, TransitionDuration, Appearance::instance()->durations()->property("expressiveFastEffects").value<int>())
};

class CarouselTokens : public TokenGroup {
    Q_OBJECT
  public:
    using TokenGroup::TokenGroup;

    TOKEN(qreal, preferredItemWidth, PreferredItemWidth, 280)
    TOKEN(qreal, itemHeight, ItemHeight, 220)
    TOKEN(qreal, anchorSize, AnchorSize, 10)
    TOKEN(qreal, smallWidth, SmallWidth, 48)
    TOKEN(qreal, minimumSmallWidth, MinimumSmallWidth, 40)
    TOKEN(qreal, maximumSmallWidth, MaximumSmallWidth, 56)
    TOKEN(qreal, spacing, Spacing, 0)
    TOKEN(qreal, radius, Radius, 28)
    TOKEN(qreal, outlineWidth, OutlineWidth, 1)
    TOKEN(qreal, disabledOpacity, DisabledOpacity, 0.38)
    TOKEN(int, snapDuration, SnapDuration, Appearance::instance()->durations()->property("expressiveFastSpatial").value<int>())
    TOKEN(qreal, snapStiffness, SnapStiffness, 400)
    TOKEN(qreal, maxFlickPagesPerSecond, MaxFlickPagesPerSecond, 9)
    TOKEN(qreal, decelerationPagesPerSecondSquared, DecelerationPagesPerSecondSquared, 10)
    TOKEN(qreal, wheelLineHeight, WheelLineHeight, 16)
    TOKEN(int, wheelSettleDelay, WheelSettleDelay, 100)
};

class CardTokens : public TokenGroup {
    Q_OBJECT
  public:
    using TokenGroup::TokenGroup;

    TOKEN(qreal, radius, Radius, 12)
    TOKEN(qreal, padding, Padding, 16)
    TOKEN(qreal, minimumTarget, MinimumTarget, 48)
    TOKEN(qreal, outlineWidth, OutlineWidth, 1)
    TOKEN(qreal, focusThickness, FocusThickness, 3)
    TOKEN(qreal, focusOffset, FocusOffset, 2)
    TOKEN(qreal, disabledOutlineOpacity, DisabledOutlineOpacity, 0.12)
    TOKEN(qreal, disabledContainerOpacity, DisabledContainerOpacity, 0.38)
    TOKEN(qreal, disabledContentOpacity, DisabledContentOpacity, 0.38)
    TOKEN(qreal, restingElevation, RestingElevation, 1)
    TOKEN(qreal, hoveredElevation, HoveredElevation, 3)
    TOKEN(qreal, draggedElevation, DraggedElevation, 8)
    TOKEN(qreal, flatHoveredElevation, FlatHoveredElevation, 1)
    TOKEN(qreal, flatDraggedElevation, FlatDraggedElevation, 6)
};

class BadgeTokens : public TokenGroup {
    Q_OBJECT
  public:
    explicit BadgeTokens(QObject *parent) : TokenGroup(parent)
    {
        connect(ThemeController::instance()->colors(), &ColorPalette::roleValueChanged, this, [this] {
            if (!m_containerColor) emit containerColorChanged();
            if (!m_contentColor) emit contentColorChanged();
        });
    }

    TOKEN(qreal, dotSize, DotSize, 6)
    TOKEN(qreal, height, Height, 16)
    TOKEN(qreal, maximumWidth, MaximumWidth, 34)
    TOKEN(qreal, horizontalPadding, HorizontalPadding, 4)
    TOKEN(qreal, trailingInset, TrailingInset, 12)
    TOKEN(qreal, bottomFromTop, BottomFromTop, 14)
    TOKEN(QObject *, typography, Typography, Typography::instance()->labelSmall())
    ROLE(containerColor, ContainerColor, error)
    ROLE(contentColor, ContentColor, onError)
};

class TooltipTokens : public TokenGroup {
    Q_OBJECT
  public:
    using TokenGroup::TokenGroup;

    TOKEN(QObject *, typography, Typography, Typography::instance()->bodySmall())
    TOKEN(int, showDelay, ShowDelay, 500)
    TOKEN(int, dismissDelay, DismissDelay, 1500)
    TOKEN(qreal, minimumWidth, MinimumWidth, 40)
    TOKEN(qreal, minimumHeight, MinimumHeight, 24)
    TOKEN(qreal, plainMaximumWidth, PlainMaximumWidth, 200)
    TOKEN(qreal, maximumWidth, MaximumWidth, 320)
    TOKEN(qreal, horizontalPadding, HorizontalPadding, 8)
    TOKEN(qreal, verticalPadding, VerticalPadding, 4)
    TOKEN(qreal, gap, Gap, 4)
    TOKEN(qreal, edgePadding, EdgePadding, 8)
    TOKEN(qreal, cornerRadius, CornerRadius, 4)
    TOKEN(qreal, radius, Radius, 4)
    TOKEN(qreal, caretWidth, CaretWidth, 16)
    TOKEN(qreal, caretHeight, CaretHeight, 8)
    TOKEN(qreal, richMinimumWidth, RichMinimumWidth, 40)
    TOKEN(qreal, richMinimumHeight, RichMinimumHeight, 24)
    TOKEN(qreal, richHorizontalPadding, RichHorizontalPadding, 16)
    TOKEN(qreal, richTopPadding, RichTopPadding, 12)
    TOKEN(qreal, richBottomPadding, RichBottomPadding, 8)
    TOKEN(qreal, richNoActionBottomPadding, RichNoActionBottomPadding, 16)
    TOKEN(qreal, richTextSpacing, RichTextSpacing, 4)
    TOKEN(qreal, richActionGap, RichActionGap, 12)
    TOKEN(qreal, richSpacing, RichSpacing, 8)
    TOKEN(qreal, richElevation, RichElevation, 3)
    TOKEN(qreal, richCornerRadius, RichCornerRadius, 12)
    TOKEN(qreal, richRadius, RichRadius, 12)
    TOKEN(QObject *, titleTypography, TitleTypography, Typography::instance()->titleSmall())
    TOKEN(QObject *, supportingTypography, SupportingTypography, Typography::instance()->bodyMedium())
};

class FabTokens : public TokenGroup {
    Q_OBJECT
  public:
    explicit FabTokens(QObject *parent) : TokenGroup(parent)
    {
        connect(this, &FabTokens::sizesChanged, this, [this] { if (!m_extendedSizes) emit extendedSizesChanged(); });
    }

    TOKEN(qreal, minimumTarget, MinimumTarget, 48)
    TOKEN(qreal, focusThickness, FocusThickness, 3)
    TOKEN(qreal, focusOffset, FocusOffset, 2)
    TOKEN(qreal, disabledContainerOpacity, DisabledContainerOpacity, 0.10)
    TOKEN(qreal, disabledContentOpacity, DisabledContentOpacity, 0.38)
    TOKEN(qreal, restingElevation, RestingElevation, 6)
    TOKEN(qreal, hoveredElevation, HoveredElevation, 8)
    TOKEN(qreal, focusedElevation, FocusedElevation, 6)
    TOKEN(qreal, pressedElevation, PressedElevation, 6)
    TOKEN(qreal, loweredElevation, LoweredElevation, 1)
    TOKEN(qreal, loweredHoveredElevation, LoweredHoveredElevation, 3)
    TOKEN(qreal, shadowBlur, ShadowBlur, 6)
    TOKEN(qreal, shadowOffsetY, ShadowOffsetY, 3)
    const QVariantMap defaultSizeTable = defaultSizes();
    TOKEN(QVariantMap, sizes, Sizes, defaultSizeTable)
    TOKEN(QVariantMap, extendedSizes, ExtendedSizes, defaultExtendedSizes())
    QVariantMap defaultSizes() const
    {
        QVariantMap result;
        result.insert(QStringLiteral("small"), QVariantMap{{QStringLiteral("height"), 40}, {QStringLiteral("icon"), 24}, {QStringLiteral("radius"), 12}});
        result.insert(QStringLiteral("fab"), QVariantMap{{QStringLiteral("height"), 56}, {QStringLiteral("icon"), 24}, {QStringLiteral("radius"), 16}});
        result.insert(QStringLiteral("medium"), QVariantMap{{QStringLiteral("height"), 80}, {QStringLiteral("icon"), 28}, {QStringLiteral("radius"), 20}});
        result.insert(QStringLiteral("large"), QVariantMap{{QStringLiteral("height"), 96}, {QStringLiteral("icon"), 36}, {QStringLiteral("radius"), 28}});
        return result;
    }
    QVariantMap defaultExtendedSizes() const
    {
        QVariantMap result;
        const auto base = sizes();
        result.insert(QStringLiteral("baseline"), QVariantMap{{QStringLiteral("height"), 56}, {QStringLiteral("minWidth"), 80}, {QStringLiteral("icon"), 24}, {QStringLiteral("radius"), 16}, {QStringLiteral("startPadding"), 16}, {QStringLiteral("endPadding"), 20}, {QStringLiteral("textPadding"), 20}, {QStringLiteral("gap"), 12}, {QStringLiteral("font"), QVariant::fromValue<QObject *>(Typography::instance()->labelLarge())}});
        auto small = base.value(QStringLiteral("fab")).toMap();
        small.insert(QVariantMap{{QStringLiteral("padding"), 16}, {QStringLiteral("gap"), 8}, {QStringLiteral("font"), QVariant::fromValue<QObject *>(Typography::instance()->titleMedium())}});
        result.insert(QStringLiteral("small"), small);
        auto medium = base.value(QStringLiteral("medium")).toMap();
        medium.insert(QVariantMap{{QStringLiteral("padding"), 26}, {QStringLiteral("gap"), 12}, {QStringLiteral("font"), QVariant::fromValue<QObject *>(Typography::instance()->titleLarge())}});
        result.insert(QStringLiteral("medium"), medium);
        auto large = base.value(QStringLiteral("large")).toMap();
        large.insert(QVariantMap{{QStringLiteral("padding"), 28}, {QStringLiteral("gap"), 16}, {QStringLiteral("font"), QVariant::fromValue<QObject *>(Typography::instance()->headlineSmall())}});
        result.insert(QStringLiteral("large"), large);
        return result;
    }
};

class MenuTokens : public TokenGroup {
    Q_OBJECT
  public:
    explicit MenuTokens(QObject *parent) : TokenGroup(parent)
    {
        connect(static_cast<ShapesTokens *>(Appearance::instance()->shapes()), &ShapesTokens::largeChanged, this,
                [this] { if (!m_groupRadius) emit groupRadiusChanged(); });
        connect(static_cast<ShapesTokens *>(Appearance::instance()->shapes()), &ShapesTokens::smallChanged, this,
                [this] { if (!m_inactiveRadius) emit inactiveRadiusChanged(); });
        connect(static_cast<ShapesTokens *>(Appearance::instance()->shapes()), &ShapesTokens::extraSmallChanged, this,
                [this] { if (!m_innerRadius) emit innerRadiusChanged(); });
        connect(static_cast<ShapesTokens *>(Appearance::instance()->shapes()), &ShapesTokens::mediumChanged, this,
                [this] { if (!m_itemRadius) emit itemRadiusChanged(); });
        connect(static_cast<ShapesTokens *>(Appearance::instance()->shapes()), &ShapesTokens::mediumChanged, this,
                [this] { if (!m_selectedRadius) emit selectedRadiusChanged(); });
        connect(ThemeController::instance()->colors(), &ColorPalette::roleValueChanged, this, [this] {
            if (!m_focusColor) emit focusColorChanged();
            if (!m_scrollColor) emit scrollColorChanged();
        });
    }

    TOKEN(qreal, minimumWidth, MinimumWidth, 112)
    TOKEN(qreal, maximumWidth, MaximumWidth, 280)
    TOKEN(qreal, edge, Edge, 8)
    TOKEN(qreal, verticalMargin, VerticalMargin, 48)
    TOKEN(qreal, verticalPadding, VerticalPadding, 8)
    TOKEN(qreal, padding, Padding, 4)
    TOKEN(qreal, supportingInset, SupportingInset, 2)
    TOKEN(qreal, groupPadding, GroupPadding, 2)
    TOKEN(qreal, groupSpacing, GroupSpacing, 2)
    TOKEN(qreal, groupLabelHeight, GroupLabelHeight, 32)
    TOKEN(qreal, groupLabelEndPadding, GroupLabelEndPadding, 4)
    TOKEN(qreal, groupRadius, GroupRadius, Appearance::instance()->shapes()->property("large").value<qreal>())
    TOKEN(qreal, inactiveRadius, InactiveRadius, Appearance::instance()->shapes()->property("small").value<qreal>())
    TOKEN(qreal, disabledOpacity, DisabledOpacity, 0.38)
    TOKEN(qreal, innerRadius, InnerRadius, Appearance::instance()->shapes()->property("extraSmall").value<qreal>())
    TOKEN(qreal, itemRadius, ItemRadius, Appearance::instance()->shapes()->property("medium").value<qreal>())
    TOKEN(qreal, selectedRadius, SelectedRadius, Appearance::instance()->shapes()->property("medium").value<qreal>())
    TOKEN(qreal, focusThickness, FocusThickness, 3)
    TOKEN(qreal, focusInset, FocusInset, 2)
    ROLE(focusColor, FocusColor, secondary)
    TOKEN(qreal, itemHeight, ItemHeight, 44)
    TOKEN(qreal, targetHeight, TargetHeight, 48)
    TOKEN(qreal, iconSize, IconSize, 20)
    TOKEN(qreal, classicIconSize, ClassicIconSize, 24)
    TOKEN(qreal, spacing, Spacing, 8)
    TOKEN(qreal, horizontalPadding, HorizontalPadding, 12)
    TOKEN(qreal, itemVerticalPadding, ItemVerticalPadding, 12)
    TOKEN(qreal, scrollWidth, ScrollWidth, 4)
    ROLE(scrollColor, ScrollColor, outline)
    TOKEN(QObject *, label, Label, Typography::instance()->labelLarge())
    TOKEN(QObject *, supporting, Supporting, Typography::instance()->bodyMedium())
    TOKEN(QObject *, trailing, Trailing, Typography::instance()->labelLarge())
    TOKEN(qreal, closedScale, ClosedScale, 0.8)
    TOKEN(QObject *, motion, Motion, Appearance::instance()->fastSpatial())
    TOKEN(QObject *, effectsMotion, EffectsMotion, Appearance::instance()->fastEffects())
};

class FabMenuTokens : public TokenGroup {
    Q_OBJECT
  public:
    using TokenGroup::TokenGroup;

    TOKEN(qreal, closeSize, CloseSize, 56)
    TOKEN(qreal, closeIcon, CloseIcon, 20)
    TOKEN(qreal, closeGap, CloseGap, 8)
    TOKEN(qreal, itemGap, ItemGap, 4)
    TOKEN(qreal, edgePadding, EdgePadding, 16)
    TOKEN(qreal, itemHeight, ItemHeight, 56)
    TOKEN(qreal, itemHorizontalPadding, ItemHorizontalPadding, 24)
    TOKEN(qreal, itemIconSpacing, ItemIconSpacing, 8)
    TOKEN(qreal, itemIconSize, ItemIconSize, 24)
    TOKEN(QObject *, itemFont, ItemFont, Typography::instance()->titleMedium())
    TOKEN(QObject *, staggerMotion, StaggerMotion, Appearance::instance()->slowEffects())
    TOKEN(QObject *, itemMotion, ItemMotion, Appearance::instance()->fastSpatial())
    TOKEN(QObject *, effectsMotion, EffectsMotion, Appearance::instance()->fastEffects())
};

class SplitButtonTokens : public TokenGroup {
    Q_OBJECT
  public:
    using TokenGroup::TokenGroup;

    TOKEN(qreal, spacing, Spacing, 2)
    TOKEN(int, rotationDuration, RotationDuration, 350)
    TOKEN(QVariantList, rotationCurve, RotationCurve, QVariantList{0.27, 1.06, 0.18, 1, 1, 1})
    const QVariantMap defaultSizeTable = defaultSizes();
    TOKEN(QVariantMap, sizes, Sizes, defaultSizeTable)
    QVariantMap defaultSizes() const
    {
        QVariantMap result;
        result.insert(QStringLiteral("extraSmall"), QVariantMap{{QStringLiteral("inner"), 4}, {QStringLiteral("active"), 8}, {QStringLiteral("endPadding"), 10}, {QStringLiteral("arrow"), 22}, {QStringLiteral("width"), 48}, {QStringLiteral("shift"), 1}});
        result.insert(QStringLiteral("small"), QVariantMap{{QStringLiteral("inner"), 4}, {QStringLiteral("active"), 12}, {QStringLiteral("endPadding"), 12}, {QStringLiteral("arrow"), 22}, {QStringLiteral("width"), 48}, {QStringLiteral("shift"), 1}});
        result.insert(QStringLiteral("medium"), QVariantMap{{QStringLiteral("inner"), 4}, {QStringLiteral("active"), 12}, {QStringLiteral("endPadding"), 24}, {QStringLiteral("arrow"), 26}, {QStringLiteral("width"), 56}, {QStringLiteral("shift"), 2}});
        result.insert(QStringLiteral("large"), QVariantMap{{QStringLiteral("inner"), 8}, {QStringLiteral("active"), 20}, {QStringLiteral("endPadding"), 48}, {QStringLiteral("arrow"), 38}, {QStringLiteral("width"), 96}, {QStringLiteral("shift"), 3}});
        result.insert(QStringLiteral("extraLarge"), QVariantMap{{QStringLiteral("inner"), 12}, {QStringLiteral("active"), 20}, {QStringLiteral("endPadding"), 64}, {QStringLiteral("arrow"), 50}, {QStringLiteral("width"), 136}, {QStringLiteral("shift"), 6}});
        return result;
    }
};

class ButtonGroupTokens : public TokenGroup {
    Q_OBJECT
  public:
    using TokenGroup::TokenGroup;

    TOKEN(qreal, connectedSpacing, ConnectedSpacing, 2)
    TOKEN(qreal, expandedRatio, ExpandedRatio, 0.15)
    const QVariantMap defaultSizeTable = defaultSizes();
    TOKEN(QVariantMap, sizes, Sizes, defaultSizeTable)
    QVariantMap defaultSizes() const
    {
        QVariantMap result;
        result.insert(QStringLiteral("extraSmall"), QVariantMap{{QStringLiteral("spacing"), 18}, {QStringLiteral("inner"), 4}, {QStringLiteral("pressed"), 2}});
        result.insert(QStringLiteral("small"), QVariantMap{{QStringLiteral("spacing"), 12}, {QStringLiteral("inner"), 8}, {QStringLiteral("pressed"), 4}});
        result.insert(QStringLiteral("medium"), QVariantMap{{QStringLiteral("spacing"), 8}, {QStringLiteral("inner"), 8}, {QStringLiteral("pressed"), 4}});
        result.insert(QStringLiteral("large"), QVariantMap{{QStringLiteral("spacing"), 8}, {QStringLiteral("inner"), 16}, {QStringLiteral("pressed"), 12}});
        result.insert(QStringLiteral("extraLarge"), QVariantMap{{QStringLiteral("spacing"), 8}, {QStringLiteral("inner"), 20}, {QStringLiteral("pressed"), 16}});
        return result;
    }
};

class ButtonTokens : public TokenGroup {
    Q_OBJECT
  public:
    using TokenGroup::TokenGroup;

    TOKEN(qreal, minWidth, MinWidth, 58)
    TOKEN(qreal, minHeight, MinHeight, 40)
    TOKEN(qreal, classicIconSize, ClassicIconSize, 18)
    TOKEN(qreal, classicHorizontalPadding, ClassicHorizontalPadding, 24)
    TOKEN(qreal, classicWithIconStartPadding, ClassicWithIconStartPadding, 16)
    TOKEN(qreal, classicVerticalPadding, ClassicVerticalPadding, 8)
    TOKEN(qreal, textButtonHorizontalPadding, TextButtonHorizontalPadding, 12)
    TOKEN(qreal, textButtonWithIconEndPadding, TextButtonWithIconEndPadding, 16)
    TOKEN(qreal, restingElevation, RestingElevation, 1)
    TOKEN(qreal, hoveredElevation, HoveredElevation, 3)
    TOKEN(qreal, minimumTarget, MinimumTarget, 48)
    TOKEN(qreal, focusThickness, FocusThickness, 3)
    TOKEN(qreal, focusOffset, FocusOffset, 2)
    TOKEN(qreal, disabledContainerOpacity, DisabledContainerOpacity, 0.10)
    TOKEN(qreal, tonalDisabledContainerOpacity, TonalDisabledContainerOpacity, 0.12)
    TOKEN(qreal, disabledOutlineOpacity, DisabledOutlineOpacity, 0.10)
    TOKEN(qreal, disabledContentOpacity, DisabledContentOpacity, 0.38)
    const QVariantMap defaultSizeTable = defaultSizes();
    TOKEN(QVariantMap, sizes, Sizes, defaultSizeTable)
    QVariantMap defaultSizes() const
    {
        QVariantMap result;
        result.insert(QStringLiteral("extraSmall"), QVariantMap{{QStringLiteral("height"), 32}, {QStringLiteral("padding"), 12}, {QStringLiteral("verticalPadding"), 6}, {QStringLiteral("icon"), 20}, {QStringLiteral("gap"), 4}, {QStringLiteral("square"), 12}, {QStringLiteral("pressed"), 8}, {QStringLiteral("outline"), 1}, {QStringLiteral("font"), QVariant::fromValue<QObject *>(Typography::instance()->labelLarge())}});
        result.insert(QStringLiteral("small"), QVariantMap{{QStringLiteral("height"), 40}, {QStringLiteral("padding"), 16}, {QStringLiteral("verticalPadding"), 10}, {QStringLiteral("icon"), 20}, {QStringLiteral("gap"), 8}, {QStringLiteral("square"), 12}, {QStringLiteral("pressed"), 8}, {QStringLiteral("outline"), 1}, {QStringLiteral("font"), QVariant::fromValue<QObject *>(Typography::instance()->labelLarge())}});
        result.insert(QStringLiteral("medium"), QVariantMap{{QStringLiteral("height"), 56}, {QStringLiteral("padding"), 24}, {QStringLiteral("verticalPadding"), 16}, {QStringLiteral("icon"), 24}, {QStringLiteral("gap"), 8}, {QStringLiteral("square"), 16}, {QStringLiteral("pressed"), 12}, {QStringLiteral("outline"), 1}, {QStringLiteral("font"), QVariant::fromValue<QObject *>(Typography::instance()->titleMedium())}});
        result.insert(QStringLiteral("large"), QVariantMap{{QStringLiteral("height"), 96}, {QStringLiteral("padding"), 48}, {QStringLiteral("verticalPadding"), 32}, {QStringLiteral("icon"), 32}, {QStringLiteral("gap"), 12}, {QStringLiteral("square"), 28}, {QStringLiteral("pressed"), 16}, {QStringLiteral("outline"), 2}, {QStringLiteral("font"), QVariant::fromValue<QObject *>(Typography::instance()->headlineSmall())}});
        result.insert(QStringLiteral("extraLarge"), QVariantMap{{QStringLiteral("height"), 136}, {QStringLiteral("padding"), 64}, {QStringLiteral("verticalPadding"), 48}, {QStringLiteral("icon"), 40}, {QStringLiteral("gap"), 16}, {QStringLiteral("square"), 28}, {QStringLiteral("pressed"), 16}, {QStringLiteral("outline"), 3}, {QStringLiteral("font"), QVariant::fromValue<QObject *>(Typography::instance()->headlineLarge())}});
        return result;
    }
};

class IconButtonTokens : public TokenGroup {
    Q_OBJECT
  public:
    using TokenGroup::TokenGroup;

    TOKEN(qreal, minimumTarget, MinimumTarget, 48)
    TOKEN(qreal, focusThickness, FocusThickness, 3)
    TOKEN(qreal, focusOffset, FocusOffset, 2)
    TOKEN(qreal, disabledContainerOpacity, DisabledContainerOpacity, 0.10)
    TOKEN(qreal, disabledContentOpacity, DisabledContentOpacity, 0.38)
    const QVariantMap defaultSizeTable = defaultSizes();
    TOKEN(QVariantMap, sizes, Sizes, defaultSizeTable)
    QVariantMap defaultSizes() const
    {
        QVariantMap result;
        result.insert(QStringLiteral("extraSmall"), QVariantMap{{QStringLiteral("height"), 32}, {QStringLiteral("widths"), QVariantMap{{QStringLiteral("narrow"), 28}, {QStringLiteral("uniform"), 32}, {QStringLiteral("wide"), 40}}}, {QStringLiteral("icon"), 20}, {QStringLiteral("square"), 12}, {QStringLiteral("pressed"), 8}, {QStringLiteral("outline"), 1}});
        result.insert(QStringLiteral("small"), QVariantMap{{QStringLiteral("height"), 40}, {QStringLiteral("widths"), QVariantMap{{QStringLiteral("narrow"), 32}, {QStringLiteral("uniform"), 40}, {QStringLiteral("wide"), 52}}}, {QStringLiteral("icon"), 24}, {QStringLiteral("square"), 12}, {QStringLiteral("pressed"), 8}, {QStringLiteral("outline"), 1}});
        result.insert(QStringLiteral("medium"), QVariantMap{{QStringLiteral("height"), 56}, {QStringLiteral("widths"), QVariantMap{{QStringLiteral("narrow"), 48}, {QStringLiteral("uniform"), 56}, {QStringLiteral("wide"), 72}}}, {QStringLiteral("icon"), 24}, {QStringLiteral("square"), 16}, {QStringLiteral("pressed"), 12}, {QStringLiteral("outline"), 1}});
        result.insert(QStringLiteral("large"), QVariantMap{{QStringLiteral("height"), 96}, {QStringLiteral("widths"), QVariantMap{{QStringLiteral("narrow"), 64}, {QStringLiteral("uniform"), 96}, {QStringLiteral("wide"), 128}}}, {QStringLiteral("icon"), 32}, {QStringLiteral("square"), 28}, {QStringLiteral("pressed"), 16}, {QStringLiteral("outline"), 2}});
        result.insert(QStringLiteral("extraLarge"), QVariantMap{{QStringLiteral("height"), 136}, {QStringLiteral("widths"), QVariantMap{{QStringLiteral("narrow"), 104}, {QStringLiteral("uniform"), 136}, {QStringLiteral("wide"), 184}}}, {QStringLiteral("icon"), 40}, {QStringLiteral("square"), 28}, {QStringLiteral("pressed"), 16}, {QStringLiteral("outline"), 3}});
        return result;
    }
};

class AnimationTokens : public TokenGroup {
    Q_OBJECT
  public:
    using TokenGroup::TokenGroup;
    CONSTANT_TOKEN(QObject *, standard, &m_standard)
    CONSTANT_TOKEN(QObject *, standardAccel, &m_standardAccel)
    CONSTANT_TOKEN(QObject *, standardDecel, &m_standardDecel)
    CONSTANT_TOKEN(QObject *, expressiveFastSpatial, &m_expressiveFastSpatial)
    CONSTANT_TOKEN(QObject *, expressiveDefaultSpatial, &m_expressiveDefaultSpatial)
    CONSTANT_TOKEN(QObject *, expressiveSlowSpatial, &m_expressiveSlowSpatial)
    CONSTANT_TOKEN(QObject *, expressiveFastEffects, &m_expressiveFastEffects)
    CONSTANT_TOKEN(QObject *, expressiveDefaultEffects, &m_expressiveDefaultEffects)
    CONSTANT_TOKEN(QObject *, expressiveSlowEffects, &m_expressiveSlowEffects)
    CONSTANT_TOKEN(QObject *, expressiveEffects, &m_expressiveEffects)

  private:
    mutable AnimationSpec m_standard{this, Appearance::token("durations.normal").toInt(),
        Appearance::token("curves.standard").toList()};
    mutable AnimationSpec m_standardAccel{this, Appearance::token("durations.normal").toInt(),
        Appearance::token("curves.standardAccel").toList()};
    mutable AnimationSpec m_standardDecel{this, Appearance::token("durations.normal").toInt(),
        Appearance::token("curves.standardDecel").toList()};
    mutable AnimationSpec m_expressiveFastSpatial{this, Appearance::token("durations.expressiveFastSpatial").toInt(),
        Appearance::token("curves.expressiveFastSpatial").toList()};
    mutable AnimationSpec m_expressiveDefaultSpatial{this, Appearance::token("durations.expressiveDefaultSpatial").toInt(),
        Appearance::token("curves.expressiveDefaultSpatial").toList()};
    mutable AnimationSpec m_expressiveSlowSpatial{this, Appearance::token("durations.expressiveSlowSpatial").toInt(),
        Appearance::token("curves.expressiveSlowSpatial").toList()};
    mutable AnimationSpec m_expressiveFastEffects{this, Appearance::token("durations.expressiveFastEffects").toInt(),
        Appearance::token("curves.expressiveFastEffects").toList()};
    mutable AnimationSpec m_expressiveDefaultEffects{this, Appearance::token("durations.expressiveDefaultEffects").toInt(),
        Appearance::token("curves.expressiveDefaultEffects").toList()};
    mutable AnimationSpec m_expressiveSlowEffects{this, Appearance::token("durations.expressiveSlowEffects").toInt(),
        Appearance::token("curves.expressiveSlowEffects").toList()};
    mutable AnimationSpec m_expressiveEffects{this, Appearance::token("durations.expressiveDefaultEffects").toInt(),
        Appearance::token("curves.expressiveDefaultEffects").toList()};
};

#undef TOKEN
#undef CONSTANT_TOKEN
#undef ROLE

} // namespace

Appearance::Appearance()
{
    auto *palette = ThemeController::instance()->colors();
    connect(palette, &ColorPalette::roleValueChanged, this, &Appearance::tokensChanged);
    connect(palette, &ColorPalette::roleValueChanged, this, &Appearance::dividerColorChanged);
    connect(Fonts::instance(), &Fonts::uiChanged, this, &Appearance::tokensChanged);
    connect(Fonts::instance(), &Fonts::monoChanged, this, &Appearance::tokensChanged);
}

Appearance *Appearance::instance()
{
    static Appearance appearance;
    return &appearance;
}

Appearance *Appearance::create(QQmlEngine *, QJSEngine *)
{
    QJSEngine::setObjectOwnership(instance(), QJSEngine::CppOwnership);
    return instance();
}

QVariant Appearance::token(const char *path)
{
    if (!path || !*path)
        return {};
    QVariant current = QVariant::fromValue<QObject *>(instance());
    for (const auto &part : QByteArray::fromRawData(path, qstrlen(path)).split('.')) {
        if (auto *object = current.value<QObject *>())
            current = object->property(part.constData());
        else
            current = current.toMap().value(QString::fromLatin1(part));
        if (!current.isValid())
            break;
    }
    return current;
}

QColor Appearance::dividerColor() const { return ThemeController::instance()->colors()->outlineVariant(); }
QObject *Appearance::interaction() const { return ThemeController::instance()->interaction(); }

// Create groups on first access. StateLayer, for example, needs only the
// interaction constants and does not allocate the rest of the token tree.
#define GROUP(name, type, ...)                                                 \
    QObject *Appearance::name() const                                          \
    {                                                                          \
        if (!m_##name)                                                         \
            m_##name = new type(__VA_ARGS__);                                  \
        return m_##name;                                                       \
    }

GROUP(spacing, SpacingTokens, instance())
GROUP(shapes, ShapesTokens, instance())
GROUP(elevation, ElevationTokens, instance())
GROUP(rounding, RoundingTokens, instance())
GROUP(curves, CurvesTokens, instance())
GROUP(durations, DurationsTokens, instance())
GROUP(navigationRail, NavigationRailTokens, instance())
GROUP(navigationBar, NavigationBarTokens, instance())
GROUP(progressIndicator, ProgressIndicatorTokens, instance())
GROUP(loadingIndicator, LoadingIndicatorTokens, instance())
GROUP(list, ListTokens, instance())
GROUP(divider, DividerTokens, instance())
GROUP(snackbar, SnackbarTokens, instance())
GROUP(slider, SliderTokens, instance())
GROUP(sideSheet, SideSheetTokens, instance())
GROUP(bottomSheet, BottomSheetTokens, instance())
GROUP(dialog, DialogTokens, instance())
GROUP(toolbar, ToolbarTokens, instance())
GROUP(appBar, AppBarTokens, instance())
GROUP(search, SearchTokens, instance())
GROUP(scrollField, ScrollFieldTokens, instance())
GROUP(timePicker, TimePickerTokens, instance())
GROUP(datePicker, DatePickerTokens, instance())
GROUP(chip, ChipTokens, instance())
GROUP(textField, TextFieldTokens, instance())
GROUP(tabs, TabsTokens, instance())
GROUP(switchControl, SwitchControlTokens, instance())
GROUP(radioButton, RadioButtonTokens, instance())
GROUP(checkBox, CheckBoxTokens, instance())
GROUP(carousel, CarouselTokens, instance())
GROUP(card, CardTokens, instance())
GROUP(badge, BadgeTokens, instance())
GROUP(tooltip, TooltipTokens, instance())
GROUP(fab, FabTokens, instance())
GROUP(menu, MenuTokens, instance())
GROUP(fabMenu, FabMenuTokens, instance())
GROUP(splitButton, SplitButtonTokens, instance())
GROUP(buttonGroup, ButtonGroupTokens, instance())
GROUP(button, ButtonTokens, instance())
GROUP(iconButton, IconButtonTokens, instance())
GROUP(animation, AnimationTokens, instance())
GROUP(defaultSpatial, MotionSpring, instance(), token("durations.expressiveDefaultSpatial").toInt(), 380, 0.8)
GROUP(fastSpatial, MotionSpring, instance(), token("durations.expressiveFastSpatial").toInt(), 800, 0.6)
GROUP(fastEffects, MotionSpring, instance(), token("durations.expressiveFastEffects").toInt(), 3800, 1)
GROUP(slowEffects, MotionSpring, instance(), token("durations.expressiveSlowEffects").toInt(), 800, 1)
#undef GROUP

QColor Appearance::contentColorFor(const QColor &background) const
{
    auto *bar = static_cast<ToolbarTokens *>(toolbar());
    // An unchanged background can acquire a different foreground. The
    // roles share one notifier; toolbar overrides can change independently.
    if (auto *engine = qmlEngine(this)) {
        static const auto &palette = ColorPalette::staticMetaObject;
        static const auto role = palette.property(palette.indexOfProperty("primary"));
        engine->captureProperty(ThemeController::instance()->colors(), role);
        static const auto &meta = ToolbarTokens::staticMetaObject;
        static const QMetaProperty toolbarColors[] = {
            meta.property(meta.indexOfProperty("standardContainerColor")),
            meta.property(meta.indexOfProperty("standardContentColor")),
            meta.property(meta.indexOfProperty("vibrantContainerColor")),
            meta.property(meta.indexOfProperty("vibrantContentColor"))
        };
        for (const auto &property : toolbarColors)
            engine->captureProperty(bar, property);
    }
    if (background == bar->standardContainerColor()) return bar->standardContentColor();
    if (background == bar->vibrantContainerColor()) return bar->vibrantContentColor();
    const auto *p = ThemeController::instance()->colors();
    if (background == p->inverseSurface()) return p->inverseOnSurface();
    if (background == p->primary()) return p->onPrimary();
    if (background == p->secondary()) return p->onSecondary();
    if (background == p->tertiary()) return p->onTertiary();
    if (background == p->error()) return p->onError();
    if (background == p->primaryContainer()) return p->onPrimaryContainer();
    if (background == p->secondaryContainer()) return p->onSecondaryContainer();
    if (background == p->tertiaryContainer()) return p->onTertiaryContainer();
    if (background == p->errorContainer()) return p->onErrorContainer();
    if (background == p->surface() || background == p->surfaceDim() || background == p->surfaceBright()
        || background == p->surfaceContainerLowest() || background == p->surfaceContainerLow()
        || background == p->surfaceContainer() || background == p->surfaceContainerHigh()
        || background == p->surfaceContainerHighest())
        return p->onSurface();
    if (background == p->primaryFixed() || background == p->primaryFixedDim()) return p->onPrimaryFixed();
    if (background == p->secondaryFixed() || background == p->secondaryFixedDim()) return p->onSecondaryFixed();
    if (background == p->tertiaryFixed() || background == p->tertiaryFixedDim()) return p->onTertiaryFixed();
    return bar->standardContentColor();
}

} // namespace md3e

#include "Appearance.moc"
