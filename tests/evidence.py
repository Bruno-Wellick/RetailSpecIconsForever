#!/usr/bin/env python3
"""Validate shipped evidence and load the actual Lua data table without game APIs.

Run: python3 tests/evidence.py [--lua /path/to/lua5.1]
This validates recorded evidence consistency; it does not repeat the CASC audit.
"""
from __future__ import annotations

import argparse
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import struct
import subprocess

ROOT = Path(__file__).resolve().parent.parent
EVIDENCE = ROOT / "docs" / "evidence"


def read(name: str):
    return json.loads((EVIDENCE / name).read_text(encoding="utf-8"))


def lua_data(executable: str):
    # Serialize the real table, not a Python reimplementation or Lua-text parser.
    program = r'''
local ns = {}
assert(loadfile("Data/Equivalences.lua"))("RetailSpecIconsForever", ns)
local function quote(value)
    return '"' .. value:gsub('\\', '\\\\'):gsub('"', '\\"'):gsub('%c', function(c)
        return string.format('\\u%04x', string.byte(c))
    end) .. '"'
end
local function encode(value)
    local kind = type(value)
    if kind == 'string' then return quote(value) end
    if kind == 'number' or kind == 'boolean' then return tostring(value) end
    if kind == 'nil' then return 'null' end
    assert(kind == 'table', 'unsupported data type')
    local count, array = 0, true
    for key in pairs(value) do
        count = count + 1
        if type(key) ~= 'number' or key < 1 or key % 1 ~= 0 or key > #value then array = false end
    end
    array = array and count == #value and count > 0
    local output = {}
    if array then
        for index = 1, #value do output[index] = encode(value[index]) end
        return '[' .. table.concat(output, ',') .. ']'
    end
    for key, item in pairs(value) do output[#output + 1] = quote(tostring(key)) .. ':' .. encode(item) end
    return '{' .. table.concat(output, ',') .. '}'
end
io.write(encode(ns.Data))
'''
    result = subprocess.run(
        [executable, "-e", program], cwd=ROOT, check=True,
        text=True, encoding="utf-8", capture_output=True,
    )
    return json.loads(result.stdout)


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--lua", default=os.environ.get("LUA51") or os.environ.get("LUA"))
    args = parser.parse_args()
    executable = args.lua or shutil.which("lua5.1") or shutil.which("luajit") or shutil.which("lua")
    if not executable:
        parser.error("Lua 5.1 or LuaJIT is required to execute the actual Data table")

    entries = read("equivalences.json")
    resources = read("resources.json")
    headers = read("native-headers.json")
    skilllines = {row["id"]: row for row in read("native-skilllines.json")}
    retail = {row["id"]: row for row in read("retail-specializations.json")}
    comparison = read("retail-forever-content-comparison.json")
    manifest = read("audit-manifest.json")
    data = lua_data(executable)
    # Lua nil omits optional fields; JSON keeps explicit null for no equivalence.
    expected_entries = [{key: value for key, value in row.items() if value is not None} for row in entries]
    assert data["entries"] == expected_entries, "Lua equivalences differ from the audited JSON"
    assert data["resourceManifest"] == resources, "Lua resources differ from the audited JSON"
    assert data["version"] == "forever-contract-retail70783-v4"
    assert data["verifiedBuilds"] == {"70938": True, "71037": True, "71139": True}
    assert manifest["verifiedForeverBuilds"] == [70938, 71037, 71139]
    assert data["foreverBuild"] == 70938 and data["retailBuild"] == 70783
    assert manifest["foreverVersion"] == "1.60.1.70938"
    assert manifest["retailVersion"] == "12.1.5.70783"
    assert manifest["retailBuildKey"] == "bc493ecb2898766c0f8947a99b4b3d65"
    assert manifest["cascLibCommit"] == "6b889ec8f421cbc9baccec296c582362ab917887"
    assert manifest["cascLibLicense"] == "MIT"

    assert len(entries) == 27 and len(resources) == 34 and len(comparison) == 25
    assert len({(row["classToken"], row["nativeKey"]) for row in entries}) == 27
    assert {row["classToken"] for row in entries} == {
        "WARRIOR", "PALADIN", "HUNTER", "ROGUE", "PRIEST", "SHAMAN", "MAGE", "WARLOCK", "DRUID"
    }
    assert all(sum(row["classToken"] == cls for row in entries) == 3 for cls in {row["classToken"] for row in entries})
    header_keys = lambda rows: {(r["treeID"], r["groupID"], r["skillLineID"], r["orderIndex"]) for r in rows}
    assert header_keys(entries) == header_keys(headers), "native group associations differ from DB2 evidence"
    assert len(header_keys(entries)) == 27

    expected_exceptions = {
        ("ROGUE", "combat"), ("DRUID", "feral_combat")
    }
    expected_changes = {
        ("WARRIOR", "arms"), ("PALADIN", "protection"),
        ("HUNTER", "beast_mastery"), ("HUNTER", "marksmanship"),
        ("ROGUE", "assassination"), ("PRIEST", "discipline"),
        ("PRIEST", "holy"), ("SHAMAN", "enhancement"),
        ("HUNTER", "survival"),
    }
    assert {(r["classToken"], r["nativeKey"]) for r in entries if r["decision"] == "preserve"} == expected_exceptions
    assert {(r["classToken"], r["nativeKey"]) for r in entries if r["visualChange"]} == expected_changes
    assert sum(r["decision"] == "replace" and not r["visualChange"] for r in entries) == 16
    target_ids = set()
    for row in entries:
        native = skilllines[row["skillLineID"]]
        assert native["icon"] == row["originalFileDataID"] and native["name"] == row["labelEs"]
        assert str(row["originalFileDataID"]) in resources
        assert row["sourceClient"] == "forever" and row["sourceVersion"] == "1.60.1.70938"
        assert row["retailVersion"] == "12.1.5.70783" and row["labelEn"] and row["provenance"]
        if row["decision"] == "replace":
            target = retail[row["retailSpecID"]]
            assert target["classID"] == row["classID"]
            assert target["icon"] == row["retailFileDataID"]
            assert target["name"] == row["labelEn"]
            assert row["visualChange"] == (native["icon"] != target["icon"])
            target_ids.add(target["icon"])
        else:
            assert row["retailSpecID"] is None and row["retailFileDataID"] is None
            assert row["reason"] != "identity-continuity"
    assert len(target_ids) == 25
    survival = next(row for row in entries if (row["classToken"], row["nativeKey"]) == ("HUNTER", "survival"))
    assert survival["reason"] == "user-requested-retail-survival-art"
    assert survival["retailSpecID"] == 255 and survival["retailFileDataID"] == 461113
    assert all(r["retailSpecID"] != 260 for r in entries), "Combat must never become Outlaw"

    image_records = read("image-report.json") + read("native-image-report.json")
    assert {r["query"] for r in image_records} == {int(k) for k in resources}
    assert len(image_records) == 34
    for image in image_records:
        record = resources[str(image["query"])]
        assert image["ok"] is True and image["read"] == image["length"] > 0
        assert image["magic"] == "b'BLP2'" and image["dimensions"] == [64, 64]
        assert image["sha256"] == record["sha256"]
        assert re.fullmatch(r"[0-9a-f]{64}", record["sha256"])
        assert record["fileDataID"] == image["query"] and record["verifiedBuild"] == 70938
        assert record["available"] and record["verified"] and record["format"] == "BLP2"
        assert record["width"] == record["height"] == 64 and record["texCoord"] == [0, 1, 0, 1]
        assert record["provenance"]
    assert {r["fdid"] for r in comparison} == target_ids
    for row in comparison:
        record = resources[str(row["fdid"])]
        assert row["open"] and row["ok"] and row["identicalBytes"]
        assert row["retailCKey"] == row["foreverMD5"] == record["retailCKey"]
        assert re.fullmatch(r"[0-9a-f]{32}", row["retailCKey"])
        assert record["identicalRetailBytes"] and record["retailBuild"] == 70783

    expected_db2 = {
        "7935808.db2": "e2eff1f4119023bd35fb909c9b98c9076ef1da35744c52eca0d87174cecb3cf6",
        "1240935.db2": "3e091c71b4bdc0afa0c52769362464357306b39f38595a91e43323f322a6264f",
        "retail-1343390.db2": "27b5a647e3d7b37b6c694fdcabb1189d78fe8cf2d3e99155c9306431716c445c",
    }
    for name, digest in expected_db2.items():
        assert manifest["files"][name]["sha256"] == digest
    assert manifest["decodedNativeDescriptors"] == 27 and manifest["decodedUniqueAssets"] == 34
    assert manifest["nativeToRetailChanges"] == 9 and manifest["equivalentAlreadySameImage"] == 16
    assert manifest["preserveExceptions"] == 2
    patch = read("audit-patch-71037.json")
    ui_patch = read("ui-patch-71037.json")
    assert patch["client"]["product"] == "wowf" and patch["client"]["version"] == "1.60.1.71037"
    assert patch["client"]["storageBuild"] == 71037 and patch["client"]["buildInfoUnchangedDuringAudit"]
    # Native paths were added later; retain the exact historical input file.
    assert hashlib.sha256((EVIDENCE / "resources-pre-71139.json").read_bytes()).hexdigest() == patch["reference"]["resourcesSHA256"]
    previous = EVIDENCE / manifest["patchVerification"]["referenceManifest"]
    assert hashlib.sha256(previous.read_bytes()).hexdigest() == patch["reference"]["manifestSHA256"]
    assert len(patch["resources"]) == 34 and len(patch["nativeDB2"]) == 8
    for image in patch["resources"]:
        record = resources[str(image["fileDataID"])]
        assert image["readComplete"] and image["magic"] == "BLP2" and image["sha256"] == record["sha256"]
        assert image["sha256MatchesReference"] and image["dimensionsMatchReference"]
        assert image["decoded"]["width"] == image["decoded"]["height"] == 64
        if record.get("retailCKey"):
            assert image["retailContentMatches"] and image["md5"] == record["retailCKey"]
    for table in patch["nativeDB2"]:
        assert table["readComplete"] and table["sha256MatchesReference"]
        assert table["sha256"] == manifest["files"][str(table["fileDataID"]) + ".db2"]["sha256"]
    assert patch["summary"]["resourcesAndMappingUnchanged"] and patch["summary"]["nativeBranchAssociationsReused"] == 27
    assert patch["readPolicy"]["networkConnectionsDenied"] and not patch["readPolicy"]["gameFilesModified"]
    assert not patch["readPolicy"]["onlineBitPresent"] and not patch["readPolicy"]["allowDownloadBitPresent"]
    assert ui_patch["uiSource"]["currentCommit"] == "734f065329cff4992835b01a84f210a297db91b6"
    compared = ui_patch["uiSource"]["comparedFiles"]
    assert len(compared) == 22 and all(row["unchanged"] and row["oldBlob"] == row["currentBlob"] for row in compared)
    planner = ui_patch["talentsForeverBook"]
    assert planner["auditedVersions"] == ["0.38.25.20261112", "0.38.31.20261122"]
    assert planner["verifiedClassCount"] == 9 and planner["verifiedTreeCount"] == len(planner["branches"]) == 27
    # Host order is one-based, native order is zero-based.
    expected_planner = {(r["classToken"], r["nativeKey"], r["treeID"], r["groupID"], r["skillLineID"], r["orderIndex"] + 1, r["labelEn"]) for r in entries}
    actual_planner = {(r["classToken"], r["nativeKey"], r["treeID"], r["groupID"], r["skillLineID"], r["hostTreeIndex"], r["englishLabel"]) for r in planner["branches"]}
    assert actual_planner == expected_planner
    native = read("audit-patch-71139.json")
    native_ui = read("ui-patch-71139.json")
    assert native["client"]["product"] == "wowf" and native["client"]["storageBuild"] == 71139
    assert native["client"]["buildInfoUnchangedDuringAudit"]
    assert hashlib.sha256((EVIDENCE / "resources.json").read_bytes()).hexdigest() == native["reference"]["resourcesSHA256"]
    assert hashlib.sha256((EVIDENCE / "audit-pre-71139.json").read_bytes()).hexdigest() == native["reference"]["manifestSHA256"]
    assert len(native["resources"]) == 34 and len(native["nativeDB2"]) == 8
    assert len({record["nativePath"] for record in resources.values()}) == 34
    for image in native["resources"]:
        record = resources[str(image["fileDataID"])]
        assert image["readComplete"] and image["sha256"] == record["sha256"]
        assert image["decoded"]["width"] == image["decoded"]["height"] == 64
        assert record["nativePath"] == image["nativePath"] and record["nativePath"].endswith(".blp")
        assert image["nativePathResolvedFileDataID"] == image["fileDataID"]
        assert image["nativePathReadComplete"] and image["nativePathMatchesFileDataIDAndBytes"]
        assert image["nativePathSHA256"] == record["sha256"]
    for table in native["nativeDB2"]:
        assert table["readComplete"] and table["sha256MatchesReference"]
        assert table["sha256"] == manifest["files"][str(table["fileDataID"]) + ".db2"]["sha256"]
    assert native["summary"]["nativePathAndFileIDByteMatches"] == 34
    assert native["summary"]["retailCKeyMatches"] == 25 and native["summary"]["nativeBranchAssociationsReused"] == 27
    assert native["runtimePathCapability"]["namespace"] == "global"
    assert native["readPolicy"]["networkConnectionsDenied"] and not native["readPolicy"]["gameFilesModified"]
    assert native_ui["source"]["currentCommit"] == "d9c22e32cb240afb82bb2ecefbb78ef935333f59"
    assert len(native_ui["source"]["comparedFiles"]) == 22
    assert all(row["unchanged"] and row["previousBlob"] == row["currentBlob"] for row in native_ui["source"]["comparedFiles"])
    assert native_ui["talentsForeverBook"]["classCount"] == 9 and native_ui["talentsForeverBook"]["branchCount"] == 27
    contracts = native_ui["nativeProjectAndResourceContracts"]
    assert contracts["projectMarker"]["constants"]["WOW_PROJECT_CAMELOT"] == 18
    assert contracts["resourceIdentityAPI"]["name"] == "GetFileIDFromPath"
    assert manifest["compatibilityPolicy"]["exactBuildRequired"] is False
    assert manifest["compatibilityPolicy"]["futureContentHashClaim"] is False
    for path in EVIDENCE.iterdir():
        assert path.suffix == ".json", "game artwork/DB2 does not belong in shipped JSON evidence"
        assert "/tmp/" not in path.read_text(encoding="utf-8"), "temporary machine path leaked into evidence"
    tga = (ROOT / "examples/RSIF_BGExample/Media/neutral-fixture.tga").read_bytes()
    assert tga[2] == 2 and struct.unpack_from("<HHB", tga, 12) == (64, 64, 24)
    assert len(tga) == 18 + 64 * 64 * 3
    print("Evidence: 27 branches, 34 native paths/assets, 25 retail CKeys; 71139 rechecked; runtime identity is distinct from content audit")


if __name__ == "__main__":
    main()
