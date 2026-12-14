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
    readonly property var pending: alertsEnabled ? readPending(statusFile.text(), now) : []
    readonly property var attention: pending[0] ?? null
    property double now: Date.now()

    function readPending(text: string, timestamp: double): var {
        try {
            const entries = JSON.parse(text).pending;
            if (Array.isArray(entries)) {
                return entries.slice(0, 32).filter(entry => entry
                    && typeof entry.sessionId === "string"
                    && entry.sessionId.length > 0 && entry.sessionId.length <= 128
                    && !/[^A-Za-z0-9_-]/.test(entry.sessionId)
                    && typeof entry.expiresAt === "number"
                    && entry.expiresAt * 1000 > timestamp);
            }
        } catch (error) {
            // The optional integration may have no state file yet.
        }
        return [];
    }

    function openAttention(): bool {
        const notice = attention;
        if (!notice)
            return false;
        return Qt.openUrlExternally("codex://threads/" + notice.sessionId);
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
