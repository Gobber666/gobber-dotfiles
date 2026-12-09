import QtQuick

// Segmented LED-style meter, 0-100
Row {
    id: meter
    property int value: 0
    property int cells: 8
    spacing: 2

    Repeater {
        model: meter.cells
        delegate: Rectangle {
            required property int index
            readonly property bool lit: meter.value > (index / meter.cells) * 100
            width: 4
            height: 10
            color: !lit ? Theme.faint
                 : meter.value > 85 ? Theme.alert
                 : Theme.cyan
        }
    }
}
