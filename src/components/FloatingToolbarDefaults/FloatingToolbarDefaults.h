#pragma once

#include "../FloatingToolbarColors/FloatingToolbarColors.h"

namespace md3e {

class FloatingToolbarDefaults : public QObject {
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    Q_PROPERTY(qreal containerSize READ containerSize NOTIFY containerSizeChanged FINAL)
    Q_PROPERTY(qreal containerShape READ containerShape NOTIFY containerShapeChanged FINAL)
    Q_PROPERTY(qreal containerExpandedElevation READ containerExpandedElevation NOTIFY containerExpandedElevationChanged FINAL)
    Q_PROPERTY(qreal containerCollapsedElevation READ containerCollapsedElevation NOTIFY containerCollapsedElevationChanged FINAL)
    Q_PROPERTY(qreal containerExpandedElevationWithFab READ containerExpandedElevationWithFab NOTIFY containerExpandedElevationWithFabChanged FINAL)
    Q_PROPERTY(qreal screenOffset READ screenOffset NOTIFY screenOffsetChanged FINAL)
    Q_PROPERTY(qreal scrollDistanceThreshold READ scrollDistanceThreshold NOTIFY scrollDistanceThresholdChanged FINAL)
    Q_PROPERTY(qreal containerCollapsedElevationWithFab READ containerCollapsedElevationWithFab CONSTANT FINAL)
    Q_PROPERTY(QVariantMap contentPadding READ contentPadding NOTIFY contentPaddingChanged FINAL)

  public:
    explicit FloatingToolbarDefaults(QObject *parent = nullptr);
    qreal containerSize() const { return m_containerSize; }
    qreal containerShape() const { return m_containerShape; }
    qreal containerExpandedElevation() const { return m_containerExpandedElevation; }
    qreal containerCollapsedElevation() const { return m_containerCollapsedElevation; }
    qreal containerExpandedElevationWithFab() const { return m_containerExpandedElevationWithFab; }
    qreal screenOffset() const { return m_screenOffset; }
    qreal scrollDistanceThreshold() const { return m_scrollDistanceThreshold; }
    qreal containerCollapsedElevationWithFab() const { return {}; }
    QVariantMap contentPadding() const { return m_padding; }
    Q_INVOKABLE QObject *animationSpec() const;
    Q_INVOKABLE FloatingToolbarColors *standardFloatingToolbarColors(const QVariantMap &overrides = {}) const;
    Q_INVOKABLE FloatingToolbarColors *vibrantFloatingToolbarColors(const QVariantMap &overrides = {}) const;

  signals:
    void containerSizeChanged();
    void containerShapeChanged();
    void containerExpandedElevationChanged();
    void containerCollapsedElevationChanged();
    void containerExpandedElevationWithFabChanged();
    void screenOffsetChanged();
    void scrollDistanceThresholdChanged();
    void contentPaddingChanged();

  private:
    void refresh();
    qreal m_containerSize = 0;
    qreal m_containerShape = 0;
    qreal m_containerExpandedElevation = 0;
    qreal m_containerCollapsedElevation = 0;
    qreal m_containerExpandedElevationWithFab = 0;
    qreal m_screenOffset = 0;
    qreal m_scrollDistanceThreshold = 0;
    QVariantMap m_padding;
};

} // namespace md3e
