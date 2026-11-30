#!/usr/bin/env python3
# /// script
# requires-python = ">=3.11"
# dependencies = []
# ///
# How to run: python3 Scripts/stage-submission.py --output PATH --checkpoint PATH [--write]
"""Prepare a private review copy from an explicit allowlist. Never publishes."""
import argparse
import hashlib
import json
import re
from pathlib import Path


def review_bytes(source: Path, relative: Path) -> bytes:
    """Clear the preparer's signing team in copied project bytes only."""
    data = source.read_bytes()
    if relative == Path("VisionLens.xcodeproj/project.pbxproj"):
        return re.sub(rb"DEVELOPMENT_TEAM = [^;]*;", b'DEVELOPMENT_TEAM = "";', data)
    return data


parser = argparse.ArgumentParser()
parser.add_argument("--output", type=Path, required=True)
parser.add_argument("--checkpoint", type=Path, required=True)
parser.add_argument("--write", action="store_true")
args = parser.parse_args()
root = Path(__file__).resolve().parent.parent
items = []
for directory in ("VisionLens", "VisionLensUITests", "Tests", "Scripts", "ModelTools", "ConfigExamples", "ThirdPartyLicenses"):
    for path in (root / directory).rglob("*"):
        if path.is_file() and path.name != ".DS_Store" and "__pycache__" not in path.parts:
            items.append((path, path.relative_to(root)))
for name in ("README.md", "LICENSE", ".gitignore", "VisionLens.xcodeproj/project.pbxproj",
             "VisionLens.xcodeproj/xcshareddata/xcschemes/VisionLens.xcscheme",
             "VisionLens.xcodeproj/project.xcworkspace/xcshareddata/swiftpm/Package.resolved",
             "Docs/THIRD-PARTY-NOTICES.md", "Docs/VERIFICATION.md", "Docs/SUBMISSION-DRAFT-EN.md"):
    items.append((root / name, Path(name)))
items.append((args.checkpoint, Path("ModelTools/yoloe-11m-seg.pt")))
secret = re.compile(rb"AIza[0-9A-Za-z_-]{25,}|-----BEGIN (?:RSA |EC |OPENSSH )?PRIVATE KEY-----")
manifest = []
for source, relative in sorted(items, key=lambda item: str(item[1])):
    if source.name in ("GoogleService-Info.plist", "VisionLensEnvironment.plist"):
        raise SystemExit("Private configuration appeared in the allowlist.")
    data = review_bytes(source, relative)
    if source.suffix not in (".bin", ".pt", ".png", ".mlmodel") and secret.search(data):
        raise SystemExit("Credential-like content found in " + str(relative))
    manifest.append({"path": str(relative), "bytes": len(data), "sha256": hashlib.sha256(data).hexdigest()})
if args.write:
    args.output.mkdir(parents=True, exist_ok=False)
    for source, relative in items:
        target = args.output / relative
        target.parent.mkdir(parents=True, exist_ok=True)
        target.write_bytes(review_bytes(source, relative))
    (args.output / "DO-NOT-PUBLISH.txt").write_text(
        "Private review candidate. Publication is not approved.\n"
        "App source license adopted: AGPL-3.0-only. Third-party terms are retained.\n"
        "See Docs/VERIFICATION.md for observed runtime and remaining checks.\n"
        "Public source/video and working judging access still require review and approval.\n"
        "Do not include private Firebase configuration, developer tokens, build logs, or personal images.\n")
    (args.output / "SOURCE-MANIFEST.json").write_text(json.dumps(manifest, indent=2) + "\n")
print(json.dumps({"files": len(manifest), "bytes": sum(v["bytes"] for v in manifest),
                  "written": args.write, "published": False}))
