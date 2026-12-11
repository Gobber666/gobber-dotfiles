import Quickshell
import Quickshell.Hyprland
import Quickshell.Bluetooth
import QtQuick
import QtQuick.Layouts

// Top bar: workspaces, active window, CPU / MEM / BT
BarWindow {
    id: win
    required property var modelData
    screen: modelData
    atTop: true

    // ── bluetooth ──
    readonly property var bt: Bluetooth.defaultAdapter
    readonly property bool btOn: bt?.enabled ?? false
    readonly property var btDevices: bt ? bt.devices.values.filter(d => d.connected) : []

    BtPanel {
        id: btPanel
        adapter: win.bt
        parentWindow: win
    }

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
            text: ">"
            color: Theme.dim
        }
        Label {
            width: Math.min(implicitWidth, 380)
            elide: Text.ElideRight
            text: (Hyprland.activeToplevel?.title ?? "").toUpperCase() || "IDLE"
        }
        Label {
            text: "█"
            SequentialAnimation on opacity {
                loops: Animation.Infinite
                NumberAnimation { to: 0; duration: 500 }
                NumberAnimation { to: 1; duration: 500 }
                PauseAnimation { duration: 100 }
            }
        }
    }

    // ── right: stats + bluetooth ──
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
            id: btChip
            accent: win.btOn ? Theme.cyan : Theme.dim
            onClicked: btPanel.toggle(btChip)
            onRightClicked: if (win.bt) win.bt.enabled = !win.bt.enabled
            Label { text: "BT"; color: Theme.dim }
            Label {
                Layout.maximumWidth: 110
                elide: Text.ElideRight
                text: !win.btOn ? "OFF"
                    : win.bt?.discovering ? "SCANNING"
                    : win.btDevices.length === 0 ? "ON"
                    : win.btDevices.length === 1 ? win.btDevices[0].name.toUpperCase()
                    : win.btDevices.length + " DEV"
                color: win.btOn ? Theme.cyan : Theme.dim
            }
        }
    }
}
