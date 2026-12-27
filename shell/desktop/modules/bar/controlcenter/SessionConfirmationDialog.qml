import QtQuick
import qs.desktop.modules.bar
import qs.desktop.modules.common
import "../../../../shared/qml/i18n"

KosFloatPanel {
    id: sessionConfirm
    objectName: "control-center-session-confirmation"
    property string actionLabel: ""
    signal cancelRequested()
    signal confirmRequested()
    modal: true
    backdropMode: "dim"
    backdropOpacity: 0.45
    dismissOnBackdrop: true
    contentPadding: 0
    radius: AppearanceTokens.surface.pick(AppearanceTokens.shape.extraLarge, 22)
    onBackdropClicked: sessionConfirm.cancelRequested()

    Item {
        width: 300
        height: 204

        Rectangle {
            width: 56
            height: 56
            radius: width / 2
            anchors {
                top: parent.top
                topMargin: 20
                horizontalCenter: parent.horizontalCenter
            }
            color: Qt.rgba(0.953, 0.545, 0.659, 0.14)
            border.width: 1
            border.color: Qt.rgba(0.953, 0.545, 0.659, 0.45)

            BundledIcon {
                outlined: false
                anchors.centerIn: parent
                width: 26
                height: 26
                name: BundledIcons.roleName(sessionConfirm.actionLabel === "poweroff"
                    ? "powerOff"
                    : (sessionConfirm.actionLabel === "reboot" || sessionConfirm.actionLabel === "reboot-windows"
                        ? "reboot" : "logout"))
                color: "#f38ba8"
            }
        }

        Text {
            anchors {
                top: parent.top
                topMargin: 88
                left: parent.left
                right: parent.right
            }
            horizontalAlignment: Text.AlignHCenter
            text: sessionConfirm.actionLabel === "poweroff" ? I18n.tr("Power off now?")
                : (sessionConfirm.actionLabel === "reboot-windows" ? I18n.tr("Restart to Windows?")
                : (sessionConfirm.actionLabel === "reboot" ? I18n.tr("Restart now?") : I18n.tr("Log out now?")))
            color: sessionConfirm.contentForegroundColor
            font { pixelSize: 16; weight: Font.Bold; family: "sans-serif" }
        }

        Text {
            anchors {
                top: parent.top
                topMargin: 114
                left: parent.left
                right: parent.right
            }
            horizontalAlignment: Text.AlignHCenter
            text: sessionConfirm.actionLabel === "reboot-windows"
                ? I18n.tr("Next boot only, then back to CachyOS")
                : I18n.tr("Unsaved work may be lost")
            color: sessionConfirm.contentSecondaryColor
            font { pixelSize: 12; family: "sans-serif" }
        }

        Row {
            anchors {
                horizontalCenter: parent.horizontalCenter
                bottom: parent.bottom
                bottomMargin: 18
            }
            spacing: 12

            Rectangle {
                width: 104
                height: 32
                radius: height / 2
                color: sessionConfirm.contentControlFill

                Text {
                    anchors.centerIn: parent
                    text: I18n.tr("Cancel")
                    color: sessionConfirm.contentForegroundColor
                    font { pixelSize: 13; weight: Font.Medium; family: "sans-serif" }
                }

                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: sessionConfirm.cancelRequested()
                }
            }

            Rectangle {
                width: 108
                height: 34
                radius: height / 2
                color: executeConfirmMouse.containsMouse
                    ? "#f38ba8" : Qt.rgba(0.953, 0.545, 0.659, 0.22)
                border.width: 1
                border.color: Qt.rgba(0.953, 0.545, 0.659, 0.65)
                Behavior on color { ColorAnimation { duration: 120 } }

                Text {
                    anchors.centerIn: parent
                    text: sessionConfirm.actionLabel === "poweroff" ? I18n.tr("Power Off")
                        : (sessionConfirm.actionLabel === "reboot" || sessionConfirm.actionLabel === "reboot-windows"
                            ? I18n.tr("Restart") : I18n.tr("Log Out"))
                    color: executeConfirmMouse.containsMouse ? "#11111b" : "#f38ba8"
                    font { pixelSize: 13; weight: Font.DemiBold; family: "sans-serif" }
                }

                MouseArea {
                    id: executeConfirmMouse
                    objectName: "executeConfirmMouse"
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: sessionConfirm.confirmRequested()
                }
            }
        }
    }
}
