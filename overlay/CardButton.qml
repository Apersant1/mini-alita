import QtQuick

Rectangle {
    id: action
    required property string label
    property string description: label
    property int fontSize: 13
    signal activated()
    height: 32
    radius: 10
    color: hit.pressed ? "#674248" : hit.containsMouse ? "#493843" : "#302e3c"
    opacity: enabled ? 1 : 0.45
    Text {
        anchors.centerIn: parent
        text: action.label
        font.pixelSize: action.fontSize
        color: "#fff2ec"
    }
    MouseArea {
        id: hit
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        Accessible.role: Accessible.Button
        Accessible.name: action.description
        Accessible.onPressAction: if (action.enabled) action.activated()
        onClicked: action.activated()
    }
}
