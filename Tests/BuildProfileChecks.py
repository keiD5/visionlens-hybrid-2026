#!/usr/bin/env python3
# /// script
# requires-python = ">=3.11"
# dependencies = []
# ///
"""Exercise the real build-copy script with dummy configuration and no network."""
from __future__ import annotations

import os
import plistlib
import subprocess
import sys
import tempfile
import unittest
from dataclasses import dataclass
from pathlib import Path


@dataclass(frozen=True, slots=True)
class Scenario:
    name: str
    profile: str = "source-review"
    configuration: str = "Debug"
    review_flag: bool = True
    entitlement: str = ""
    approval: bool | str = True
    files: bool = True
    matching_project: bool = True
    succeeds: bool = False


SCENARIOS = (
    Scenario("explicit review", succeeds=True),
    Scenario("Release is rejected", configuration="Release"),
    Scenario("explicit flag required", review_flag=False),
    Scenario("production entitlement rejected", entitlement="VisionLens.entitlements"),
    Scenario("approval required", approval=False),
    Scenario("truthy string is not approval", approval="true"),
    Scenario("private files required", files=False),
    Scenario("project must match", matching_project=False),
    Scenario("flag cannot select default profile", profile="development", files=False),
    Scenario("camera-only default", profile="development", review_flag=False, files=False, succeeds=True),
    Scenario("filming unchanged", profile="filming", configuration="Release", review_flag=False, succeeds=True),
    Scenario("judging unchanged", profile="judging", configuration="Release", review_flag=False, succeeds=True),
)


class BuildProfileChecks(unittest.TestCase):
    def test_copy_gates(self) -> None:
        script = Path(__file__).resolve().parents[1] / "Scripts/copy-firebase-config.py"
        interpreter = "/usr/bin/python3" if Path("/usr/bin/python3").exists() else sys.executable
        filenames = {
            "source-review": "SourceReviewEnvironment.plist",
            "development": "VisionLensEnvironment.plist",
            "filming": "FilmingEnvironment.plist",
            "judging": "JudgingEnvironment.plist",
        }
        for scenario in SCENARIOS:
            with self.subTest(scenario=scenario.name), tempfile.TemporaryDirectory() as temporary:
                root = Path(temporary) / "source"
                private = root / ".private"
                output = Path(temporary) / "app"
                private.mkdir(parents=True)
                output.mkdir()
                if scenario.files:
                    sdk = {"PROJECT_ID": "review-fixture", "BUNDLE_ID": "com.example.review"}
                    environment = {
                        "ApprovedProjectID": "review-fixture" if scenario.matching_project else "different-fixture",
                        "SourceReviewApproved": scenario.approval,
                        "CloudAccessMode": "judging" if scenario.profile == "judging" else "trial",
                        "MaximumImageRequests": 4 if scenario.profile == "filming" else 0,
                    }
                    (private / "GoogleService-Info.plist").write_bytes(plistlib.dumps(sdk))
                    (private / filenames[scenario.profile]).write_bytes(plistlib.dumps(environment))
                environment_variables = dict(os.environ)
                environment_variables.update({
                    "VISIONLENS_BUILD_PROFILE": scenario.profile,
                    "CONFIGURATION": scenario.configuration,
                    "SWIFT_ACTIVE_COMPILATION_CONDITIONS":
                        "DEBUG VISIONLENS_SOURCE_REVIEW" if scenario.review_flag else "",
                    "CODE_SIGN_ENTITLEMENTS": scenario.entitlement,
                })
                result = subprocess.run(
                    [interpreter, str(script), str(root), str(output)],
                    capture_output=True, env=environment_variables, timeout=10, check=False,
                )
                self.assertEqual(result.returncode == 0, scenario.succeeds)
                if not scenario.succeeds:
                    self.assertFalse((output / "GoogleService-Info.plist").exists())
                elif scenario.files:
                    self.assertEqual(
                        (output / "GoogleService-Info.plist").read_bytes(),
                        (private / "GoogleService-Info.plist").read_bytes(),
                    )


if __name__ == "__main__":
    unittest.main(verbosity=2)
