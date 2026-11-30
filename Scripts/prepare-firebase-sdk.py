#!/usr/bin/env python3
"""Qualify Swift.Error for Firebase 12.13.0 when building with the iOS 27 SDK."""
import hashlib
import sys
from pathlib import Path
root = Path(sys.argv[1])
path = root / "checkouts/firebase-ios-sdk/FirebaseAI/Sources/Extensions/Internal/LanguageModelSession+ModelSession.swift"
original = '5c1fd90cb000ac405beaf87877bc6673a7506d0f625a17071db58aa351b19244'
patched = '194146e45565185dd851698519ea3d0e191c94302b0824ef53479a666ef573c2'
digest = hashlib.sha256(path.read_bytes()).hexdigest()
if digest == patched:
    print("Firebase compatibility patch already applied.")
elif digest == original:
    text = path.read_text()
    path.chmod(0o644)
    path.write_text(text.replace("AsyncThrowingStream<_ModelSessionResponse, any Error>",
                                 "AsyncThrowingStream<_ModelSessionResponse, any Swift.Error>"))
    print("Applied the Swift.Error name qualification for the iOS 27 SDK.")
else:
    raise SystemExit("Unexpected Firebase source. Refusing to patch a different version.")
