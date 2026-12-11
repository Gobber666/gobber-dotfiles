import Quickshell
import Quickshell.Services.Pipewire
import Quickshell.Services.SystemTray
import QtQuick
import QtQuick.Layouts

// Second bar (screen bottom): tray, volume, date and time
BarWindow {
    id: win
    required property var modelData
    screen: modelData
    atTop: false

    // ── audio ──
    PwObjectTracker { objects: [Pipewire.defaultAudioSink] }
    readonly property var sink: Pipewire.defaultAudioSink
    readonly property int vol: sink?.audio ? Math.round(sink.audio.volume * 100) : 0
    readonly property bool muted: sink?.audio?.muted ?? false

    SystemClock { id: clock; precision: SystemClock.Seconds }

    // ── left: logo ──
    RowLayout {
        anchors.left: parent.left
        anchors.leftMargin: 16
        anchors.verticalCenter: parent.verticalCenter
        spacing: 12

        Label {
            text: "◢◤ SYS//02"
            font.pixelSize: Theme.fontSize + 1
        }
    }

    // ── right: tray + volume + clock ──
    RowLayout {
        anchors.right: parent.right
        anchors.rightMargin: 16
        anchors.verticalCenter: parent.verticalCenter
        spacing: 8

        Row {
            spacing: 6
            Repeater {
                model: SystemTray.items
                delegate: MouseArea {
                    required property var modelData
                    width: 16; height: 16
                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                    onClicked: mouse => {
                        if (mouse.button === Qt.LeftButton) modelData.activate();
                        else modelData.secondaryActivate();
                    }
                    Image {
                        anchors.fill: parent
                        source: modelData.icon
                        sourceSize: Qt.size(32, 32)
                    }
                }
            }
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

        Chip {
            Label { text: Qt.formatDateTime(clock.date, "dd.MM.yy"); color: Theme.dim }
            Label { text: Qt.formatDateTime(clock.date, "HH:mm:ss") }
        }
    }
}
