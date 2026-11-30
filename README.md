# VisionLens — iOS submission candidate

VisionLens keeps the camera useful offline. A bundled detector draws boxes and candidate names. For an object it misses or misnames, the user freezes one frame, selects an object crop or the full frame, and explicitly confirms one online check.

**Contest candidate; public video and final submission are pending.** The owner confirmed stable pencil boxes/labels and an on-device summary, including airplane mode with Wi-Fi off. Manual online checks identified a pencil, a car key with changing local names, and a blank sticky note pad with a wrong local category. These are individual observations, not an accuracy benchmark. The source-review build compiles; another-account installation/runtime, repeated/cold-start checks and sustained use remain unverified. Source is available at [keiD5/visionlens-hybrid-2026](https://github.com/keiD5/visionlens-hybrid-2026). App Store launch is outside this contest preparation.

## Existing project and competition-period work

The owner gives October 25, 2026 as the development start date. VisionLens is entered as an existing project. The retained baseline includes the camera pipeline, bundled Core ML detector and category set, local boxes, and an early single-frame review prototype. Work on November 23–30 adds real Firebase AI Logic sessions for Apple Foundation Models and Gemini, App Check, validated output handling, explicit one-image send/cancel gates, English/Korean review screens, review-state recovery, reproducible checks, and an opt-in source-review Debug profile. Third-party model/software ownership is not claimed.

A reviewed two-minute English video candidate shows recorded iOS Simulator interactions and actual bundled Core ML inference on a labeled AI-generated photograph. Both AI actions are disabled for that walkthrough. Earlier owner-reported physical checks are described separately; the video does not show new Gemini or Foundation Models responses. Its extra generated-input Simulator harness and image files are not part of this published checkout. The working physical-camera application and real Firebase runtime code are included here.

## Three separate paths

- Camera: AVFoundation → Vision/Core ML → local boxes. This path does not initialize Firebase.
- Description: local candidate text → a system-only Firebase AI Logic session → Apple Foundation Models. Validated candidate IDs produce a short spatial overview. The model receives no image.
- Online check: explicit send → a fresh cloud-only Firebase AI Logic session → Gemini. The previewed image is encoded once. Its result stays separate from live local boxes.

No automatic cloud fallback, continuous uploads, or camera photo saving is implemented. Firebase initializes lazily. App Attest is set before Firebase. Physical recognition observations belong to builds 4 and 5; build 6 installation/launch was confirmed separately, and the owner confirmed the build-7 camera/allowance/return flow. Build 8 adds bundled license notices. Subsequent source changes add the opt-in source-review Debug provider/build guards; normal Release keeps App Attest. Candidate 0.5.0(8) adds an approved filming profile with one additional allowance (four total, preserving the existing consumed count) and a separate judging profile available until December 17, 2026 at 07:00 KST. Judging access uses provider free-tier limits without the development trial count. New requests are blocked at expiry; local detection and on-device summaries retain their setup. The public example remains disabled. A local allowance is not a server quota or monetary cap. See Docs/VERIFICATION.md for current runtime evidence and remaining checks.

## Build

Xcode 27.2 is the verified toolchain. Camera detection supports iOS 16+. Foundation Models requires a supported physical device with iOS 26+, Apple Intelligence enabled, and the local model ready. English and Korean UI are available; detector category names retain the model's English names.

The experimental API is pinned to Firebase SDK 12.13.0. The iOS 27 SDK adds an Apple nested Error type that conflicts with an unqualified type in this SDK. The hash-checked preparation script qualifies it as Swift.Error without changing inference behavior.

~~~sh
xcodebuild -resolvePackageDependencies -project VisionLens.xcodeproj -scheme VisionLens \
  -clonedSourcePackagesDirPath .build/SourcePackages
python3 Scripts/prepare-firebase-sdk.py .build/SourcePackages
xcodebuild -project VisionLens.xcodeproj -scheme VisionLens -configuration Debug \
  -destination 'generic/platform=iOS Simulator' \
  -clonedSourcePackagesDirPath .build/SourcePackages \
  -disableAutomaticPackageResolution -skipPackageUpdates CODE_SIGNING_ALLOWED=NO build
~~~

Without private configuration, local detection still builds and AI reports incomplete setup. Release builds never substitute a mock.

The private signing checkout retains its owner's development team. The reviewed public copy clears that account-specific setting. Choose your own Apple development team and a suitable bundle identifier when reproducing on another account. If you use Xcode's Run button, apply the same SDK preparation script to this project's SourcePackages folder in its Xcode DerivedData directory as well.

An approved test Firebase environment needs matching app registration and App Check. Put GoogleService-Info.plist and VisionLensEnvironment.plist in .private/. ConfigExamples contains a disabled environment template. The build script checks project consistency and copies private files only into the local app bundle. Never publish keys, developer tokens, provisioning profiles, or private build logs. The image allowance is a local guard, not a server quota or monetary cap.

The default VISIONLENS_BUILD_PROFILE is development. For the approved private filming build, use VISIONLENS_BUILD_PROFILE=filming and .private/FilmingEnvironment.plist; for judging, use VISIONLENS_BUILD_PROFILE=judging and .private/JudgingEnvironment.plist. Both reuse the existing private SDK file. Unknown/missing profiles fail instead of silently selecting another environment. Judging requires explicit approval, the approved free-tier model and a valid deadline no later than 2026-12-16T22:00:00Z. These profiles prepare local builds; they do not upload or distribute an app.

For wireless camera checks, keep Device Hub's View Screen interaction stopped. Apple documents that camera and microphone access is unavailable while interacting with a physical device in Device Hub. After stopping it, the owner confirmed live video, boxes and names on the phone. Use the phone itself for camera checks while retaining wireless Xcode pairing. See [Apple's Device Hub camera-access guidance](https://developer.apple.com/documentation/xcode/interacting-with-your-app-in-device-hub).

## Source review without App Store distribution

A reviewer can reproduce the project from this repository. The optional `source-review` Debug profile avoids requesting the production App Attest entitlement and uses Firebase's official App Check debug provider. It requires the reviewer's own private test configuration and a registered debug token. This is a source-development route, not a hosted demo or a preinstalled test-build link. Another-account installation has not been independently verified.

Use a supported physical iPhone with Apple Intelligence and the system model ready. A free Apple Account Personal Team can be used for ordinary device development, subject to [Apple's provisioning limits](https://developer.apple.com/help/account/basics/about-your-developer-account/), including seven-day profile expiry and rebuilding/reinstalling afterward. This profile requests no production App Attest capability. The normal Debug and Release builds keep App Attest.

1. Resolve and prepare the pinned SDK as shown above. Select your own Apple team and a unique bundle ID.
2. In a nonproduction Firebase project you control, register that same bundle ID, enable Firebase AI Logic, and configure App Check. Keep the project on Spark without linking billing. Download your own `GoogleService-Info.plist` into `.private/`; do not use the creator's configuration.
3. Copy `ConfigExamples/VisionLensEnvironment.example.plist` to `.private/SourceReviewEnvironment.plist`. Set `ApprovedProjectID` to your project ID, `SourceReviewApproved` and `ConnectionApproved` to true. To enable deliberate cloud checks during the judging window, set `CloudImageRequestsApproved` and `JudgingAccessApproved` to true, `CloudAccessMode` to `judging`, `MaximumImageRequests` to `0`, `GeminiModel` to `gemini-3.5-flash-lite`, and `JudgingAccessExpiresAt` to `2026-12-16T22:00:00Z`. This does not send an image automatically; each send still needs the preview and explicit tap. Free-service availability and limits apply. Leave cloud approval false if you only want local functions.
4. Replace the team/bundle placeholders below. Build using your signed-in Xcode account:

~~~sh
xcodebuild -project VisionLens.xcodeproj -scheme VisionLens -configuration Debug \
  -destination 'generic/platform=iOS' -derivedDataPath .build/SourceReview \
  -clonedSourcePackagesDirPath .build/SourcePackages \
  -disableAutomaticPackageResolution -skipPackageUpdates \
  VISIONLENS_BUILD_PROFILE=source-review \
  VISIONLENS_REVIEW_SWIFT_FLAG=VISIONLENS_SOURCE_REVIEW \
  CODE_SIGN_ENTITLEMENTS= DEVELOPMENT_TEAM=YOUR_TEAM_ID \
  PRODUCT_BUNDLE_IDENTIFIER=YOUR_BUNDLE_ID -allowProvisioningUpdates build
xcrun devicectl device install app --device YOUR_DEVICE_ID \
  .build/SourceReview/Build/Products/Debug-iphoneos/VisionLens.app
~~~

5. Follow [Firebase's debug-provider setup](https://firebase.google.com/docs/app-check/ios/debug-provider) to obtain the locally generated token from your Xcode console and register it in **your project's** App Check settings. Firebase initialization is lazy: opening the camera alone does not initialize it; use Describe with a local candidate to initialize the local session. Keep debug tokens/builds private. Do not paste tokens into this repository, a submission form or testing instructions. Do not disable server enforcement.
6. Run the testing sequence in `Docs/SUBMISSION-DRAFT-EN.md`. No new registration or token exchange against the creator's Firebase project has been performed for this source-review route.

Both the dedicated profile and compilation flag are required. The copy phase also requires a real boolean `SourceReviewApproved=true`, Debug configuration and an empty `CODE_SIGN_ENTITLEMENTS`. The compiler rejects the review flag in Release. The flag is scoped to the app target so SwiftPM keeps its required package definitions. Do not override `SWIFT_ACTIVE_COMPILATION_CONDITIONS` globally.

Twelve dummy-configuration cases exercise these gates and the retained filming/judging/default profiles:

~~~sh
python3.11 Tests/BuildProfileChecks.py
~~~

## Verification and retained work

Tests/ReviewChecks.swift verifies crop pixels, missing boxes, cancellation, configuration gates, cloud response validation, and grounded summaries without network calls or photo files. VisionLensUITests exercises actual simulator UI using an explicitly synthetic fixture. Samples are not detector or AI evidence.

The quality pass adds Tests/BudgetChecks.swift for persistent request accounting and safe network-error classification. Sixteen existing logic checks and six budget/error checks passed. Seven UI scenarios passed on each of the small and large simulators, including loading/cancel, error recovery, completion/new frame, background dismissal and Korean accessibility-sized text. Synthetic previews cannot call real AI, including when private trial configuration is present. Release excludes the sample implementations and launch options.

Build 8 includes the adopted license and pinned third-party notice texts in the app bundle; all sixteen resource files match the source documents.

The access-policy pass adds seven checks covering the single-request top-up, judging approvals, the exact expiry boundary, malformed/overlong deadlines and model scope. All 29 offline logic/budget/policy checks and nine UI scenarios per simulator size passed. The extra UI states use a clearly synthetic clock and cannot send images. Build-profile copying was also checked with dummy data against wrong, missing and mismatched environments.

Run the offline checks from this directory:

~~~sh
mkdir -p .build
xcrun swiftc -D DEBUG VisionLens/L10n.swift VisionLens/AIConfiguration.swift \
  VisionLens/AnalysisFailure.swift VisionLens/AnalysisOrigin.swift \
  VisionLens/OnlineCheckResult.swift VisionLens/MockOnlineReanalysis.swift \
  VisionLens/FrozenFrame.swift VisionLens/SnapshotDetection.swift \
  VisionLens/ReanalysisTarget.swift VisionLens/CloudAssessment.swift \
  VisionLens/SummaryInput.swift Tests/ReviewChecks.swift -o .build/review-checks
.build/review-checks
xcrun swiftc -D DEBUG VisionLens/L10n.swift VisionLens/AnalysisFailure.swift \
  VisionLens/ImageRequestBudget.swift Tests/BudgetChecks.swift -o .build/budget-checks
.build/budget-checks
xcrun swiftc -D DEBUG VisionLens/L10n.swift VisionLens/AnalysisFailure.swift \
  VisionLens/AIConfiguration.swift VisionLens/ImageRequestBudget.swift \
  Tests/AccessPolicyChecks.swift -o .build/access-policy-checks
.build/access-policy-checks
~~~

The existing camera, 90-category model, and single-frame mock prototype were retained. Nov 30 work adds actual Firebase session code, App Attest integration, English/Korean review, output validation, send gating, background dismissal, reproducible SDK preparation, and tests. AI coding assistance was used. See Docs/VERIFICATION.md for current evidence and limitations.

## Rights and privacy

The model identifies itself as an Ultralytics YOLOe-11m export under AGPL-3.0. It matches the retained local export byte-for-byte. ModelTools contains its exporter, category prompts, and saved prompt embeddings. Docs/THIRD-PARTY-NOTICES.md tracks redistribution questions.

The VisionLens application source is licensed under the GNU Affero General Public License, version 3 only (SPDX: AGPL-3.0-only). See [LICENSE](LICENSE). Third-party software and models retain their respective terms and notices; this grant does not relicense them or the Apple system model. The source and model reproduction materials follow this full-source route. See Docs/THIRD-PARTY-NOTICES.md for retained upstream terms.

Camera frames stay in memory. Closing before Send transmits no image; closing after sending cannot recall the request. VisionLens does not save the original. Google processes the confirmed image under its own terms, and free-tier content may be used to improve its products. Firebase/App Check can exchange service metadata. Validate with ordinary objects, without private photographs or confidential material. This is everyday object assistance, not safety-critical identification.
