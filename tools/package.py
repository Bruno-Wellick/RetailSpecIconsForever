#!/usr/bin/env python3
"""Build deterministic installable ZIPs. Run tools/check.py before packaging."""
from pathlib import Path
import hashlib
import json
import re
import zipfile
from check import toc_files

ROOT = Path(__file__).resolve().parent.parent
STAMP = (2026, 11, 30, 0, 0, 0)


def package(destination, folder, files):
    with zipfile.ZipFile(destination, "w", compression=zipfile.ZIP_DEFLATED, compresslevel=9) as archive:
        for relative, source in sorted(files):
            assert source.is_file() and not source.is_symlink() and source.stat().st_size
            name = folder + "/" + relative.as_posix()
            info = zipfile.ZipInfo(name, STAMP)
            info.compress_type = zipfile.ZIP_DEFLATED
            info.external_attr = 0o100644 << 16
            archive.writestr(info, source.read_bytes())
    with zipfile.ZipFile(destination) as archive:
        assert archive.testzip() is None
        assert {name.split("/")[0] for name in archive.namelist()} == {folder}
        assert folder + "/" + folder + ".toc" in archive.namelist()
    return hashlib.sha256(destination.read_bytes()).hexdigest()


def main():
    toc_files(ROOT / "RetailSpecIconsForever.toc")
    version = re.search(r"^## Version: ([0-9]+\.[0-9]+\.[0-9]+)$", (ROOT / "RetailSpecIconsForever.toc").read_text(), re.MULTILINE).group(1)
    example = ROOT / "examples/RSIF_BGExample"
    toc_files(example / "RSIF_BGExample.toc")
    destination = ROOT / "dist"
    destination.mkdir(exist_ok=True)
    release_names = {"Core", "Data", "Integrations", "UI", "docs", "examples", "tests", "tools"}
    files = []
    for source in ROOT.rglob("*"):
        relative = source.relative_to(ROOT)
        if not source.is_file() or "__pycache__" in relative.parts:
            continue
        if relative.parts[0] in release_names or relative.as_posix() in {"RetailSpecIconsForever.toc", "README.md", "README.en.md", "LICENSE"}:
            files.append((relative, source))
    changelog = ROOT / "distribution/changelog.md"
    if changelog.is_file():
        files.append((Path("CHANGELOG.md"), changelog))
    checksums = []
    main_filename = "RetailSpecIconsForever-" + version + "-forever.zip"
    for name, folder, contents in (
        (main_filename, "RetailSpecIconsForever", files),
        ("RSIF_BGExample-" + version + ".zip", "RSIF_BGExample", [(p.relative_to(example), p) for p in example.rglob("*") if p.is_file()]),
    ):
        digest = package(destination / name, folder, contents)
        checksums.append(digest + "  " + name)
        print(name + ": " + str((destination / name).stat().st_size) + " bytes; root=" + folder)
    release = {"releases": [{"name": "RetailSpecIconsForever", "version": version,
        "filename": main_filename, "nolib": False,
        "metadata": [{"flavor": "forever", "interface": 16001}]}]}
    release_file = destination / "release.json"
    release_file.write_text(json.dumps(release, indent=2) + "\n", encoding="utf-8")
    checksums.append(hashlib.sha256(release_file.read_bytes()).hexdigest() + "  release.json")
    print("release.json: Forever metadata for WowUp/GitHub release")
    (destination / "SHA256SUMS").write_text("\n".join(checksums) + "\n", encoding="ascii")


if __name__ == "__main__":
    main()
