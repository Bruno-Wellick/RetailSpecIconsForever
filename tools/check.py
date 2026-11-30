#!/usr/bin/env python3
"""Run syntax, source-contract fixtures, evidence and TOC/package checks."""
from pathlib import Path
import argparse
import json
import re
import shutil
import subprocess

ROOT = Path(__file__).resolve().parent.parent


def toc_files(path):
    lines = path.read_text(encoding="utf-8").splitlines()
    names = [line.strip().replace("\\", "/") for line in lines if line.strip() and not line.lstrip().startswith("#")]
    assert names and len(names) == len(set(names)), "empty/duplicate TOC load entries"
    for name in names:
        target = (path.parent / name).resolve()
        assert target.is_relative_to(path.parent.resolve()) and target.is_file(), "missing/unsafe TOC path: " + name
        assert target.stat().st_size, "empty load file: " + name
    assert "## Interface: 16001" in lines, "wrong target interface"
    return names


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--lua", help="Lua 5.1 interpreter or LuaJIT")
    args = parser.parse_args()
    lua = args.lua or shutil.which("lua5.1") or shutil.which("luajit")
    if not lua:
        parser.error("Lua 5.1 or LuaJIT is required; pass --lua")
    version = subprocess.run([lua, "-v"], text=True, capture_output=True, check=True)
    assert "Lua 5.1" in version.stdout + version.stderr or "LuaJIT" in version.stdout + version.stderr, "use Lua 5.1 or LuaJIT"
    print((version.stdout + version.stderr).strip(), flush=True)
    load_order = toc_files(ROOT / "RetailSpecIconsForever.toc")
    assert load_order.index("Data/Equivalences.lua") < load_order.index("Core/Resolver.lua")
    assert load_order.index("Core/API.lua") < load_order.index("Core/Main.lua")
    toc_files(ROOT / "examples/RSIF_BGExample/RSIF_BGExample.toc")
    lua_files = sorted(path for path in ROOT.rglob("*.lua") if path.relative_to(ROOT).parts[0] != "dist")
    syntax = "\n".join("assert(loadfile(" + json.dumps(str(path)) + "))" for path in lua_files)
    subprocess.run([lua, "-"], input=syntax, text=True, check=True, cwd=ROOT)
    print("Syntax: %d Lua files; both TOCs and load order valid" % len(lua_files), flush=True)
    for name in ("core", "adapters", "lifecycle", "ui", "bg_example", "client_patch"):
        subprocess.run([lua, "tests/" + name + ".lua"], check=True, cwd=ROOT)
    for build in ("71139", "71140"):
        subprocess.run([lua, "tests/lifecycle.lua", build], check=True, cwd=ROOT)
    subprocess.run([shutil.which("python3"), "tests/evidence.py", "--lua", lua], check=True, cwd=ROOT)
    for path in list(ROOT.glob("*.md")) + list((ROOT / "docs").glob("*.md")):
        for target in re.findall(r"\]\(([^)]+)\)", path.read_text(encoding="utf-8")):
            if target.startswith(("https:", "http:", "#")):
                continue
            assert (path.parent / target.split("#")[0]).is_file(), "broken documentation link: " + target
    assert not list(ROOT.rglob("*.blp")) and not list(ROOT.rglob("*.db2")), "do not redistribute game assets/data files"
    print("Documentation links and redistribution boundaries valid", flush=True)


if __name__ == "__main__":
    main()
