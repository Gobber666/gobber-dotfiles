import Quickshell
import Quickshell.Bluetooth
import Quickshell.Services.SystemTray
import QtQuick
import QtQuick.Layouts

// Second bar (screen bottom): tray, bluetooth, date and time
BarWindow {
    id: win
    required property var modelData
    screen: modelData
    atTop: false

    // ── bluetooth ──
    readonly property var bt: Bluetooth.defaultAdapter
    readonly property bool btOn: bt?.enabled ?? false
    readonly property var btDevices: bt ? bt.devices.values.filter(d => d.connected) : []

    BtPanel {
        id: btPanel
        adapter: win.bt
        parentWindow: win
    }

    SystemClock { id: clock; precision: SystemClock.Seconds }

    // ── left: logo ──
    RowLayout {
        anchors.left: parent.left
        anchors.leftMargin: 16
        anchors.verticalCenter: parent.verticalCenter
        spacing: 12

        Label {
            text: "◢◤ NODE//02"
            font.pixelSize: Theme.fontSize + 1
        }
    }

    // ── right: tray + bluetooth + clock ──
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

        Chip {
            Label { text: Qt.formatDateTime(clock.date, "dd.MM.yy"); color: Theme.dim }
            Label { text: Qt.formatDateTime(clock.date, "HH:mm:ss") }
        }
    }
}
