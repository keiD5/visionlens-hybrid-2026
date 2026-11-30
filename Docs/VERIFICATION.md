# Verification — November 30, 2026

Submitted to #BuildHybridAI 2026 on November 30, 2026: [Devpost entry](https://devpost.com/software/visionlens) and [public two-minute English video](https://youtu.be/o-qWYeicFyk). App Store release is outside this preparation scope. The source-review build compiles; another-account runtime remains unverified and no hosted test build is provided.

## Current candidate 0.5.0(8)

The installed build-8 candidate changed resource packaging and the build number. Subsequent source changes add the explicit source-review Debug factory path and its build guards. Camera, model, AIService inference code and UI retain the verified implementation; normal Release keeps App Attest and was rebuilt successfully. The signed Release build passed, with production App Attest and the filming policy retaining four total allowances. At build-verification time, sixteen bundled license/notice files matched their source bytes, including the app license and all thirteen pinned dependency license texts. Build 7 lacked these bundled texts; this packaging gap is now fixed. This does not by itself clear the terms of any external distribution service.

The unchanged implementation previously passed 29 offline checks (16 review/response, six budget/error, seven access-policy) and nine synthetic UI scenarios on each of two simulator sizes. Fifteen fresh captures per size were reviewed. Synthetic frames cannot invoke real AI; synthetic clocks are not physical expiry evidence. No recognition, timing or accessibility result is inferred from these fixtures.

Development configuration remains limited to three requests. The approved filming profile preserves the same counter with four total allowances. A separate judging policy is approved through 2026-12-16T22:00:00Z without the trial limit, within free-service availability. Invalid configuration, unapproved models and expiry fail closed for cloud use while leaving local functions available.

## Physical observations by build

- Build 4: the owner reported a stable pencil box/name and supplied an on-device result screen showing “Center: possibly pencil”. The unchanged Release path awaits a Firebase AI Logic system-only session, validates returned candidate IDs and formats the text. It describes candidate names/positions; it does not identify the photo again. This is manual UI runtime evidence, not a raw model/API trace.
- The owner confirmed boxes/names and the on-device summary with airplane mode enabled and Wi-Fi off, clarifying Wi-Fi was restored afterward. This is not an offline cold-start, network capture or sustained-use measurement.
- Device Hub View Screen conflicted with camera access. After it stopped, the owner reported live video, boxes and names. Black frames during screen interaction are not detector accuracy evidence.
- Build 5: a supplied real online-result screenshot identifies a cropped pencil and its visible details. The owner reported changing local names for a car key, followed by an online car-key identification; a blank Post-it received other local names (“book/notebook”, preserving the owner's wording), followed by an online sticky-note-pad identification. Exact raw labels/responses for the last two were not collected. These are individual manual comparisons, not a benchmark.
- The three-object trial is complete. A later minimal preferences read found three used allowances. No photo data was read and the temporary copy was removed. This does not measure total HTTP traffic or cloud billing.
- Build 7: wireless installation and an exact-bundle version query passed. In response to the live pencil/one-of-four allowance/close-and-return check, the owner replied that it works. This is an owner-reported flow check, without measured duration. A subsequent build-8 counter read found all four allowances used. The outcome of the last reservation (success, failure or cancellation) awaits owner clarification; no additional request is authorized.
- Build 8: wireless installation, exact version readback and English-language launch passed. A minimal preferences read found four used allowances and zero remaining. The temporary copy was removed and no photo data was read. These tools made no image request. Live UI and filmed result remain separate observations; earlier object results retain their original build numbers.

## Configuration, provenance and publication

App Check was ENFORCED and no billing account was linked before/after the original successful online trial. A later two-GET preflight also confirmed those states. Combined with the Firebase-only cloud path and App Attest factory, success supports acceptance through the protected request path. Raw tokens, provider responses/model identifiers and usage counters were not collected. The next management follow-up awaits the actual filming analysis.

The Core ML package matches the retained exporter output, and the checkpoint matches the official Ultralytics v8.4.0 asset by SHA-256. Thirteen pinned package-root license copies match their checkouts. Their notices and model reproduction materials are retained. Third-party ownership is not claimed.

The owner approved the full-source AGPL-3.0-only route. Private SDK configuration, signing profiles, build logs and personal images are excluded from the review copy. A prior camera-only Release build of that source passed without private configuration. Review copy v6 contains 75 allowlisted files and passed a camera-only Release build, manifest hashes, private-data/configuration exclusions, Release fixture exclusion and byte-for-byte bundled notice checks. Camera and AIService files remain unchanged from build 7; the optional Debug provider selection is documented below. A camera-only source build is not presented as working full-feature judging access.

An earlier private Apple app record and local distribution-signed build were prepared with authorization. The application source is public at [keiD5/visionlens-hybrid-2026](https://github.com/keiD5/visionlens-hybrid-2026). No app-build upload, tester invitation or App Store review/release has occurred. The demonstration video is now public and Devpost confirmed the submitted entry. Publication-status documentation was updated after the build checks; the application Swift, model weights and upstream license texts are unchanged. The README provides a compiled source-review development route. Another-account installation and runtime remain unverified; no hosted test build is provided. TestFlight is an option, not a contest requirement; its service-license compatibility remains unresolved for that option.

## Remaining evidence

A reviewed, published 120-second English video records actual Simulator interactions and bundled Core ML inference on a labeled AI-generated photograph. Its English subtitle track is marked Published in YouTube Studio. Both AI actions are disabled in that walkthrough. Earlier owner-reported physical observations are separated from it; new physical-camera, Gemini and Foundation Models response footage is not included. The extra generated-input Simulator harness/image files are not part of this published source checkout. The submitted Devpost entry embeds this video.

Independent source-review runtime, fresh physical-camera filming, offline cold start, 15-minute sustained use, repeated recognition/stability, towel/pencil-holder checks, a complete VoiceOver task audit and raw model/usage measurements are unverified. The application keeps its dark appearance; a full light-mode audit is not claimed.

The owner-confirmed project start date is October 25, 2026, so the entry is classified as Existing. The retained baseline and November 23–30 integration work are disclosed in README and the submission notes. This date is owner-provided, not independently reconstructed from source history.

## Optional source-review build

The explicitly selected source-review Debug build compiled with dummy private configuration. Twelve copy-gate cases passed using the real script under Apple's Python runtime. A Release build with the review flag was rejected, and the default signed Release build passed with production App Attest. The optional flag is limited to the app target; an initial global-flag attempt dropped SwiftPM's package definition and failed before app compilation, then was corrected without changing the SDK.

This route uses the official App Check debug provider only in a separate approved Debug profile. No real debug token was created or registered, no server enforcement/billing setting was changed, and no image was sent. Installation and full runtime on another account/Personal Team remain unverified. The creator's installed app and exhausted four-request filming counter were not changed. Instructions in README describe setup in a reviewer's own nonproduction project; they are not a hosted test build.
