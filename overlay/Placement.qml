import QtQuick

QtObject {
    id: layout
    required property var settings
    required property int screenWidth
    required property int screenHeight
    required property string output
    readonly property real zoom: Math.min(1.5, Math.max(0.75, settings.zoom))
    readonly property int width: Math.ceil(78 * zoom)
    readonly property int height: Math.ceil(130 * zoom)
    readonly property int maxX: Math.max(0, screenWidth - width)
    readonly property int maxY: Math.max(0, screenHeight - height)
    readonly property var saved: {
        try {
            const entry = JSON.parse(settings.positions)[output];
            if (Array.isArray(entry) && entry.length === 2 && entry.every(Number.isFinite))
                return entry;
        } catch (e) {}
        return null;
    }
    function limit(value: real, max: int): int {
        return Math.max(0, Math.min(max, Math.round(value)));
    }
    readonly property int left: limit(saved ? saved[0] * maxX : settings.rightCorner ? maxX - 10 : 24, maxX)
    readonly property int top: limit(saved ? saved[1] * maxY : maxY - 24, maxY)
    property bool dragging: false
    property int targetX: 0
    property int targetY: 0
    function move(dx: real, dy: real): void {
        if (!dragging && Math.hypot(dx, dy) < 6) return;
        targetX = limit(left + dx, maxX);
        targetY = limit(top + dy, maxY);
        dragging = true;
    }
    function save(reset: bool): void {
        let map = {};
        try { map = JSON.parse(settings.positions); } catch (e) {}
        if (!map || Array.isArray(map) || typeof map !== "object") map = {};
        if (reset) delete map[output];
        else map[output] = [targetX / Math.max(1, maxX), targetY / Math.max(1, maxY)];
        settings.positions = JSON.stringify(map);
        settings.sync();
        dragging = false;
    }
}
