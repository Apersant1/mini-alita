import os, json, shutil, subprocess as sp, tempfile, time
from pathlib import Path

with tempfile.TemporaryDirectory() as tmp:
    base = Path(tmp)
    env = dict(os.environ, XDG_CONFIG_HOME=tmp, XDG_STATE_HOME=tmp, XDG_DATA_HOME=tmp,
               XDG_RUNTIME_DIR=tmp, QT_QPA_PLATFORM="offscreen")
    plugin = base / "ryoku/plugins/mini-alita"
    shutil.copytree("service", plugin / "service")
    shutil.copytree("overlay", base / "overlay")
    path = base / "overlay/shell.qml"
    path.write_text(path.read_text().split("    PanelWindow {")[0].replace('target: "pet"', '''target: "pet"
        function dismiss(): void { root.dismissReady(); }
        function nextChat(): void { root.cycle(1); }
        function currentChat(): string { return root.selected?.sessionId ?? ""; }
        function flip(): void { root.switchCorner(); }
        function corner(): bool { return root.onRight; }''') + "    QtObject { id: sprite\n function celebrate() {}\n function wave() {} }\n}")
    def qs(command,*args):
        return sp.check_output(["qs",command,"--path",path,*args],env=env,text=True,timeout=6).strip()
    def call(method):
        return qs("ipc","call","pet",method)
    def expect(method,value):
        for i in range(50):
            result=call(method)
            if result==value: return
            time.sleep(.1)
        raise AssertionError((method,result,value))
    def event(session,name,turn="a"):
        sp.run(["bin/mini-alita-codex-hook"],env=env,check=True,
               input=json.dumps(dict(session_id=session,hook_event_name=name,turn_id=turn,
                                     last_assistant_message="ok")),text=True)
    for sid in ("one","two"):
        event(sid,"UserPromptSubmit")
        event(sid,"Stop")
    for run in range(2):
        qs("--daemonize")
        try:
            expect("status","ready")
            expect("count",str(2-run))
            expect("corner",("true","false")[run])
            if not run:
                expect("currentChat","two")
                call("nextChat")
                expect("currentChat","one")
                call("flip")
                call("dismiss")
                expect("count","1")
            else:
                expect("currentChat","two")
                event("three","PermissionRequest")
                expect("status","approval")
                call("dismiss")
                expect("status","approval")
                event("three","SessionEnd")
                expect("status","ready")
                call("dismiss")
                expect("status","idle")
                event("two","UserPromptSubmit","b")
                expect("status","running")
                event("two","Stop","b")
                expect("status","ready")
        finally:
            qs("kill")
            time.sleep(.35)
    print("Overlay memory and priority OK")
