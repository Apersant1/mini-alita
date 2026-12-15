pragma ComponentBehavior: Bound
import QtQuick

Rectangle {
    id: card
    required property var settings
    required property string summary
    property int runningCount: 0
    signal closeRequested()
    signal touched()
    signal previewRequested(string name)
    signal resetRequested()

    implicitWidth: 296
    implicitHeight: 434
    radius: 19
    color: "#fb191923"
    border.color: "#484352"

    function save(): void {
        settings.sync();
        touched();
    }

    function resizeBy(delta: real): void {
        settings.zoom = Math.max(0.75, Math.min(1.5, (settings.zoom ?? 1) + delta));
        save();
    }


    Text {
        x: 18; y: 13
        text: "Мини-Алита"
        font.pixelSize: 17
        font.bold: true
        color: "#fff2ec"
    }
    Text {
        x: 18; y: 38; width: 222
        elide: Text.ElideRight
        text: card.summary + (card.runningCount ? "  ·  Чатов " + card.runningCount : "")
        font.pixelSize: 12
        color: "#ffab9f"
    }
    CardButton {
        x: 248; y: 15; width: 32; radius: 16
        label: "×"; description: "Закрыть"; fontSize: 20
        onActivated: card.closeRequested()
    }

    Rectangle {
        x: 12; y: 67; width: 272; height: 48; radius: 13
        color: "#252431"
        Text {
            x: 12; anchors.verticalCenter: parent.verticalCenter
            text: "Размер"
            font.pixelSize: 13
            color: "#ece9f1"
        }
        CardButton {
            x: 125; y: 8; width: 32
            label: "−"; description: "Уменьшить"; fontSize: 18
            enabled: (card.settings.zoom ?? 1) > 0.75
            onActivated: card.resizeBy(-0.125)
        }
        Text {
            x: 157; width: 74; anchors.verticalCenter: parent.verticalCenter
            horizontalAlignment: Text.AlignHCenter
            text: String((card.settings.zoom ?? 1) * 100).replace(".", ",") + " %"
            font.pixelSize: 13
            font.bold: true
            color: "#ffc4af"
        }
        CardButton {
            x: 231; y: 8; width: 32
            label: "+"; description: "Увеличить"; fontSize: 18
            enabled: (card.settings.zoom ?? 1) < 1.5
            onActivated: card.resizeBy(0.125)
        }
    }

    Column {
        x: 12; y: 121
        Repeater {
            model: [
                { label: "Реакция на музыку", key: "music" },
                { label: "Танец в ритм", key: "rhythm" },
                { label: "Реплики", key: "speech" },
                { label: "Ночной режим", key: "night" },
                { label: "Без анимаций", key: "quiet" }
            ]
            delegate: Rectangle {
                id: option
                required property var modelData
                readonly property bool checked: card.settings[modelData.key] ?? false
                readonly property bool rhythm: modelData.key === "rhythm"
                width: 272; height: rhythm ? 46 : 34; radius: 10
                color: area.containsMouse ? "#332f3d" : "transparent"
                Column {
                    anchors.verticalCenter: parent.verticalCenter
                    x: 8; spacing: 2
                    Text {
                        text: option.modelData.label
                        color: "#ece9f1"; font.pixelSize: 13
                    }
                    Text {
                        visible: option.rhythm
                        text: "Анализ звука на выходе"
                        color: "#b9b3c9"; font.pixelSize: 11
                    }
                }
                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    x: parent.width - 45; width: 37; height: 21; radius: 11
                    color: option.checked ? "#ff9d90" : "#504c59"
                    Rectangle {
                        x: option.checked ? 19 : 3
                        y: 3; width: 15; height: 15; radius: 8
                        color: option.checked ? "#351d25" : "#dfd9e7"
                    }
                }
                MouseArea {
                    id: area
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    Accessible.role: Accessible.CheckBox
                    Accessible.name: option.modelData.label + (option.rhythm ? ", анализ звука на выходе" : "")
                    Accessible.checked: option.checked
                    Accessible.onPressAction: toggle()
                    function toggle(): void {
                        card.settings[option.modelData.key] = !option.checked;
                        card.save();
                    }
                    onClicked: toggle()
                }
            }
        }
    }
    Text {
        x: 18; y: 312
        text: card.settings.quiet ? "Предпросмотр отключён" : "Попробовать анимацию"
        font.pixelSize: 12; color: "#b9b3c9"
    }
    Row {
        x: 12; y: 336; spacing: 4
        Repeater {
            model: [
                { key: "dance", label: "Танец" },
                { key: "coffee", label: "Кофе" },
                { key: "typing", label: "Печать" },
                { key: "think", label: "Мысли" }
            ]
            delegate: CardButton {
                required property var modelData
                width: 65; fontSize: 12
                enabled: !card.settings.quiet
                label: modelData.label
                onActivated: {
                    card.touched();
                    card.previewRequested(modelData.key);
                }
            }
        }
    }
    CardButton {
        x: 12; y: 386; width: 272; height: 35
        label: "Вернуть в угол"
        onActivated: {
            card.touched();
            card.resetRequested();
        }
    }
}
