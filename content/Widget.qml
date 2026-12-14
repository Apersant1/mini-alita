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
    readonly property var notice: codex?.displayNotice ?? null
    readonly property string codexStatus: codex?.status ?? "idle"
    readonly property int attentionCount: codex?.pending?.length ?? 0
    readonly property bool canOpenChat: codexStatus === "approval" || codexStatus === "ready"
    readonly property string cueKey: canOpenChat && notice
        ? codexStatus + ":" + notice.sessionId + ":" + (notice.requestedAt ?? notice.updatedAt)
        : ""
    readonly property string statusLabel: {
        const project = typeof notice?.project === "string" ? notice.project : "";
        switch (codexStatus) {
        case "approval":
            return project ? qsTr("Codex needs permission in %1").arg(project) : qsTr("Codex needs permission");
        case "ready":
            return project ? qsTr("Codex response available in %1").arg(project) : qsTr("Codex response available");
        case "running":
            return project ? qsTr("Codex is working in %1").arg(project) : qsTr("Codex is working");
        default:
            return qsTr("Wave to your desktop companion");
        }
    }

    function activate(): void {
        if (canOpenChat)
            codex.openCurrent();
        else
            sprite.wave();
    }

    onCueKeyChanged: {
        if (cueKey && codexStatus === "ready")
            sprite.celebrate();
        else if (cueKey)
            sprite.wave();
    }

    implicitWidth: (density === "compact" ? 96 : 116) * s
    implicitHeight: (density === "compact" ? 140 : 166) * s

    Accessible.role: Accessible.Button
    Accessible.name: qsTr("Mini Alita")
    Accessible.description: canOpenChat ? statusLabel + ". " + qsTr("Open Codex chat") : statusLabel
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
        working: tile.codexStatus === "running"
    }

    Rectangle {
        anchors.top: parent.top
        anchors.right: parent.right
        width: Math.max(19 * tile.s, badge.implicitWidth + 10 * tile.s)
        height: 19 * tile.s
        radius: height / 2
        color: tile.codexStatus === "approval" ? "#ffbf69"
            : tile.codexStatus === "ready" ? "#9de2b5" : "#b6c7f5"
        visible: tile.codexStatus !== "idle"

        Text {
            id: badge
            anchors.centerIn: parent
            text: tile.codexStatus === "approval" ? (tile.attentionCount > 1 ? tile.attentionCount.toString() : "!")
                : tile.codexStatus === "ready" ? "✓" : "•"
            color: "#222439"
            font.bold: true
            font.pixelSize: 12 * tile.s
        }
    }

    Controls.ToolTip {
        id: attentionTip
        visible: hover.hovered && tile.codexStatus !== "idle"
        delay: 350
        text: tile.canOpenChat ? tile.statusLabel + "\n" + qsTr("Open Codex chat") : tile.statusLabel
        contentItem: Text {
            text: attentionTip.text
            textFormat: Text.PlainText
            color: attentionTip.palette.toolTipText
        }
    }

    HoverHandler {
        id: hover
        cursorShape: tile.canOpenChat || !tile.reduceMotion ? Qt.PointingHandCursor : Qt.ArrowCursor
    }

    TapHandler {
        enabled: tile.canOpenChat || !tile.reduceMotion
        acceptedButtons: Qt.LeftButton
        gesturePolicy: TapHandler.DragThreshold
        onTapped: tile.activate()
    }
}
