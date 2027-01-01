#pragma once

#include <QObject>
#include <QQmlParserStatus>
#include <QtQml/qqmlregistration.h>

class QPropertyAnimation;

namespace md3e {

class ScrollFieldState : public QObject, public QQmlParserStatus {
    Q_OBJECT
    QML_ELEMENT
    Q_INTERFACES(QQmlParserStatus)

    Q_PROPERTY(int itemCount READ itemCount WRITE setItemCount NOTIFY itemCountChanged REQUIRED FINAL)
    Q_PROPERTY(int index READ index WRITE setIndex NOTIFY indexChanged FINAL)
    Q_PROPERTY(int selectedOption READ selectedOption WRITE setSelectedOption NOTIFY selectedOptionChanged FINAL)
    Q_PROPERTY(int targetOption READ targetOption NOTIFY targetOptionChanged FINAL)
    Q_PROPERTY(bool isScrollInProgress READ isScrollInProgress NOTIFY isScrollInProgressChanged FINAL)

    // These names are intentionally kept as implementation properties.  TimeScroll
    // uses the same state object as the QML implementation did, while applications
    // only need the public properties above.
    Q_PROPERTY(qreal _position READ position WRITE setPosition NOTIFY positionChanged FINAL)
    Q_PROPERTY(bool _dragging READ dragging WRITE setDragging NOTIFY draggingChanged FINAL)

  public:
    explicit ScrollFieldState(QObject *parent = nullptr);
    ~ScrollFieldState() override;

    int itemCount() const { return m_itemCount; }
    void setItemCount(int value);
    int index() const { return m_index; }
    void setIndex(int value);
    int selectedOption() const { return m_selectedOption; }
    void setSelectedOption(int value);
    int targetOption() const;
    bool isScrollInProgress() const { return m_dragging || m_snapRunning; }

    qreal position() const { return m_position; }
    void setPosition(qreal value);
    bool dragging() const { return m_dragging; }
    void setDragging(bool value);

    Q_INVOKABLE int _wrap(int page) const;
    Q_INVOKABLE int _clamp(int option) const;
    Q_INVOKABLE void scrollToOption(int option);
    Q_INVOKABLE void animateScrollToOption(int option);
    Q_INVOKABLE void _step(int delta);
    Q_INVOKABLE void _settle(int page);

  signals:
    void itemCountChanged();
    void indexChanged();
    void selectedOptionChanged();
    void targetOptionChanged();
    void isScrollInProgressChanged();
    void positionChanged();
    void draggingChanged();
    void _settled(int option);

  protected:
    void classBegin() override { m_ready = false; }
    void componentComplete() override;

  private:
    void syncSelected();
    void finishSnap();
    void setSnapRunning(bool running);
    friend class ScrollField;
    void stopSnap();

    int m_itemCount = 0;
    int m_index = 0;
    int m_selectedOption = 0;
    qreal m_position = 0;
    bool m_dragging = false;
    bool m_ready = true;
    bool m_updating = false;
    bool m_snapRunning = false;
    int m_snapTo = 0;
    QPropertyAnimation *m_snap = nullptr;
};

} // namespace md3e
