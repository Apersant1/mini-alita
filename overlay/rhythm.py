"""Convert PipeWire output-monitor audio to beat periods. No samples leave this process."""
import array
import os
import select
import signal
import statistics
import subprocess
from collections import deque

# WirePlumber's stream.capture.sink selects an Audio/Sink, not an Audio/Source.
COMMAND = [
    "pw-record", "--raw", "--format=s16", "--rate=8000", "--channels=1",
    "--latency=30ms", "--properties",
    "{ stream.capture.sink = true node.name = mini-alita-rhythm "
    "media.name = Mini-Alita-Rhythm node.passive = true }", "-"
]
FRAME_MS = 20
FRAME_BYTES = 160 * 2


class BassDetector:
    def __init__(self):
        self.low = self.sub = self.average = self.previous = 0.0
        self.time = 0
        self.last = None
        self.intervals = deque(maxlen=5)

    def push(self, frame):
        """Detect rising bass energy at ~35–170 Hz and reject very short repeats."""
        self.time += FRAME_MS
        low, sub, total = self.low, self.sub, 0.0
        for sample in array.array("h", frame):
            low += .123 * (sample - low)
            sub += .027 * (low - sub)
            total += (low - sub) ** 2
        self.low, self.sub = low, sub
        energy = total / 160
        onset = energy > max(18**2, 1.85 * self.average, 1.22 * self.previous)
        self.previous = energy
        self.average += .07 * (energy - self.average)
        if not onset:
            return None
        gap = self.time - self.last if self.last is not None else 0
        if self.last is not None and gap < 300:
            return None
        self.last = self.time
        if not gap or gap > 1000:
            self.intervals.clear()
            return None
        self.intervals.append(gap)
        return round(statistics.median(self.intervals))


def main():
    parent = os.getppid()
    detector = BassDetector()
    signal.signal(signal.SIGTERM, exit_cleanly)
    with subprocess.Popen(COMMAND, stdout=subprocess.PIPE, stdin=subprocess.DEVNULL,
                          bufsize=0) as source:
        try:
            frame = bytearray()
            while os.getppid() == parent:
                if not select.select([source.stdout], [], [], 1.0)[0]:
                    continue
                chunk = source.stdout.read(FRAME_BYTES - len(frame))
                if not chunk:
                    break
                frame.extend(chunk)
                if len(frame) == FRAME_BYTES:
                    interval = detector.push(frame)
                    frame.clear()
                    if detector.time % 1000 == FRAME_MS:
                        print(0, flush=True)
                    if interval:
                        print(interval, flush=True)
        finally:
            source.terminate()
            try:
                source.wait(timeout=1)
            except subprocess.TimeoutExpired:
                source.kill()


def exit_cleanly(*_):
    raise SystemExit(0)


if __name__ == "__main__":
    try:
        main()
    except (OSError, KeyboardInterrupt):
        raise SystemExit(1)
