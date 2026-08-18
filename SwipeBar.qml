import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import qs.Modules.Plugins

PluginComponent {
    id: pluginRoot
    pluginId: "iosSwipeBar"

    PanelWindow {
        id: root

        WlrLayershell.namespace: "ios-swipe-bar"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

        anchors {
            bottom: true
        }

        width: usePixelNav ? 240 : 300
        height: 40
        color: "transparent"

        property bool usePixelNav: false

        Process {
            id: checkSettingsProc
            command: ["sh", "-c", "grep -rq '\"usePixelNav\": *true' " + Quickshell.env("HOME") + "/.config/DankMaterialShell/"]
            onExited: (exitCode, exitStatus) => {
                root.usePixelNav = (exitCode === 0);
            }
        }

        Timer {
            interval: 500
            running: true
            repeat: true
            triggeredOnStart: true
            onTriggered: {
                if (!checkSettingsProc.running) {
                    checkSettingsProc.running = true;
                }
            }
        }

        // --- 1. GESTURE SWIPE PILL MODE ---
        Item {
            anchors.fill: parent
            visible: !root.usePixelNav

            Rectangle {
                id: pill
                width: 140
                height: 6
                radius: 3
                color: "white"
                opacity: 0.7

                anchors.centerIn: parent
                anchors.verticalCenterOffset: 10

                Behavior on width { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
                Behavior on opacity { NumberAnimation { duration: 200 } }
                Behavior on scale { NumberAnimation { duration: 200; easing.type: Easing.OutBack } }
            }

            MouseArea {
                id: mouseArea
                width: 160
                height: parent.height
                anchors.centerIn: parent

                property real startY: 0
                property bool hasHeld: false

                Timer {
                    id: holdTimer
                    interval: 400
                    repeat: false
                    onTriggered: {
                        parent.hasHeld = true;
                        overviewProcess.running = true;
                        pill.scale = 1.1;
                        pill.opacity = 1.0;
                    }
                }

                onPressed: (mouse) => {
                    startY = mouse.y;
                    hasHeld = false;
                    pill.width = 160;
                    pill.opacity = 1.0;
                    holdTimer.restart();
                }

                onReleased: (mouse) => {
                    holdTimer.stop();
                    pill.scale = 1.0;
                    pill.width = 140;
                    pill.opacity = 0.7;

                    if (!hasHeld && startY - mouse.y > 15) {
                        closeProcess.running = true;
                    }
                    hasHeld = false;
                }

                onCanceled: {
                    holdTimer.stop();
                    pill.scale = 1.0;
                    pill.width = 140;
                    pill.opacity = 0.7;
                    hasHeld = false;
                }
            }
        }

        // --- 2. FILLED MATERIAL 3 PIXEL NAVIGATION BUTTONS ---
        Row {
            id: pixelNavBar
            anchors.centerIn: parent
            spacing: 48
            visible: root.usePixelNav

            // BACK BUTTON (Filled Left Triangle)
            Item {
                width: 32; height: 32

                Canvas {
                    id: backIcon
                    width: 14; height: 14
                    anchors.centerIn: parent
                    opacity: backArea.pressed ? 0.4 : 0.9

                    onPaint: {
                        var ctx = getContext("2d");
                        ctx.reset();
                        ctx.fillStyle = "white";
                        ctx.beginPath();
                        ctx.moveTo(13, 1);
                        ctx.lineTo(2, 7);
                        ctx.lineTo(13, 13);
                        ctx.closePath();
                        ctx.fill();
                    }
                }

                MouseArea {
                    id: backArea
                    anchors.fill: parent
                    onClicked: backProcess.running = true
                }
            }

            // HOME BUTTON (Filled Circle)
            Item {
                width: 32; height: 32

                Rectangle {
                    width: 13; height: 13
                    radius: 6.5
                    color: "white"
                    anchors.centerIn: parent
                    opacity: homeArea.pressed ? 0.4 : 0.9
                }

                MouseArea {
                    id: homeArea
                    anchors.fill: parent
                    onClicked: closeProcess.running = true
                }
            }

            // OVERVIEW BUTTON (Filled Rounded Square)
            Item {
                width: 32; height: 32

                Rectangle {
                    width: 12; height: 12
                    radius: 2.5
                    color: "white"
                    anchors.centerIn: parent
                    opacity: overviewArea.pressed ? 0.4 : 0.9
                }

                MouseArea {
                    id: overviewArea
                    anchors.fill: parent
                    onClicked: overviewProcess.running = true
                }
            }
        }

        Process {
            id: closeProcess
            command: ["niri", "msg", "action", "close-window"]
        }

        Process {
            id: overviewProcess
            command: ["niri", "msg", "action", "toggle-overview"]
        }

        Process {
            id: backProcess
            command: ["ydotool", "key", "158:1", "158:0"]
        }
    }
}
