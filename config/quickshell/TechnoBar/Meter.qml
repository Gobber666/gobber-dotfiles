import QtQuick

// Slanted segmented LED-style meter, 0-100
Row {
    id: meter
    property int value: 0
    property int cells: 8
    property real slant: 0.45        // 0 = upright, higher = more lean
    spacing: 3
    rightPadding: Math.round(10 * slant)   // room for the lean

    Repeater {
        model: meter.cells
        delegate: Rectangle {
            required property int index
            readonly property bool lit: meter.value > (index / meter.cells) * 100
            width: 4
            height: 10
            antialiasing: true
            color: !lit ? Theme.faint
                 : meter.value > 85 ? Theme.alert
                 : Theme.cyan

            // shear x by -slant*y, shifted so the bottom edge stays put: leans like "/"
            transform: Matrix4x4 {
                matrix: Qt.matrix4x4(1, -meter.slant, 0, meter.slant * 10,
                                     0, 1, 0, 0,
                                     0, 0, 1, 0,
                                     0, 0, 0, 1)
            }
        }
    }
}
