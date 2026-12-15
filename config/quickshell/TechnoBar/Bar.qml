import Quickshell
import Quickshell.Hyprland
import Quickshell.Services.Pipewire
import QtQuick
import QtQuick.Layouts

// Top bar: workspaces, active window, CPU / MEM / VOL
BarWindow {
    id: win
    required property var modelData
    screen: modelData
    atTop: true

    // ── audio ──
    PwObjectTracker { objects: [Pipewire.defaultAudioSink] }
    readonly property var sink: Pipewire.defaultAudioSink
    readonly property int vol: sink?.audio ? Math.round(sink.audio.volume * 100) : 0
    readonly property bool muted: sink?.audio?.muted ?? false

    // ── left: logo + workspaces ──
    RowLayout {
        anchors.left: parent.left
        anchors.leftMargin: 16
        anchors.verticalCenter: parent.verticalCenter
        spacing: 12

        Label {
            text: "◢◤ NODE//01"
            font.pixelSize: Theme.fontSize + 1
        }

        Rectangle { width: 1; height: 16; color: Theme.dim }

        Row {
            spacing: 4
            Repeater {
                model: Hyprland.workspaces
                delegate: Rectangle {
                    required property var modelData
                    visible: modelData.id > 0
                    width: 24; height: 22
                    color: modelData.focused ? Theme.cyan : Theme.panel
                    border.color: modelData.focused ? Theme.cyan : Theme.faint
                    border.width: 1

                    Label {
                        anchors.centerIn: parent
                        text: modelData.id
                        color: modelData.focused ? Theme.bg
                             : modelData.active ? Theme.cyan : Theme.dim
                    }
                    MouseArea {
                        anchors.fill: parent
                        onClicked: modelData.activate()
                    }
                }
            }
        }
    }

    // ── center: active window ──
    Row {
        anchors.centerIn: parent
        spacing: 6

        Label {
            text: "🩵"
        	SequentialAnimation on opacity {
                loops: Animation.Infinite
                NumberAnimation { to: 0; duration: 500 }
                NumberAnimation { to: 1; duration: 500 }
		PauseAnimation { duration: 100 }
		}
        }
        Label {
            width: Math.min(implicitWidth, 380)
            elide: Text.ElideRight
            text: (Hyprland.activeToplevel?.title ?? "").toUpperCase() || "IDLE"
        }
        Label {
            text: "🩵"
            SequentialAnimation on opacity {
                loops: Animation.Infinite
                NumberAnimation { to: 0; duration: 500 }
                NumberAnimation { to: 1; duration: 500 }
                PauseAnimation { duration: 100 }
            }
        }
    }

    // ── right: stats + volume ──
    RowLayout {
        anchors.right: parent.right
        anchors.rightMargin: 16
        anchors.verticalCenter: parent.verticalCenter
        spacing: 8

        Chip {
            Label { text: "CPU"; color: Theme.dim }
            Meter { value: Stats.cpu }
            Label { text: Stats.cpu.toString().padStart(2, "0") + "%" }
        }

        Chip {
            Label { text: "MEM"; color: Theme.dim }
            Meter { value: Stats.mem }
            Label { text: Stats.mem.toString().padStart(2, "0") + "%" }
        }

        Chip {
            accent: win.muted ? Theme.alert : Theme.cyan
            onClicked: if (win.sink?.audio) win.sink.audio.muted = !win.sink.audio.muted
            onScrolled: dy => {
                if (!win.sink?.audio) return;
                const v = win.sink.audio.volume + (dy > 0 ? 0.02 : -0.02);
                win.sink.audio.volume = Math.max(0, Math.min(1, v));
            }
            Label { text: "VOL"; color: Theme.dim }
            Meter { value: win.muted ? 0 : win.vol }
            Label {
                text: win.muted ? "MUTE" : win.vol.toString().padStart(2, "0") + "%"
                color: win.muted ? Theme.alert : Theme.cyan
            }
        }
    }
}
