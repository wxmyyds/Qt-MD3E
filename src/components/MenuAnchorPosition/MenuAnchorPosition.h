#pragma once

#include <QObject>
#include <QJSValue>
#include <QtQml/qqmlregistration.h>

namespace md3e {

class MenuAnchorPosition : public QObject {
    Q_OBJECT
    QML_ELEMENT
  public:
    enum Position { Above, Below, Left, Right, Start, End };
    Q_ENUM(Position)
};

class MenuAnchorPositionCustom : public QObject {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(QJSValue xCandidates READ xCandidates WRITE setXCandidates NOTIFY xCandidatesChanged REQUIRED FINAL)
    Q_PROPERTY(QJSValue yCandidates READ yCandidates WRITE setYCandidates NOTIFY yCandidatesChanged REQUIRED FINAL)
  public:
    using QObject::QObject;
    QJSValue xCandidates() const { return m_x; }
    QJSValue yCandidates() const { return m_y; }
    void setXCandidates(const QJSValue &value)
    {
        if (m_x.strictlyEquals(value)) return;
        m_x = value;
        emit xCandidatesChanged();
    }
    void setYCandidates(const QJSValue &value)
    {
        if (m_y.strictlyEquals(value)) return;
        m_y = value;
        emit yCandidatesChanged();
    }
  signals:
    void xCandidatesChanged();
    void yCandidatesChanged();
  private:
    QJSValue m_x, m_y;
};

} // namespace md3e
