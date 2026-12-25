# -*- coding: utf-8 -*-
"""Run:  python tests/local_log_location.py

Where Claude Desktop keeps plan-usage-history.json (Windows):
  1) no log anywhere -> the classic %APPDATA%\\Claude path, and the empty-state text,
  2) a log only in the private folder of the Claude package (fresh MSIX install) is found,
  3) with a log in both places the one written last is read - and the reader follows when that changes,
  4) a path set by the user wins over both,
  5) a new Claude package name is recognised, other packages with "Claude" in their name are not."""
import json, os, sys, tempfile, time

sys.path.insert(0, os.path.abspath(os.path.join(os.path.dirname(__file__), "..")))
root = tempfile.mkdtemp(prefix="um_loc_")
os.environ["APPDATA"] = os.path.join(root, "Roaming")          # never touch the real folders
os.environ["LOCALAPPDATA"] = os.path.join(root, "Local")
os.makedirs(os.environ["APPDATA"]); os.makedirs(os.path.join(os.environ["LOCALAPPDATA"], "Packages"))

from claude_usage import datasource, i18n

i18n.set_language("en")
WIN = sys.platform.startswith("win")
NOW = int(time.time() * 1000)


def write(path, fh, age_s=0):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w", encoding="utf-8") as f:
        json.dump({"version": 2, "samples": [{"t": NOW - 60_000, "org": "o", "u": {"fh": fh, "sd": 10}}]}, f)
    t = time.time() - age_s
    os.utime(path, (t, t))


def fresh():
    datasource._candidates = (0.0, [])      # drop the one-minute cache of the places


classic = os.path.join(os.environ["APPDATA"], "Claude", "plan-usage-history.json")
packaged = os.path.join(os.environ["LOCALAPPDATA"], "Packages", "Claude_pzs8sxrjxfjjc", "LocalCache", "Roaming", "Claude",
                        "plan-usage-history.json")

# ---------------------------------------------------------------- 1) nothing anywhere
assert datasource.default_data_path() == classic
r = datasource.UsageReader("")
m = r.read()
assert not m.ok and "Claude Desktop" in m.error and len(m.error.split("\n")) == 4, m.error
print("1) no log: classic path, empty-state text of 4 lines: ok")

if WIN:
    # ------------------------------------------------------------ 2) only the package's private copy
    write(packaged, 33)
    m = r.read()
    assert m.ok and round(m.five_hour.value) == 33, (m.ok, m.error)
    assert datasource.default_data_path() == packaged
    print("2) log only in the Claude package's folder: found: ok")

    # ------------------------------------------------------------ 3) both: the one written last
    write(classic, 55, age_s=3600)
    assert datasource.default_data_path() == packaged and round(r.read().five_hour.value) == 33
    write(classic, 66)
    os.utime(packaged, (time.time() - 7200,) * 2)
    assert datasource.default_data_path() == classic and round(r.read().five_hour.value) == 66
    print("3) log in both places: the fresher one is read, and followed when it changes: ok")

    # ------------------------------------------------------------ 4) the user's own path
    own = os.path.join(root, "own.json")
    write(own, 77, age_s=86400)
    r.path = own
    assert round(r.read().five_hour.value) == 77
    r.path = ""
    assert round(r.read().five_hour.value) == 66
    print("4) a path set in Settings wins; cleared, the automatic search is back: ok")

    # ------------------------------------------------------------ 5) package names
    pk = os.path.join(os.environ["LOCALAPPDATA"], "Packages")
    for name in ("AnthropicPBC.ClaudeNext_abc123", "Vendor.UsageMonitorforClaudeAI_xyz", "Microsoft.Something_8wekyb"):
        os.makedirs(os.path.join(pk, name))
    fresh()
    fams = {p.split(os.sep)[-5] for p in datasource.data_path_candidates()[1:]}
    assert "AnthropicPBC.ClaudeNext_abc123" in fams and "AnthropicPBC.Claude_fnn82j28hfe8t" in fams, fams
    assert "Vendor.UsageMonitorforClaudeAI_xyz" not in fams and "Microsoft.Something_8wekyb" not in fams, fams
    print("5) a new Claude package is recognised, unrelated packages are not: ok")
else:
    assert datasource.data_path_candidates() == [classic]
    print("2-5) not Windows: only the classic place is used: ok")
print("all ok")
