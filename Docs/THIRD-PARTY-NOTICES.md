# Third-party components

License inventory for the approved full app-source AGPL route. The source is public at [keiD5/visionlens-hybrid-2026](https://github.com/keiD5/visionlens-hybrid-2026). No judging binary has been publicly distributed.

| Component | Evidence | Follow-up |
|---|---|---|
| Firebase Apple SDK 12.13.0 | Official SDK, Apache-2.0 | Preserve license/notices and document the Swift.Error compatibility change. |
| SwiftPM dependencies | All 13 pinned root license files match the local checkouts byte-for-byte; copies in ThirdPartyLicenses | Eleven Apache-2.0, LevelDB BSD-3-Clause, nanopb Zlib. Keep the individual texts and copyright notices. |
| StationeryDetector | Metadata: Ultralytics YOLOe-11m, AGPL-3.0; matches retained Nov 16 export | Official checkpoint origin matched. Preserve its AGPL notice and the checkpoint/exporter/prompts/embeddings in the approved source scope. |
| Export tools | Retained exporter/classes; Ultralytics 8.4.215, coremltools 9.0, torch 2.7.0 | Preserve upstream terms and reproduction materials. No custom-training ownership claim. |
| Apple frameworks/symbols | Standard platform APIs | Apple SDK/platform terms apply. Apple model weights are not redistributed. |
| Synthetic fixture | Drawn by SnapshotFixture.swift | UI tests only; no accuracy claim. |

Sources: [Ultralytics licensing](https://www.ultralytics.com/license), [Firebase license](https://github.com/firebase/firebase-ios-sdk/blob/12.13.0/LICENSE), [GNU AGPLv3](https://www.gnu.org/licenses/agpl-3.0.html).

A separately named demo using the same weights still needs compatible rights. The selected route is the existing VisionLens candidate. The owner approved the app's full-source AGPL route and the reviewed publication scope. The root LICENSE now contains the adopted AGPL version 3 text for the application source. Application-source publication is complete; no build has been publicly released by this work.

## Pinned dependency notice review

The inventory in ThirdPartyLicenses/INVENTORY.json records versions and license hashes against Package.resolved. All thirteen package-root license copies were verified; no additional package-root NOTICE file was present. This is an inventory of resolved packages, not a claim that all of their products are linked. The app selects FirebaseAILogic, FirebaseAppCheck and FirebaseCore; it does not select FirebaseAnalytics.

Preserve the upstream licenses under their own terms. The app license does not relicense those components or the Apple system model. Scripts/prepare-firebase-sdk.py documents and applies a hash-checked one-line Swift.Error qualification to the pinned Firebase SDK for Xcode 27; the SDK inference behavior is retained.

The model's official checkpoint origin and export match were checked. Preferred reproduction materials include the original checkpoint, exporter, class prompts, prompt embeddings and pinned tool versions. The owner answered the app-code publication-rights and source-license question with approval to proceed; third-party ownership is not claimed. The source repository is linked above; this does not authorize or complete any binary release.
