# Overlay checks

Run from the repository root with Qt 6, Quickshell and Python 3 installed.

```sh
QT_QPA_PLATFORM=offscreen QT_QUICK_BACKEND=software /usr/lib/qt6/bin/qmltestrunner -input tests
python3 tests/test-rhythm.py
python3 tests/test-overlay-memory.py
```

The audio test uses a synthetic source. The chat test starts a temporary
Quickshell instance and writes its own state under a temporary directory.
