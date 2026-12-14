pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls as Controls

Item {
    id: tile

    property var pluginApi
    property var screen
    property bool active: true
    property real s: 1
    property string density: "full"
    property real widthBudget: 0

    readonly property bool reduceMotion: pluginApi?.pluginSettings?.reduceMotion ?? false

    readonly property var codex: pluginApi?.mainInstance ?? null
    readonly property var attention: codex?.attention ?? null
    readonly property int attentionCount: codex?.pending?.length ?? 0
    readonly property string attentionKey: attention ? attention.sessionId + ":" + attention.requestedAt : ""
    readonly property string attentionLabel: {
        if (!attention)
            return "";
        const project = typeof attention.project === "string" ? attention.project : "";
        return project ? qsTr("Codex needs permission in %1").arg(project) : qsTr("Codex needs permission");
    }

    function activate(): void {
        if (attention)
            codex.openAttention();
        else
            sprite.wave();
    }

    onAttentionKeyChanged: {
        if (attentionKey)
            sprite.wave();
    }

    implicitWidth: (density === "compact" ? 96 : 116) * s
    implicitHeight: (density === "compact" ? 140 : 166) * s

    Accessible.role: Accessible.Button
    Accessible.name: qsTr("Mini Alita")
    Accessible.description: attention ? attentionLabel : qsTr("Wave to your desktop companion")
    Accessible.onPressAction: tile.activate()

    Rectangle {
        anchors.centerIn: sprite
        width: sprite.width * 1.22
        height: width
        radius: width / 2
        color: "#2be85557"
        opacity: hover.hovered ? 1 : 0.62

        Behavior on opacity {
            enabled: !tile.reduceMotion
            NumberAnimation { duration: 150 }
        }
    }

    PetSprite {
        id: sprite

        anchors.centerIn: parent
        height: Math.min(tile.height * 0.90, tile.width * 1.62)
        width: height * 64 / 130
        playing: tile.visible && tile.active
        reduceMotion: tile.reduceMotion
    }

    Rectangle {
        anchors.top: parent.top
        anchors.right: parent.right
        width: Math.max(19 * tile.s, badge.implicitWidth + 10 * tile.s)
        height: 19 * tile.s
        radius: height / 2
        color: "#ffbf69"
        visible: tile.attention !== null

        Text {
            id: badge
            anchors.centerIn: parent
            text: tile.attentionCount > 1 ? tile.attentionCount.toString() : "!"
            color: "#261708"
            font.bold: true
            font.pixelSize: 12 * tile.s
        }
    }

    Controls.ToolTip {
        id: attentionTip
        visible: hover.hovered && tile.attention !== null
        delay: 350
        text: tile.attentionLabel + "\n" + qsTr("Open Codex chat")
        contentItem: Text {
            text: attentionTip.text
            textFormat: Text.PlainText
            color: attentionTip.palette.toolTipText
        }
    }

    HoverHandler {
        id: hover
        cursorShape: tile.attention || !tile.reduceMotion ? Qt.PointingHandCursor : Qt.ArrowCursor
    }

    TapHandler {
        enabled: tile.attention !== null || !tile.reduceMotion
        acceptedButtons: Qt.LeftButton
        gesturePolicy: TapHandler.DragThreshold
        onTapped: tile.activate()
    }
}
