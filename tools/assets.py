#!/usr/bin/env python3
"""WILDHAVEN asset registry: read-only remote pulls, local integrity checks."""
import argparse
import hashlib
import json
import os
from pathlib import Path, PurePosixPath
import re
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parents[1]
REGISTRY = ROOT / "assets" / "registry.json"
CACHE = ROOT / "assets" / "external"


def digest(path):
    h = hashlib.sha256()
    with path.open("rb") as f:
        for chunk in iter(lambda: f.read(1024 * 1024), b""):
            h.update(chunk)
    return h.hexdigest()


def safe_rel(value):
    if not isinstance(value, str) or not value or "\\" in value or ":" in value:
        raise ValueError("invalid relative path")
    parts = value.split("/")
    if any(p in ("", ".", "..") for p in parts):
        raise ValueError("unsafe relative path: " + value)
    return PurePosixPath(value)


def load_registry(path=REGISTRY):
    doc = json.loads(path.read_text(encoding="utf-8"))
    if doc["schema_version"] != 1 or doc["storage"]["provider"] != "google_drive":
        raise ValueError("unsupported registry schema/provider")
    if not re.fullmatch(r"[A-Za-z0-9_-]+", doc["storage"]["root_folder_id"]):
        raise ValueError("invalid Drive root ID")
    seen = {k: set() for k in ("asset_key", "drive_file_id", "remote_path", "local_path")}
    for a in doc["assets"]:
        key = a["asset_id"] + "@" + a["version"]
        if not re.fullmatch(r"[A-Z0-9_]+", a["asset_id"]) or not re.fullmatch(r"v\d+\.\d+(?:\.\d+)?", a["version"]):
            raise ValueError("invalid asset ID/version: " + key)
        for k, v in (("asset_key", key), ("drive_file_id", a["drive_file_id"]), ("remote_path", a["remote_path"]), ("local_path", a["local_path"])):
            if v in seen[k]:
                raise ValueError("duplicate " + k + ": " + v)
            seen[k].add(v)
        if not re.fullmatch(r"[A-Za-z0-9_-]+", a["drive_file_id"]):
            raise ValueError("invalid Drive file ID")
        safe_rel(a["remote_path"])
        safe_rel(a["local_path"])
        # Registered descriptive folders (e.g. v0.8-blender-review) retain an exact version token.
        version_folder = re.compile(re.escape(a["version"]) + r"(?:-[A-Za-z0-9][A-Za-z0-9._-]*)?")
        # Already-staged private P03/P04 reviews have immutable dated folders.
        # Explicitly pin the exact folder in both paths, never infer it by prefix.
        alias = a.get("immutable_review_folder")
        if alias is not None:
            if (not isinstance(alias, str)
                    or not re.fullmatch(r"P0[34]-[a-z0-9]+(?:-[a-z0-9]+)*-20[0-9]{6}", alias)
                    or not a["asset_id"].startswith("ANFA_" + alias[:3] + "_")
                    or a["runtime_allowed"] is not False):
                raise ValueError("invalid private review folder: " + key)
        for field in ("remote_path", "local_path"):
            folders = PurePosixPath(a[field]).parts[:-1]
            if alias is not None:
                if folders != ("01 - Character Assets", "Anfa", alias):
                    raise ValueError("private review folder mismatch: " + key)
            elif not any(version_folder.fullmatch(folder) for folder in folders):
                raise ValueError("version missing from immutable path: " + key)
        if type(a["size_bytes"]) is not int or a["size_bytes"] <= 0 or not re.fullmatch(r"[0-9a-f]{64}", a["sha256"]):
            raise ValueError("invalid size or digest: " + key)
        if not isinstance(a["runtime_allowed"], bool) or not a["rights"] or not a["category"] or not isinstance(a["tags"], list):
            raise ValueError("invalid asset metadata: " + key)
    return doc


def choose(doc, selector):
    found = [a for a in doc["assets"] if selector == "all" or selector in (a["asset_id"], a["asset_id"] + "@" + a["version"], a["category"], *a["tags"])]
    if not found:
        raise ValueError("unknown/empty asset selector: " + selector)
    return found


def local_file(a, cache=CACHE):
    root = cache.resolve()
    dst = root.joinpath(*safe_rel(a["local_path"]).parts)
    if dst.resolve() != dst or not dst.resolve().is_relative_to(root):
        raise ValueError("cache path traverses a symlink: " + str(dst))
    return dst


def matches(path, a):
    return path.is_file() and path.stat().st_size == a["size_bytes"] and digest(path) == a["sha256"]


def pull(doc, a, remote, cache=CACHE):
    dst = local_file(a, cache)
    if dst.exists():
        if matches(dst, a):
            return "already verified"
        raise ValueError("local asset differs; preserve/move it before retry: " + str(dst))
    dst.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(prefix=".asset-", dir=dst.parent) as folder:
        tmp = Path(folder) / "download"
        subprocess.run(["rclone", "copyto", remote + ":" + a["remote_path"], str(tmp), "--drive-root-folder-id", doc["storage"]["root_folder_id"], "--retries", "3"], check=True)
        if not matches(tmp, a):
            raise ValueError("download size/SHA-256 mismatch: " + a["asset_id"])
        # Atomic, no-clobber publication on local filesystems supporting hard links.
        try:
            os.link(tmp, dst)
        except FileExistsError:
            if not matches(dst, a):
                raise ValueError("concurrent local change; refusing overwrite: " + str(dst))
    return "downloaded and verified"


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--remote", default=os.environ.get("WILDHAVEN_RCLONE_REMOTE", "wildhaven"))
    sub = parser.add_subparsers(dest="command", required=True)
    sub.add_parser("check", help="validate registry without network")
    for command in ("list", "pull", "verify"):
        p = sub.add_parser(command)
        p.add_argument("selector", nargs="?", default="all")
    sub.add_parser("hash").add_argument("file", type=Path)
    args = parser.parse_args()
    try:
        if args.command == "hash":
            print(json.dumps({"size_bytes": args.file.stat().st_size, "sha256": digest(args.file)}))
            return 0
        doc = load_registry()
        if args.command == "check":
            print(f"Registry valid: {len(doc['assets'])} entries")
            return 0
        if not re.fullmatch(r"[A-Za-z0-9_-]+", args.remote):
            raise ValueError("invalid rclone remote name")
        failed = False
        for a in choose(doc, args.selector):
            key = a["asset_id"] + "@" + a["version"]
            if args.command == "list":
                print(key, a["category"], a["size_bytes"], a["rights"], a["drive_url"])
            elif args.command == "pull":
                print(key, pull(doc, a, args.remote))
            else:
                ok = matches(local_file(a), a)
                failed |= not ok
                print(key, "OK" if ok else "MISSING OR MISMATCH")
        return 1 if failed else 0
    except (OSError, ValueError, KeyError, subprocess.CalledProcessError) as e:
        print("ERROR:", e)
        return 1


if __name__ == "__main__":
    raise SystemExit(main())
