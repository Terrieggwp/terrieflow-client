"""Exercise the local x64 apply helper with inert clients only. No installer or registry."""
import argparse
import ctypes
from ctypes import wintypes
import hashlib
import json
import os
from pathlib import Path
import subprocess
import tempfile
import time
import zipfile


CLIENT = """
using System;
using System.IO;
using System.Reflection;
[assembly: AssemblyVersion("VERSION")]
class Fixture {
    static int Main() {
        string root = Environment.GetEnvironmentVariable("TF_FIXTURE");
        if (String.IsNullOrEmpty(root)) return 2;
        string pid = System.Diagnostics.Process.GetCurrentProcess().Id.ToString();
        File.WriteAllText(Path.Combine(root, "started.tmp"), pid);
        File.Move(Path.Combine(root, "started.tmp"), Path.Combine(root, "launched-VERSION"));
        if (Assembly.GetExecutingAssembly().GetName().Version.ToString(3) == "1.0.1" && !File.Exists(Path.Combine(root, "crash"))) {
            File.WriteAllText(Path.Combine(root, "started-ok"), "VERSION");
        }
        return 0;
    }
}
"""


def digest(data):
    return hashlib.sha256(data).hexdigest()


def require(condition, reason):
    if not condition:
        raise RuntimeError(reason)


def wait_for_exit(marker):
    # The helper can return before the restored process exits. Wait only for our stub.
    kernel = ctypes.WinDLL("kernel32", use_last_error=True)
    kernel.OpenProcess.restype = wintypes.HANDLE
    kernel.WaitForSingleObject.argtypes = [wintypes.HANDLE, wintypes.DWORD]
    kernel.CloseHandle.argtypes = [wintypes.HANDLE]
    handle = kernel.OpenProcess(0x00100000, False, int(marker.read_text()))
    if handle:
        try:
            require(kernel.WaitForSingleObject(handle, 10000) == 0, "fixture did not exit")
        finally:
            kernel.CloseHandle(handle)


def test_update(helper):
    compiler = Path(os.environ["WINDIR"]) / "Microsoft.NET/Framework64/v4.0.30319/csc.exe"
    with tempfile.TemporaryDirectory(prefix="tf-apply-") as temp:
        root = Path(temp).resolve()
        current = root / "install/current"
        current.mkdir(parents=True)
        client = current / "TerrieFlow.exe"
        local = root / "user"
        local.mkdir()
        state = ("profiles", "preferences", "session-canary")
        for key in state:
            (local / key).write_text(key)
        env = dict(os.environ, TF_FIXTURE=str(root), LOCALAPPDATA=str(local))
        for version in ("1.0.0", "1.0.1"):
            source = root / "fixture.cs"
            source.write_text(CLIENT.replace("VERSION", version))
            subprocess.run([compiler, "/nologo", "/platform:x64", "/target:winexe",
                            "/out:" + str(root / (version + ".exe")), source], check=True)
        old = (root / "1.0.0.exe").read_bytes()
        new = (root / "1.0.1.exe").read_bytes()
        client.write_bytes(old)
        (current / "SHA256SUMS.txt").write_text(f"{digest(old)} *TerrieFlow.exe\n")
        files = {name: new for name in (
            "TerrieFlow.exe", "cores/mihomo.exe", "cores/xray.exe", "runtime/multicore-core-host.exe",
            "runtime/multicore-daemon.exe", "runtime/multicore-updater.exe")}
        for name in ("LICENSE.txt", "README.md", "THIRD_PARTY_NOTICES.md", "versions.json",
                     "licenses/Skia-BSD-3-Clause.txt", "licenses/Xray-core-MPL-2.0.txt",
                     "licenses/mihomo-GPL-3.0.txt"):
            files[name] = b"fixture"
        archive = root / "TerrieFlow-Client-windows-x64.zip"
        with zipfile.ZipFile(archive, "w") as out:
            for name, data in files.items():
                out.writestr(name, data)
            out.writestr("SHA256SUMS.txt", "".join(
                f"{digest(data)} *{name}\n" for name, data in sorted(files.items())))
        expected = digest(archive.read_bytes())
        for scenario in ("corrupt", "crash", "success"):
            for marker in root.glob("launched-*"):
                marker.unlink()
            crash = root / "crash"
            if scenario == "crash":
                crash.touch()
            else:
                crash.unlink(missing_ok=True)
            result = subprocess.run([
                helper, "--wait-pid", "4294967295", "--archive", archive, "--target", current,
                "--size", str(archive.stat().st_size), "--version", "1.0.1",
                "--sha256", "0" * 64 if scenario == "corrupt" else expected,
            ], cwd=root, env=env, timeout=100, creationflags=subprocess.CREATE_NO_WINDOW)
            if result.returncode:
                result_data = json.loads((root / "result.json").read_text())
                require(not result_data["success"], "inconsistent result")
                if scenario == "corrupt":
                    require("checksum mismatch" in result_data["message"], result_data["message"])
            ok = scenario == "success"
            require(result.returncode == (0 if ok else 1), f"{scenario}: exit {result.returncode}")
            require(client.read_bytes() == (new if ok else old), f"{scenario}: wrong client")
            marker = root / ("launched-1.0.1" if ok else "launched-1.0.0")
            for _ in range(100):
                if marker.exists():
                    break
                time.sleep(0.05)
            require(marker.exists(), f"{scenario}: missing relaunch")
            wait_for_exit(marker)
            require((root / "launched-1.0.1").exists() == (scenario != "corrupt"),
                    f"{scenario}: unexpected new client launch state")
            require(all((local / key).read_text() == key for key in state), "user data changed")
            if ok:
                require(not list(current.parent.glob(".multicore-previous-*")), "stale backup")
            print("PASS: synthetic 1.0.0 -> 1.0.1:", scenario)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("helper", type=Path)
    test_update(parser.parse_args().helper.resolve(strict=True))
