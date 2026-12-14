pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io

Item {
    id: service

    property var pluginApi
    readonly property bool alertsEnabled: pluginApi?.pluginSettings?.codexAlerts ?? false
    readonly property string stateHome: {
        const configured = Quickshell.env("XDG_STATE_HOME") ?? "";
        return configured.startsWith("/") ? configured : Quickshell.env("HOME") + "/.local/state";
    }
    readonly property var snapshot: alertsEnabled ? readStatus(statusFile.text(), now) : { pending: [], activity: [] }
    readonly property var pending: snapshot.pending
    readonly property var attention: pending[0] ?? null
    readonly property var activity: snapshot.activity
    property var seenReady: []
    readonly property var currentActivity: activity.find(entry =>
        entry.state === "ready" && !seenReady.includes(noticeKey(entry)))
        ?? activity.find(entry => entry.state === "running") ?? null
    readonly property var displayNotice: attention ?? currentActivity
    readonly property string status: attention ? "approval" : (currentActivity?.state ?? "idle")
    property double now: Date.now()

    function validSessionId(value: var): bool {
        return typeof value === "string" && value.length > 0 && value.length <= 128
            && !/[^A-Za-z0-9_-]/.test(value);
    }

    function unexpired(entries: var, timestamp: double): var {
        if (!Array.isArray(entries))
            return [];
        return entries.slice(0, 32).filter(entry => entry && validSessionId(entry.sessionId)
            && typeof entry.expiresAt === "number" && entry.expiresAt * 1000 > timestamp);
    }

    function readStatus(text: string, timestamp: double): var {
        try {
            const payload = JSON.parse(text);
            return {
                pending: unexpired(payload?.pending, timestamp),
                activity: unexpired(payload?.activity, timestamp).filter(entry =>
                    (entry.state === "ready" || entry.state === "running")
                    && typeof entry.updatedAt === "number")
            };
        } catch (error) {
            // The optional integration may have no state file yet.
            return { pending: [], activity: [] };
        }
    }

    function openNotice(notice: var): bool {
        if (!notice || !validSessionId(notice.sessionId))
            return false;
        return Qt.openUrlExternally("codex://threads/" + notice.sessionId);
    }

    function openAttention(): bool {
        return openNotice(attention);
    }

    function noticeKey(notice: var): string {
        return notice.sessionId + ":" + notice.updatedAt;
    }

    function openCurrent(): bool {
        if (status === "approval")
            return openAttention();
        const notice = currentActivity;
        if (notice?.state !== "ready" || !openNotice(notice))
            return false;
        seenReady = [noticeKey(notice)].concat(seenReady).slice(0, 32);
        return true;
    }

    FileView {
        id: statusFile
        path: service.alertsEnabled ? service.stateHome + "/ryoku/plugins/mini-alita/codex-approvals.json" : ""
        preload: true
        printErrors: false
        watchChanges: service.alertsEnabled
        onFileChanged: {
            service.now = Date.now();
            reload();
        }
    }

    onAlertsEnabledChanged: now = Date.now()

    // Atomic replacements can coalesce watch events during a burst of hooks.
    Timer {
        interval: 3000
        running: service.alertsEnabled
        repeat: true
        onTriggered: {
            service.now = Date.now();
            statusFile.reload();
        }
    }
}
