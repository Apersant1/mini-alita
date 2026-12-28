import "ui"
import "pet"
import "audio"
import QtQuick
import QtCore
import Quickshell
import Quickshell.Io
import Quickshell.Services.Mpris
import Quickshell.Wayland

ShellRoot {
    id: root

    property string barMode: "always"
    property int visibilityOverride: -1
    readonly property bool recentReply: status === "ready" && notices.some(entry =>
        entry.updatedAt + 30000 > (approvalService?.now ?? Date.now()))
    readonly property bool shown: visibilityOverride >= 0 ? visibilityOverride === 1
        : barMode === "always" || (barMode !== "hidden" &&
          (approvalCount > 0 || runningChats.length > 0 || recentReply ||
           (barMode === "music" && mediaPlaying)))

    function loadBarMode(): void {
        const mode = barConfig.text().trim();
        if (["agents", "music", "always", "hidden"].includes(mode) && mode !== barMode) {
            barMode = mode;
            visibilityOverride = -1;
        }
    }
    FileView {
        id: barConfig
        path: (Quickshell.env("XDG_STATE_HOME") || (Quickshell.env("HOME") + "/.local/state")) + "/ryoku/plugins/alita-control/visibility"
        watchChanges: true
        preload: true
        printErrors: false
        onLoaded: root.loadBarMode()
        onFileChanged: reload()
    }
    Timer { interval: 10000; repeat: true; running: true; onTriggered: barConfig.reload() }
    readonly property bool onRight: preferences.rightCorner
    readonly property var runningChats: (approvalService?.activity ?? []).filter(entry => entry.state === "running")
    readonly property var notices: {
        const service = approvalService;
        if (status === "approval") return service.pending;
        if (status === "ready") return service.activity.filter(entry =>
            entry.state === "ready" && !service.seenReady.includes(service.noticeKey(entry)));
        return runningChats;
    }
    readonly property int noticeCount: notices.length
    property string selectedId: ""
    readonly property var selected: notices.find(entry => entry.sessionId === selectedId) ?? notices[0] ?? null
    function cycle(direction: int): void {
        if (noticeCount < 2) return;
        const index = (notices.indexOf(selected) + direction + noticeCount) % noticeCount;
        selectedId = notices[index].sessionId;
        if (!menuOpen) {
            line = (index + 1) + " / " + noticeCount + " · " + (selected.project || summary).slice(0, 24);
            speechTimer.restart();
        }
    }

    Settings {
        id: preferences
        location: StandardPaths.writableLocation(StandardPaths.AppConfigLocation) + "/mini-alita-overlay.ini"
        property real zoom: 1
        property bool rhythm: false
        property string positions: "{}"
        property bool rightCorner: true
        property bool music: true
        property bool night: true
        property bool speech: true
        property bool quiet: false
        property string dismissed: ""
    }

    property bool menuOpen: false
    property string line: ""
    property int greetings: 0
    Timer { id: forgetGreetings; interval: 60000; onTriggered: root.greetings = 0 }
    property int hour: new Date().getHours()
    readonly property bool nighttime: preferences.night && (hour >= 23 || hour < 7)
    readonly property bool mediaPlaying: preferences.music && Mpris.players.values.some(player => player.isPlaying)
    readonly property string summary: status === "approval" ? "Жду разрешения"
        : status === "ready" ? "Ответ готов" : status === "running" ? "Работаю"
        : sprite.sleeping ? "Сплю" : sprite.listening ? "Слушаю музыку"
        : nighttime ? "Ночной режим" : greetings >= 3 ? "Рада тебя видеть ♥" : "На связи"

    Timer {
        interval: 30000
        running: root.shown
        repeat: true
        onTriggered: root.hour = new Date().getHours()
    }
    Timer { id: speechTimer; interval: 2600; onTriggered: root.line = "" }
    Timer { id: closeTimer; interval: 15000; onTriggered: root.menuOpen = false }
    onMenuOpenChanged: {
        line = "";
        if (menuOpen) closeTimer.restart();
        else closeTimer.stop();
    }
    onShownChanged: {
        hour = new Date().getHours();
        menuOpen = false;
        line = "";
    }
    onStatusChanged: {
        line = "";
        selectedId = "";
    }

    function say(text: string): void {
        if (!preferences.speech || !shown || menuOpen || nighttime || preferences.quiet)
            return;
        line = text;
        speechTimer.restart();
    }

    function rememberReady(): void {
        preferences.dismissed = approvalService.seenReady.join(",");
        preferences.sync();
    }

    function dismissReady(): void {
        if (status !== "ready")
            return;
        approvalService.seenReady = [approvalService.noticeKey(selected)].concat(approvalService.seenReady).slice(0, 32);
        rememberReady();
    }

    function toggleMotion(): void {
        preferences.quiet = !preferences.quiet;
        preferences.sync();
    }

    function switchCorner(): void {
        preferences.rightCorner = !preferences.rightCorner;
        if (typeof positioner !== "undefined") positioner.save(true);
        preferences.sync();
    }

    readonly property var approvalService: approvals.item
    readonly property var attention: approvalService?.attention ?? null
    readonly property int approvalCount: approvalService?.pending?.length ?? 0
    readonly property string status: approvalService?.status ?? (attention ? "approval" : "idle")
    readonly property string attentionKey: attention ? attention.sessionId + ":" + attention.requestedAt : ""
    readonly property string readyKey: {
        const notice = approvalService?.displayNotice;
        return status === "ready" && notice?.state === "ready" ? approvalService.noticeKey(notice) : "";
    }

    function activate(): void {
        if (selected && (status === "approval" || status === "ready" || noticeCount > 1)) {
            if (approvalService.openNotice(selected) && status === "ready")
                dismissReady();
        } else {
            sprite.wave();
            if (status === "idle") {
                greetings = Math.min(3, greetings + 1);
                if (greetings === 1) forgetGreetings.restart();
            }
            say(status === "running" ? "Работаю…" : mediaPlaying ? "Ловлю ритм ♪"
                : greetings >= 3 ? "Обнимаю ♥" : greetings === 2 ? "Я рядом!" : "Я здесь!");
        }
    }

    onAttentionKeyChanged: {
        if (attentionKey)
            sprite.wave();
    }

    onReadyKeyChanged: {
        if (readyKey)
            sprite.celebrate();
    }

    Loader {
        id: approvals
        asynchronous: true
        source: {
            const configured = Quickshell.env("XDG_DATA_HOME") ?? "";
            const base = configured.startsWith("/") ? configured : Quickshell.env("HOME") + "/.local/share";
            const path = base + "/ryoku/plugins/mini-alita/service/Main.qml";
            return "file://" + path.split("/").map(encodeURIComponent).join("/");
        }
        onLoaded: {
            if (item.seenReady !== undefined)
                item.seenReady = preferences.dismissed.split(",").filter(key => /^[A-Za-z0-9_-]{1,128}:[0-9]+$/.test(key)).slice(0, 32);
            item.pluginApi = { pluginSettings: { codexAlerts: true } };
        }
    }

    IpcHandler {
        target: "pet"

        function toggle(): void {
            root.visibilityOverride = root.shown ? 0 : 1;
        }

        function visibilityMode(): string {
            return root.barMode + " shown=" + root.shown + " status=" + root.status;
        }

        function pendingApprovals(): int {
            return root.approvalCount;
        }

        function status(): string {
            return root.status;
        }

        function count(): int {
            return root.noticeCount;
        }

        function toggleMotion(): void {
            root.toggleMotion();
        }

        function motion(): string {
            return preferences.quiet ? "quiet" : "animated";
        }

        function menu(): void {
            root.menuOpen = !root.menuOpen;
        }

        function musicStatus(): string {
            return "rhythm=" + rhythm.active + " pulseMs=" + sprite.pulseLength + " enabled=" + preferences.music + " playback=" + root.mediaPlaying
                + " notes=" + sprite.noteCount + " status=" + root.status + " dance=" + sprite.dancing;
        }

        function layout(): string {
            return positioner.output + " " + positioner.left + "," + positioner.top + " zoom=" + positioner.zoom;
        }

        function description(): string {
            return root.summary;
        }

        function preview(name: string): bool {
            return sprite.preview(name);
        }

        function mood(): string {
            return sprite.moodName;
        }

        function yawn(): void {
            sprite.yawn();
        }

        function wave(): void {
            sprite.wave();
        }
    }

    PanelWindow {
        id: widget

        visible: root.shown
        color: "transparent"
        implicitWidth: Math.ceil((root.status === "idle" ? 64 : 78) * positioner.zoom)
        implicitHeight: positioner.height
        anchors.left: true
        anchors.top: true
        margins.left: positioner.left
        margins.top: positioner.top
        exclusiveZone: -1

        WlrLayershell.namespace: "mini-alita"
        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

        Rhythm {
            id: rhythm
            enabled: preferences.rhythm && sprite.listening
            onPulse: intervalMs => sprite.pulse(intervalMs)
        }

        Placement {
            id: positioner
            settings: preferences
            output: widget.screen?.name ?? "default"
            screenWidth: widget.screen?.width ?? 1920
            screenHeight: widget.screen?.height ?? 1080
        }

        mask: Region {
            Region { width: Math.ceil(64 * positioner.zoom); height: positioner.height }
            Region {
                x: Math.floor(58 * positioner.zoom)
                width: root.status === "idle" ? 0 : Math.ceil(20 * positioner.zoom)
                height: Math.ceil(20 * positioner.zoom)
            }
        }

        Item {
            width: root.status === "idle" ? 64 : 78
            height: 130
            transformOrigin: Item.TopLeft
            scale: positioner.zoom
            opacity: positioner.dragging ? 0.28 : 1
            PetSprite {
                id: sprite

                anchors.left: parent.left
                anchors.top: parent.top
                width: 64
                height: 130
                playing: root.shown
                music: root.mediaPlaying
                night: root.nighttime
                onMoodNameChanged: {
                    if (moodName === "coffee" && root.status === "idle")
                    {
                        root.say("Кофе-пауза!");
                    }
                }
                available: root.status === "idle"
                hovered: pointer.containsMouse
                reduceMotion: preferences.quiet
                working: root.status === "running"
            }

            Rectangle {
                id: badge
                x: 58
                width: 20
                height: 20
                radius: width / 2
                color: root.status === "approval" ? "#ffbf69"
                    : root.status === "ready" ? "#95dfb7" : "#b0c9f8"
                visible: root.status !== "idle"

                Text {
                    anchors.centerIn: parent
                    text: root.noticeCount > 1 ? root.noticeCount.toString()
                        : root.status === "approval" ? "!"
                        : root.status === "ready" ? "✓" : "•"
                    color: "#1d2027"
                    font.bold: true
                    font.pixelSize: 12
                }
            }

        }

        MouseArea {
            id: pointer
            hoverEnabled: true
            anchors.fill: parent
            cursorShape: root.status === "approval" || root.status === "ready"
                ? Qt.PointingHandCursor : Qt.ArrowCursor
            acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton

            Accessible.role: Accessible.Button
            Accessible.name: root.status === "approval" ? qsTr("Codex needs permission")
                : root.status === "ready" ? qsTr("Codex reply ready")
                : root.status === "running" ? qsTr("Codex is working") : qsTr("Mini Alita")
            Accessible.onPressAction: root.activate()

            property point origin
            property bool moved: false
            onPressed: mouse => {
                moved = false;
                origin = Qt.point(mouse.x, mouse.y);
            }
            onPositionChanged: mouse => {
                if (!(pressedButtons & Qt.LeftButton)) return;
                positioner.move(mouse.x - origin.x, mouse.y - origin.y);
                if (positioner.dragging) {
                    moved = true;
                    root.menuOpen = false;
                }
            }
            onReleased: mouse => {
                if (positioner.dragging) positioner.save(false);
            }
            onCanceled: positioner.dragging = false
            onWheel: wheel => {
                if (!(wheel.modifiers & Qt.ControlModifier)) {
                    if (root.noticeCount > 1 && wheel.angleDelta.y)
                        root.cycle(wheel.angleDelta.y < 0 ? 1 : -1);
                    else
                        wheel.accepted = false;
                    return;
                }
                preferences.zoom = Math.max(0.75, Math.min(1.5, positioner.zoom + Math.sign(wheel.angleDelta.y) * 0.125));
                preferences.sync();
            }
            pressAndHoldInterval: 550
            onPressAndHold: mouse => {
                if (mouse.button === Qt.RightButton)
                    root.menuOpen = !root.menuOpen;
                else
                    mouse.accepted = false;
            }
            onClicked: mouse => {
                if (moved) return;
                if (mouse.wasHeld && mouse.button === Qt.RightButton)
                    return;
                if (mouse.button === Qt.RightButton && (mouse.modifiers & Qt.ShiftModifier))
                    root.toggleMotion();
                else if (mouse.button === Qt.RightButton)
                    root.switchCorner()
                else if (mouse.button === Qt.MiddleButton)
                    root.dismissReady();
                else
                    root.activate();
            }
        }
    }

    PanelWindow {
        visible: root.shown && (root.menuOpen || root.line.length > 0)
        screen: widget.screen
        anchors.top: true
        anchors.left: true
        margins.left: positioner.limit(positioner.left + 32 * positioner.zoom - implicitWidth / 2, positioner.screenWidth - implicitWidth)
        margins.top: positioner.limit(positioner.top >= implicitHeight + 8
            ? positioner.top - implicitHeight - 8 : positioner.top + positioner.height + 8, positioner.screenHeight - implicitHeight)
        implicitWidth: root.menuOpen ? card.implicitWidth : bubble.implicitWidth + 32
        implicitHeight: root.menuOpen ? card.implicitHeight : 36
        color: "transparent"
        exclusiveZone: -1
        WlrLayershell.namespace: "alita-controls"
        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
        mask: Region { width: root.menuOpen ? card.width : 0; height: root.menuOpen ? card.height : 0 }

        ControlCard {
            id: card
            visible: root.menuOpen
            width: root.menuOpen ? implicitWidth : 0
            height: root.menuOpen ? implicitHeight : 0
            settings: preferences
            runningCount: root.runningChats.length
            onResetRequested: positioner.save(true)
            onPreviewRequested: name => sprite.preview(name, true)
            summary: root.summary + (sprite.listening && root.status !== "idle" ? "  ♪" : "")
            onCloseRequested: root.menuOpen = false
            onTouched: closeTimer.restart()
        }
        Rectangle {
            visible: !root.menuOpen
            anchors.fill: parent
            radius: 16
            color: "#f2191922"
            border.color: "#67444b"
            Text {
                id: bubble
                anchors.centerIn: parent
                textFormat: Text.PlainText
                text: root.line
                color: "#ffdad1"
                font.pixelSize: 13
            }
        }
    }

    PanelWindow {
        visible: root.shown && positioner.dragging
        screen: widget.screen
        anchors.left: true
        anchors.top: true
        margins.left: positioner.targetX
        margins.top: positioner.targetY
        implicitWidth: Math.ceil(64 * positioner.zoom)
        implicitHeight: positioner.height
        color: "transparent"
        exclusiveZone: -1
        WlrLayershell.namespace: "alita-drag"
        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
        mask: Region {}
        Image {
            anchors.fill: parent
            source: "pet/frames/idle-0.png"
            fillMode: Image.PreserveAspectFit
            opacity: 0.8
        }
    }
}
