"""Test isolated and concurrent startup using real signatures in a shared Lua VM."""
from contextlib import closing
from pathlib import Path
import sqlite3
import subprocess
import unittest

from tools import build_fmm_zips as fmm
from tools import search_dump as sd
from tools.check_lua import DEFAULT_LUAC
from tools.report_symbols import address_counts, address

if __package__:
    from . import test_armor, test_hp_probe, test_meal, test_vfx
else:
    import test_armor, test_hp_probe, test_meal, test_vfx

LUA = DEFAULT_LUAC.with_name("lua.exe")
RUNNER = Path(__file__).with_name("bundle_session.lua")


def catalog(db):
    """The per-mod tests determine the owner set. Get all aliases for each owner anew."""
    names = set()
    for helper in (test_armor.declarations, test_hp_probe.fixture, test_meal.fixture, test_vfx.fixture):
        for row in helper(db).splitlines():
            if row.startswith("T\t"):
                names.add(row.split("\t")[1])
    for owner in sorted(names):
        for row in sd.search(db, owner=owner, limit=0):
            d = row["details"]
            flags = set(d.get("flags", "").split(" | "))
            name = row["name"]
            if row["section"] == "type":
                record = ("T", owner, d.get("parent", ""))
            elif row["section"] == "fields":
                default = d.get("default")
                record = ("F", owner, name, d["type"], int("Static" in flags), int("Literal" in flags),
                          default if type(default) is int else "")
            elif row["section"] == "methods" and row["prototype"]:
                record = ("M", owner, name, row["prototype"], d["returns"]["type"],
                          int("Static" in flags), d.get("function", "0"),
                          *(p["type"] for p in d.get("params", [])))
            else:
                continue
            if any(c in str(v) for c in "\t\r\n" for v in record):
                raise ValueError(row["pointer"])
            yield "\t".join(map(str, record))


def run_session(db, paths, lookups=None):
    p = subprocess.run([LUA, "-E", RUNNER, *paths], input="\n".join(catalog(db))+"\n", cwd=sd.ROOT,
                       capture_output=True, encoding="utf-8", errors="replace", timeout=45)
    if p.returncode or "PASS sessions=26" not in p.stdout:
        raise AssertionError(p.stderr + "\n" + p.stdout[-4000:])
    bindings = []
    for line in p.stdout.splitlines():
        if lookups is not None and line.startswith("LOOKUP\t"):
            _, package, section, owner, key = line.split("\t")
            lookups.add((package, section, owner, key))
            continue
        if not line.startswith("HOOK\t"):
            continue
        _, ptr, package, owner, sig = line.split("\t")
        rows = [r for r in sd.search(db, owner=owner, name=sig.split("(")[0], section="methods", limit=0)
                if r["prototype"] == sig and address(r) == int(ptr, 16)]
        if len(rows) != 1 or not int(ptr, 16):
            raise AssertionError(f"{owner}.{sig} 入口不唯一")
        bindings.append((package, rows[0]))
    return bindings


@unittest.skipUnless(sd.INDEX.is_file() and sd.DUMP.is_file() and LUA.is_file(), "需要本地类型索引和 Lua")
class BundleSessionTests(unittest.TestCase):
    def test_probes_and_releases_are_mutually_exclusive_in_both_orders(self):
        # An already loaded counterpart must cause an early exit, even under a different filename.
        body = """
            for i = 1, 2 do
                local occupied = "__" .. arg[3] .. (i == 1 and "_probe" or "")
                local other = "__" .. arg[3] .. (i == 2 and "_probe" or "")
                local env = {rawget=rawget, pcall=pcall, log={info=function() end}}
                env._G = env
                env[occupied] = true
                local missing = {}
                setmetatable(env, {__index=function(_,k) missing[#missing+1]=k end})
                assert(loadfile(arg[i], "t", env))()
                for _, k in ipairs(missing) do assert(k == other, "touched " .. k) end
                assert(env[occupied] and not rawget(env,other))
            end
        """
        for i, name in enumerate(fmm.NAMES, 1):
            paths = [fmm.MODS / name / fmm.members(name)[1],
                     sd.ROOT / f"probes/phase{i}" / (name + ".lua")]
            with self.subTest(name=name):
                p = subprocess.run([LUA, "-E", "-", *paths, name], input=body, encoding="utf8",
                                   capture_output=True, timeout=10, cwd=sd.ROOT)
                self.assertEqual(p.returncode, 0, p.stderr)

    def test_cold_load_single_combined_toggle_reorder_and_remove_one_at_a_time(self):
        paths = [fmm.MODS / name / fmm.members(name)[1] for name in fmm.NAMES]
        with closing(sqlite3.connect(sd.INDEX.as_uri()+"?mode=ro", uri=True)) as db:
            sd.verify(db, sd.DUMP)
            bindings = run_session(db, paths)
            self.assertEqual(len(bindings), 42)
            self.assertEqual({k for k, _ in bindings}, set(fmm.NAMES))
            unique = address_counts(db, {"all": {"all": [r for _, r in bindings]}})
            self.assertEqual(len(unique), len(bindings))
            self.assertEqual([r["prototype"] for _, r in bindings if unique[address(r)] != 1], [])
