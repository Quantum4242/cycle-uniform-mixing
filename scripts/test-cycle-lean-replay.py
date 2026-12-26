#!/usr/bin/env python3
import os
from pathlib import Path
import subprocess
import sys
import tempfile

driver = str(Path(__file__).with_name("cycle-lean-replay.py").resolve())
with tempfile.TemporaryDirectory(prefix="qmix-replay-test-") as tmp:
    work = Path(tmp)
    mock = work / "mock"
    mock.mkdir()
    lean = mock / "lean"
    checker = mock / "leanchecker"
    lean.write_text("""#!/usr/bin/env python3
import pathlib,sys
args=sys.argv[1:]
if args[0]=='--deps':
    for line in pathlib.Path(args[1]).read_text().splitlines():
        if line.startswith('import '):
            p=pathlib.Path(line.split()[1]+'.olean').resolve()
            if not p.is_file(): sys.exit(1)
            print(p)
elif args[0]=='-o':
    p=pathlib.Path(args[2])
    text=p.read_text()
    if 'FAIL_COMPILE' in text: sys.exit(1)
    pathlib.Path(args[1]).write_text(text)
else: sys.exit(2)
""")
    checker.write_text("""#!/usr/bin/env python3
import pathlib,sys
if 'FAIL_CHECK' in pathlib.Path(sys.argv[-1]+'.olean').read_text():
    sys.exit(1)
""")
    lean.chmod(0o755)
    checker.chmod(0o755)
    env = os.environ.copy()
    env["PATH"] = str(mock) + ":" + env["PATH"]
    (work / "lake-manifest.json").write_text("{}")
    manifest = work / ".qmix-replay-manifest.json"
    (work / "CyclePilotA.lean").write_text("A")
    (work / "CyclePilotB.lean").write_text("import CyclePilotA\nB")
    (work / "CyclePilotC.lean").write_text("C")
    base = ["CyclePilotA","CyclePilotB","CyclePilotC"]
    def run(mode, names, expect=None, fail=False, needle=None):
        result = subprocess.run([sys.executable,driver,"--mode",mode,
            "--lean-rev","lean", "--mathlib-rev","mathlib","--head","test",*names],
            cwd=work,env=env,text=True,capture_output=True)
        print(result.stdout.splitlines()[-1] if result.stdout else result.stderr.strip())
        if fail:
            assert result.returncode != 0 and not manifest.exists(), result
        else:
            assert result.returncode == 0 and manifest.exists(), result
            assert f"PASS: {expect} freshly compiled/replayed" in result.stdout, result
        if needle:
            assert needle in result.stdout, result
    run("full",base,3)
    run("incremental",base,0)
    (work / "CyclePilotA.lean").write_text("A2")
    run("incremental",base,2,needle="Reuse checked CyclePilotC")
    (work / "CyclePilotD.lean").write_text("import CyclePilotC\nD")
    names=base+["CyclePilotD"]
    run("incremental",names,1)
    (work / "CyclePilotB.olean").write_text("BAD")
    run("incremental",names,4,needle="object hash mismatch")
    manifest.write_text("{broken")
    run("incremental",names,4)
    (work / "CyclePilotD.lean").write_text("import CyclePilotC\nFAIL_CHECK")
    run("incremental",names,fail=True)
    (work / "CyclePilotD.lean").write_text("import CyclePilotC\nFAIL_COMPILE")
    run("incremental",names,fail=True)
    (work / "CyclePilotD.lean").write_text("import CyclePilotC\nD")
    run("incremental",["CyclePilotD", *base],fail=True)
    run("incremental",names,4)
print("10 replay entry-point scenarios PASS")
