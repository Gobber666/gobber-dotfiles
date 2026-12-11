import QtQuick
import QtQuick.Layouts

// Dark module block with a cyan accent stripe
Rectangle {
    id: chip
    property color accent: Theme.cyan
    default property alias content: row.data
    signal clicked()
    signal rightClicked()
    signal scrolled(int dy)

    implicitWidth: row.implicitWidth + 22
    implicitHeight: 24
    color: Theme.panel
    border.color: Theme.faint
    border.width: 1

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: mouse => mouse.button === Qt.RightButton ? chip.rightClicked() : chip.clicked()
        onWheel: wheel => chip.scrolled(wheel.angleDelta.y)
    }

    Rectangle {
        width: 2
        height: parent.height
        color: chip.accent
    }

    RowLayout {
        id: row
        anchors.centerIn: parent
        anchors.horizontalCenterOffset: 1
        spacing: 7
    }
}
