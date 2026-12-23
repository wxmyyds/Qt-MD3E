pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import MD3E.Theme
import MD3E.Components as M

ColumnLayout {
    id: example
    required property QtObject settings
    property int pendingCount: 0
    spacing: 12

    M.SnackbarHostState { id: messages }

    Text {
        Layout.fillWidth: true
        text: "连续归档多封邮件，消息将依次显示。关闭消息会保留归档，点击移回可再次试用。"
        wrapMode: Text.Wrap
        color: Theme.colors.onSurfaceVariant
        font.family: Typography.bodyMedium.family
        font.pixelSize: Typography.bodyMedium.pixelSize
    }

    Rectangle {
        objectName: "snackbarPreview"
        Layout.fillWidth: true
        implicitHeight: body.implicitHeight + 164
        color: Theme.colors.surface
        LayoutMirroring.enabled: example.settings.rtl
        LayoutMirroring.childrenInherit: true

        ColumnLayout {
            id: body
            objectName: "snackbarMailbox"
            anchors.top: parent.top
            anchors.topMargin: 12
            anchors.horizontalCenter: parent.horizontalCenter
            width: Math.min(600, parent.width - 32)
            spacing: 8

            RowLayout {
                Layout.fillWidth: true
                Text {
                    objectName: "snackbarQueue"
                    Layout.fillWidth: true
                    text: example.pendingCount > 1 ? "邮件 · 排队中 " + (example.pendingCount - 1) : "邮件"
                    color: Theme.colors.onSurface
                    font.family: Typography.titleMedium.family
                    font.pixelSize: Typography.titleMedium.pixelSize
                }
                M.Button {
                    objectName: "snackbarDismissCurrent"
                    text: "关闭当前消息"
                    variant: "text"
                    enabled: !!messages.currentSnackbarData
                    onClicked: messages.currentSnackbarData?.dismiss()
                }
            }

            Repeater {
                model: ["会议纪要", "旅行清单", "活动邀请"]
                delegate: RowLayout {
                    id: mail
                    required property int index
                    required property string modelData
                    property bool archived: false
                    property bool pending: false
                    property string feedback: "收件箱"
                    Layout.fillWidth: true
                    spacing: 12

                    function archive() {
                        archived = true;
                        pending = true;
                        feedback = "已归档 · 消息待处理";
                        example.pendingCount++;
                        const options = example.settings;
                        const message = modelData + "已归档" + (options.twoLines ? "\n可在归档中查看" : "");
                        const action = options.action === "none" ? null
                            : options.action === "long" ? "撤销并移回收件箱" : "撤销";
                        messages.showSnackbar(message, action, options.withDismissAction).then(result => {
                            if (result === M.SnackbarResult.ActionPerformed) {
                                archived = false;
                                feedback = "已撤销 · 收件箱";
                            } else if (result === M.SnackbarResult.Dismissed) {
                                feedback = "已归档";
                            }
                            pending = false;
                            example.pendingCount--;
                        });
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 2
                        Text {
                            Layout.fillWidth: true
                            text: mail.modelData
                            color: Theme.colors.onSurface
                            font.family: Typography.titleSmall.family
                            font.pixelSize: Typography.titleSmall.pixelSize
                        }
                        Text {
                            objectName: "snackbarFeedback-" + mail.index
                            Layout.fillWidth: true
                            text: mail.feedback
                            color: mail.archived ? Theme.colors.primary : Theme.colors.onSurfaceVariant
                            font.family: Typography.bodySmall.family
                            font.pixelSize: Typography.bodySmall.pixelSize
                        }
                    }
                    M.Button {
                        objectName: "snackbarArchive-" + mail.index
                        text: mail.archived ? "移回" : "归档"
                        Accessible.name: text + mail.modelData
                        variant: mail.archived ? "outlined" : "tonal"
                        enabled: !mail.pending
                        onClicked: {
                            if (mail.archived) {
                                mail.archived = false;
                                mail.feedback = "已移回 · 收件箱";
                            } else {
                                mail.archive();
                            }
                        }
                    }
                }
            }
        }

        M.SnackbarHost {
            objectName: "snackbarHost"
            hostState: messages
            width: parent.width
            anchors.bottom: parent.bottom
            snackbar: M.Snackbar {
                actionOnNewLine: example.settings.action === "long"
            }
        }
    }
}
