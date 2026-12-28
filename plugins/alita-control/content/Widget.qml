pragma ComponentBehavior: Bound
import QtQuick

Item {
    id: root

    property var pluginApi
    property var screen
    property bool active: false
    property string density: "glyph"
    property real s: 1
    property real widthBudget: 0
    property bool open: false
    property real reveal: 0
    property bool tabActive: false
    signal requestClose()

    readonly property string mode: pluginApi?.pluginSettings?.visibility ?? "agents"
    implicitWidth: 26*s
    implicitHeight: 20*s
    Item {
        anchors.centerIn: parent
        width: 23*root.s; height: 20*root.s
        clip: true
        Image {
            source: "../assets/alita.png"
            width: parent.width; height: width*2
            opacity: root.mode === "hidden" ? 0.55 : 1
        }
        Rectangle {
            anchors.right: parent.right; anchors.bottom: parent.bottom
            width: 8*root.s; height: width; radius: width/2
            border.color: "#1d1b25"
            color: ({agents:"#8fbcff",always:"#83e3b2",music:"#dfa7ff",hidden:"#928b9b"})[root.mode]
        }
    }
    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        Accessible.name: "Видимость Мини-Алиты"
        Accessible.role: Accessible.Button
        Accessible.onPressAction: root.pluginApi?.togglePanel()
        onClicked: {
            if (root.open) root.requestClose();
            else root.pluginApi?.togglePanel();
        }
    }
}
