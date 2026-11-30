#!/usr/bin/env python3
"""Copy approved private build configuration without printing its contents."""
import plistlib
import os
import shutil
import sys
from pathlib import Path

root, destination = map(Path, sys.argv[1:3])
source = root / ".private"
profiles = {
    "development": ("VisionLensEnvironment.plist", None, None),
    "filming": ("FilmingEnvironment.plist", "trial", 4),
    "judging": ("JudgingEnvironment.plist", "judging", 0),
    "source-review": ("SourceReviewEnvironment.plist", None, None),
}
profile = os.environ.get("VISIONLENS_BUILD_PROFILE", "development")
if profile not in profiles:
    raise SystemExit("Unknown VisionLens build profile.")
review_flag = "VISIONLENS_SOURCE_REVIEW" in os.environ.get("SWIFT_ACTIVE_COMPILATION_CONDITIONS", "").split()
if profile == "source-review":
    if os.environ.get("CONFIGURATION") != "Debug" or not review_flag:
        raise SystemExit("Source review requires Debug and its explicit compilation flag.")
    if os.environ.get("CODE_SIGN_ENTITLEMENTS", ""):
        raise SystemExit("Source review must not request the production App Attest entitlement.")
elif review_flag:
    raise SystemExit("The source-review flag requires its dedicated build profile.")
filename, expected_mode, expected_limit = profiles[profile]
sdk_path = source / "GoogleService-Info.plist"
environment_path = source / filename
outputs = ("GoogleService-Info.plist", "VisionLensEnvironment.plist")
if not sdk_path.exists() and not environment_path.exists() and profile == "development":
    for name in outputs:
        (destination / name).unlink(missing_ok=True)
    raise SystemExit(0)
if not sdk_path.exists() or not environment_path.exists():
    raise SystemExit("Both approved Firebase and environment files are required.")
sdk = plistlib.loads(sdk_path.read_bytes())
environment = plistlib.loads(environment_path.read_bytes())
if sdk.get("PROJECT_ID") != environment.get("ApprovedProjectID"):
    raise SystemExit("Firebase configuration does not match the approved environment.")
if profile == "source-review" and environment.get("SourceReviewApproved") is not True:
    raise SystemExit("Source review requires explicit approval in its separate environment file.")
if expected_mode is not None:
    if environment.get("CloudAccessMode") != expected_mode or environment.get("MaximumImageRequests") != expected_limit:
        raise SystemExit("Environment does not match the approved build profile.")
destination.mkdir(parents=True, exist_ok=True)
shutil.copyfile(sdk_path, destination / outputs[0])
shutil.copyfile(environment_path, destination / outputs[1])
