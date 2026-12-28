pragma ComponentBehavior: Bound
import QtQuick
Item {
    id: panel
    property var pluginApi
    property string density: "full"
    property real s: 1
    property real widthBudget: 286
    property bool active: false
    readonly property string mode: pluginApi?.pluginSettings?.visibility ?? "agents"
    implicitWidth: widthBudget
    implicitHeight: 248*s
    Rectangle {
        anchors.fill: parent
        radius: 16*panel.s
        color: "#191923"
    }
    Text {
        x: 18*panel.s; y: 13*panel.s
        text: "Мини-Алита"
        font.bold: true; font.pixelSize: 16*panel.s; color: "#fff2ec"
    }
    Column {
        x: 9*panel.s; y: 43*panel.s
        spacing: 3*panel.s
        Repeater {
            model: [
                ["agents","Только с агентами","Ещё 30 секунд после ответа","#8fbcff"],
                ["music","Агенты и музыка","Также во время воспроизведения","#dfa7ff"],
                ["always","Всегда","На всех рабочих столах","#83e3b2"],
                ["hidden","Скрыть","Вернуть можно с панели","#928b9b"]
            ]
            delegate: Rectangle {
                id: row
                required property var modelData
                readonly property bool chosen: panel.mode === modelData[0]
                width: panel.width - 18*panel.s; height: 46*panel.s; radius: 10*panel.s
                color: chosen ? "#353447" : hit.containsMouse ? "#292936" : "transparent"
                Rectangle {
                    x: 10*panel.s; anchors.verticalCenter: parent.verticalCenter
                    width: 9*panel.s; height: width; radius: width/2; color: row.modelData[3]
                }
                Column {
                    x: 29*panel.s; anchors.verticalCenter: parent.verticalCenter
                    Text { text: row.modelData[1]; color: "#fff2ec"; font.pixelSize: 13*panel.s; font.bold: row.chosen }
                    Text { text: row.modelData[2]; color: "#bcbacd"; font.pixelSize: 11*panel.s }
                }
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    x: parent.width - 25*panel.s; text: "✓"; visible: row.chosen; color: row.modelData[3]
                }
                MouseArea {
                    id: hit
                    anchors.fill: parent; hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    Accessible.role: Accessible.RadioButton
                    Accessible.checked: row.chosen
                    Accessible.name: row.modelData[1]
                    Accessible.onPressAction: choose()
                    function choose(): void { panel.pluginApi?.saveSetting("visibility", row.modelData[0]); }
                    onClicked: choose()
                }
            }
        }
    }
}
