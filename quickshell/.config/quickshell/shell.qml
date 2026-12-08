
import Quickshell
import Quickshell.Hyprland
import Quickshell.Services.UPower
import Quickshell.Services.Pipewire
import QtQuick

PanelWindow {
    id: bar
    anchors { top: true; left: true; right: true }
    implicitHeight: 38
    color: "transparent"

    // Monochrome palette
    readonly property color bg: "#111111"
    readonly property color surface: "#262626"
    readonly property color fg: "#e8e8e8"
    readonly property color muted: "#7a7a7a"
    readonly property color accent: "#e8e8e8"
    readonly property color warm: "#ffffff"
    readonly property string fontName: "JetBrainsMono Nerd Font"

    SystemClock { id: clock; precision: SystemClock.Minutes }

    // Keeps the speaker's volume info live
    PwObjectTracker { objects: [ Pipewire.defaultAudioSink ] }
    property var sink: Pipewire.defaultAudioSink

    // Works whether UPower reports 0-1 or 0-100
    property real battery: {
        const p = UPower.displayDevice.percentage
        return p <= 1 ? p * 100 : p
    }

    Rectangle {
        anchors.fill: parent
        anchors.topMargin: 6
        anchors.leftMargin: 10
        anchors.rightMargin: 10
        radius: 12
        color: bar.bg

        // LEFT: workspaces
        Row {
            anchors.left: parent.left
            anchors.leftMargin: 8
            anchors.verticalCenter: parent.verticalCenter
            spacing: 6

            Repeater {
                model: Hyprland.workspaces
                Rectangle {
                    required property var modelData
                    width: modelData.focused ? 34 : 22
                    height: 20
                    radius: 10
                    color: modelData.focused ? bar.accent : bar.surface
                    Behavior on width { NumberAnimation { duration: 150 } }

                    Text {
                        anchors.centerIn: parent
                        text: modelData.id
                        color: modelData.focused ? bar.bg : bar.fg
                        font.family: bar.fontName
                        font.pixelSize: 12
                        font.bold: true
                    }
                    MouseArea {
                        anchors.fill: parent
                        onClicked: modelData.activate()
                    }
                }
            }
        }

        // CENTER: clock
        Text {
            anchors.centerIn: parent
            text: Qt.formatDateTime(clock.date, "ddd MMM d  ·  h:mm AP")
            color: bar.fg
            font.family: bar.fontName
            font.pixelSize: 13
            font.bold: true
        }

        // RIGHT: volume + battery
        Row {
            anchors.right: parent.right
            anchors.rightMargin: 14
            anchors.verticalCenter: parent.verticalCenter
            spacing: 18

            Text {
                text: !bar.sink || !bar.sink.audio ? "VOL --"
                    : bar.sink.audio.muted ? "VOL muted"
                    : "VOL " + Math.round(bar.sink.audio.volume * 100) + "%"
                color: bar.sink && bar.sink.audio && bar.sink.audio.muted ? bar.muted : bar.fg
                font.family: bar.fontName
                font.pixelSize: 13

                MouseArea {
                    anchors.fill: parent
                    onClicked: bar.sink.audio.muted = !bar.sink.audio.muted
                    onWheel: (wheel) => {
                        const step = wheel.angleDelta.y > 0 ? 0.05 : -0.05
                        bar.sink.audio.volume = Math.max(0, Math.min(1, bar.sink.audio.volume + step))
                    }
                }
            }

            Text {
                text: (UPower.onBattery ? "BAT " : "CHG ") + Math.round(bar.battery) + "%"
                color: UPower.onBattery && bar.battery <= 20 ? bar.warm : bar.fg
                font.family: bar.fontName
                font.pixelSize: 13
            }
        }
    }
}