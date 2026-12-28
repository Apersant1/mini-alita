"""No device access: substitute a synthetic pw-record in an isolated runtime."""
import os
from pathlib import Path
import runpy
import shutil
import subprocess
import tempfile

root = Path(__file__).resolve().parents[1] / "overlay/audio"
lib = runpy.run_path(root / "rhythm.py")
assert "stream.capture.sink = true" in " ".join(lib["COMMAND"])
d = lib["BassDetector"]()
assert all(d.push(bytes(320)) is None for _ in range(120))
with tempfile.TemporaryDirectory() as temp:
    base = Path(temp)
    (base/"audio").mkdir()
    for f in ["Rhythm.qml", "rhythm.py"]:
        shutil.copyfile(root/f, base/"audio"/f)
    mock = base/"pw-record"
    mock.write_text("""#!/usr/bin/env python3
from array import array
import math, sys, time
assert 'stream.capture.sink = true' in ' '.join(sys.argv)
for n in range(120):
    samples = array('h', (int(8000*math.sin(2*math.pi*80*i/8000))
        if n%25 < 4 else 0 for i in range(160)))
    sys.stdout.buffer.write(samples)
sys.stdout.buffer.flush()
time.sleep(2)
""")
    mock.chmod(0o700)
    (base/"shell.qml").write_text("""import QtQuick
import Quickshell
import "audio"
ShellRoot {
    Rhythm {
        id: rhythm
        property int count: 0
        onPulse: interval => {
            if (interval === 500 && active && ++count === 4) {
                enabled = false;
                if (!active) console.info("RHYTHM-PASS")
            }
        }
    }
    Timer { interval: 100; running: true; onTriggered: if (!rhythm.active) rhythm.enabled = true }
    Timer { interval: 1300; running: true; onTriggered: Qt.quit() }
}
""")
    env = dict(os.environ, XDG_RUNTIME_DIR=temp, QT_QPA_PLATFORM="offscreen",
               PATH=temp+":"+os.environ["PATH"], PIPEWIRE_REMOTE="synthetic-only")
    result = subprocess.run(["qs", "-p", base/"shell.qml"], env=env, text=True,
                            stdout=subprocess.PIPE, stderr=subprocess.STDOUT, timeout=5)
    assert "RHYTHM-PASS" in result.stdout, result.stdout
    print("PASS: synthetic silence, 120 BPM, active state, disable")
