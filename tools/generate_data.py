#!/usr/bin/env python3
"""Regenerate the Lua data file from the reviewed JSON evidence."""
import json
from pathlib import Path
import re

ROOT = Path(__file__).resolve().parent.parent
EVIDENCE = ROOT / "docs/evidence"


def lua(value, depth=0):
    if value is None:
        return "nil"
    if isinstance(value, bool):
        return "true" if value else "false"
    if isinstance(value, str):
        return json.dumps(value, ensure_ascii=False)
    if isinstance(value, (int, float)):
        return str(value)
    pad, nested = "    " * depth, "    " * (depth + 1)
    if isinstance(value, list):
        contents = "".join(nested + lua(item, depth + 1) + ",\n" for item in value)
    else:
        contents = ""
        for key, item in value.items():
            label = key if isinstance(key, str) and re.fullmatch(r"[A-Za-z_][A-Za-z0-9_]*", key) else "[" + lua(key) + "]"
            contents += nested + label + " = " + lua(item, depth + 1) + ",\n"
    return "{\n" + contents + pad + "}"


def main():
    read = lambda name: json.loads((EVIDENCE / name).read_text(encoding="utf-8"))
    audit = read("audit-manifest.json")
    data = {
        "version": audit["mappingVersion"],
        "foreverBuild": int(audit["foreverVersion"].split(".")[-1]),
        "verifiedBuilds": {int(build): True for build in audit["verifiedForeverBuilds"]},
        "retailBuild": int(audit["retailVersion"].split(".")[-1]),
        "entries": read("equivalences.json"),
        "resourceManifest": {int(key): value for key, value in read("resources.json").items()},
    }
    header = "-- Generated from reviewed docs/evidence JSON. Run: python3 tools/generate_data.py\nlocal _, NS = ...\n\nNS.Data = "
    (ROOT / "Data/Equivalences.lua").write_text(header + lua(data) + "\n", encoding="utf-8")


if __name__ == "__main__":
    main()
