#pragma once

#include "../Style/Defaults.h"

namespace md3e {

class SnackbarDefaults : public style::Defaults {
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    Q_PROPERTY(qreal shape READ shape NOTIFY tokensChanged FINAL)
    Q_PROPERTY(QColor color READ color NOTIFY tokensChanged FINAL)
    Q_PROPERTY(QColor contentColor READ contentColor NOTIFY tokensChanged FINAL)
    Q_PROPERTY(QColor actionColor READ actionColor NOTIFY tokensChanged FINAL)
    Q_PROPERTY(QColor actionContentColor READ actionContentColor NOTIFY tokensChanged FINAL)
    Q_PROPERTY(QColor dismissActionContentColor READ dismissActionContentColor NOTIFY tokensChanged FINAL)

  public:
    using style::Defaults::Defaults;
    static SnackbarDefaults *instance()
    {
        static SnackbarDefaults defaults;
        return &defaults;
    }
    qreal shape() const { return Appearance::token("snackbar.shape").toReal(); }
    QColor color() const { return Appearance::token("snackbar.containerColor").value<QColor>(); }
    QColor contentColor() const { return Appearance::token("snackbar.contentColor").value<QColor>(); }
    QColor actionColor() const { return Appearance::token("snackbar.actionColor").value<QColor>(); }
    QColor actionContentColor() const { return Appearance::token("snackbar.actionColor").value<QColor>(); }
    QColor dismissActionContentColor() const { return Appearance::token("snackbar.dismissActionContentColor").value<QColor>(); }
};

} // namespace md3e
