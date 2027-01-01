"""Archive integrity and simulated file deployment, without using the game or FMM."""
from contextlib import closing, redirect_stdout
from dataclasses import replace
from hashlib import sha256
from io import StringIO
from pathlib import Path
import sqlite3
import stat
import tempfile
import unittest
import warnings
from zipfile import ZIP_DEFLATED, ZipFile, ZipInfo

from tools import build_fmm_zips as build
from tools import search_dump as sd
from tools.check_lua import DEFAULT_LUAC

if __package__:
    from .test_bundle_session import LUA, run_session
else:
    from test_bundle_session import LUA, run_session


class PackageTests(unittest.TestCase):
    def test_metadata_contract(self):
        for name in build.NAMES:
            raw = (build.MODS/name/"modinfo.ini").read_bytes()
            meta = build.metadata(raw, name)
            self.assertEqual(meta["author"], "MHWilds Mod Project")
            self.assertEqual(meta["version"], "0.1.3")
            for bad in (raw + b"\nname=duplicate", raw.replace(b"author=", b"x=", 1),
                        raw.replace(b"version=", b"version=bad", 1), b"", b"nameless",
                        raw.replace(b"RE Framework", b"wrong"), raw.replace(name.encode(), b"other")):
                with self.subTest(mod=name, bad=bad[:25]), self.assertRaises(ValueError):
                    build.metadata(bad, name)

    def test_casefold_and_windows_separator_collision(self):
        one = build.Package("a", "0.1.0", {"modinfo.ini": b"a", "reframework/autorun/Test.lua": b""})
        two = build.Package("b", "0.1.0", {"modinfo.ini": b"b", "ReFramework\\Autorun\\test.LUA": b""})
        with self.assertRaises(ValueError):
            build.check_conflicts([one, two])
        build.check_conflicts([one, replace(two, files={"modinfo.ini": b"b", "different": b""})])

    def test_rejects_bad_paths_missing_duplicates_symlinks_and_mismatched_source(self):
        name = build.NAMES[0]
        keys = build.members(name)
        files = {k: b"ok" for k in keys}
        files[keys[0]] = (build.MODS/name/"modinfo.ini").read_bytes()
        files[keys[1]] = b"return 1"
        pkg = build.Package(name, build.metadata(files[keys[0]], name)["version"], files)
        with tempfile.TemporaryDirectory() as tmp, warnings.catch_warnings():
            warnings.simplefilter("ignore", UserWarning)
            target = Path(tmp)/pkg.filename
            build.write_archive(pkg, target)
            build.verify_archive(pkg, target)
            for bad in ("missing", "extra", "outer", "duplicate", "traversal", "symlink", "modified", "stored"):
                with self.subTest(bad=bad):
                    with ZipFile(target, "w") as z:
                        for k, content in files.items():
                            if bad=="missing" and k==keys[0]:
                                continue
                            zi = ZipInfo(("nested/" if bad=="outer" else "") + k)
                            if bad!="stored":
                                zi.compress_type=ZIP_DEFLATED
                            if bad=="symlink":
                                zi.external_attr=(stat.S_IFLNK | 0o777) << 16
                            z.writestr(zi, b"return 0" if bad=="modified" and k==keys[1] else content)
                        if bad=="extra":
                            z.writestr("reframework/data/user.json", b"{}")
                        if bad=="duplicate":
                            z.writestr(keys[0], files[keys[0]])
                        if bad=="traversal":
                            z.writestr("../user.ini", b"!")
                    with self.assertRaises(ValueError):
                        build.verify_archive(pkg, target)

    @unittest.skipUnless(DEFAULT_LUAC.exists(), "需要项目内 Lua 语法检查器")
    def test_archive_syntax_from_raw_bytes(self):
        name = build.NAMES[0]
        data = build.load_package(name)
        files = {key: value if i==0 else b"x" for i, (key, value) in enumerate(data.files.items())}
        files[build.members(name)[1]] = b"local x = ("
        invalid = replace(data, files=files)
        with tempfile.TemporaryDirectory() as tmp:
            path = Path(tmp)/data.filename
            build.write_archive(invalid, path)
            with self.assertRaises(ValueError):
                build.verify_archive(invalid, path)


@unittest.skipUnless(DEFAULT_LUAC.exists(), "需要项目内 Lua 语法检查器")
class DeploymentTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        tmp = tempfile.TemporaryDirectory(dir=build.ROOT/".local", prefix="fmm-test-")
        cls.addClassCleanup(tmp.cleanup)
        cls.out = Path(tmp.name)
        with redirect_stdout(StringIO()):
            cls.digests = build.process(dist=cls.out)

    def test_rebuild_is_deterministic_and_verify_only_is_read_only(self):
        before = {p.name:p.stat().st_mtime_ns for p in self.out.glob("*.zip")}
        with redirect_stdout(StringIO()):
            self.assertEqual(build.process(True,dist=self.out), self.digests)
            self.assertEqual(before, {p.name:p.stat().st_mtime_ns for p in self.out.glob("*.zip")})
            self.assertEqual(build.process(dist=self.out/"repeat"), self.digests)
        self.assertEqual(set(before), {name+".zip" for name in build.NAMES})

    def test_each_zip_independent_upgrade_preserves_other_payloads_and_configs(self):
        files, manifests, hashes = {}, {}, {}
        for name in build.NAMES:
            path = self.out/(name+".zip")
            self.assertEqual(sha256(path.read_bytes()).hexdigest(), self.digests[path.name])
            with ZipFile(path) as z:
                self.assertIsNone(z.testzip())
                self.assertEqual(set(z.namelist()), set(build.members(name)))
                self.assertEqual({s.partition("/")[0] for s in z.namelist()}, {"modinfo.ini","reframework"})
                manifests[name] = {k:z.read(k) for k in z.namelist() if k.startswith("reframework/")}
            self.assertEqual(len(manifests[name]), 3)
            hashes.update({k:sha256(v).hexdigest() for k,v in manifests[name].items()})
        self.assertEqual(len(hashes), 12)
        configs = {"reframework/data/"+name+".json": ('{"mine":"'+name+'"}').encode() for name in build.NAMES}
        files.update(configs)
        files["reframework/autorun/other.lua"] = b"-- user file"
        baseline = files.copy()
        for name in build.NAMES:
            self.assertFalse(files.keys() & manifests[name].keys())
            files.update(manifests[name])
        complete = files.copy()
        for name in build.NAMES:
            # Model replacing an older script, then disabling, removing, and reinstalling one package.
            script = build.members(name)[1]
            files[script] = b"-- prior version"
            files.update(manifests[name])
            self.assertEqual(files, complete)
            for key in manifests[name]:
                del files[key]
            self.assertEqual(len(files), len(baseline)+9)
            for key, value in files.items():
                if key in baseline:
                    self.assertEqual(value, baseline[key])
                else:
                    self.assertEqual(sha256(value).hexdigest(),hashes[key])
            files.update(manifests[name])
        for key in hashes:
            del files[key]
        self.assertEqual(files, baseline)

    @unittest.skipUnless(sd.INDEX.exists() and sd.DUMP.exists() and LUA.exists(), "需要索引和 Lua")
    def test_boot_the_actual_archive_scripts_together(self):
        paths = []
        for name in build.NAMES:
            member = build.members(name)[1]
            with ZipFile(self.out/(name+".zip")) as z:
                path = self.out/"runtime"/member
                path.parent.mkdir(parents=True,exist_ok=True)
                path.write_bytes(z.read(member))
                paths.append(path)
        with closing(sqlite3.connect(sd.INDEX.as_uri()+"?mode=ro",uri=True)) as db:
            sd.verify(db,sd.DUMP)
            self.assertEqual(len(run_session(db,paths)),42)
