# VisionLens — submission notes and testing

Public source-review notes. The [Devpost entry](https://devpost.com/software/visionlens) was submitted on November 30, 2026. The [two-minute English video](https://youtu.be/o-qWYeicFyk) is public.

## Description

See familiar objects on your iPhone, and ask for a second look only when you choose.

Fixed-category local detectors are fast, but can miss an object or give it the wrong name. VisionLens makes that boundary visible. Local boxes remain local. For a second look, the user freezes one frame, previews an object crop or the full frame, and explicitly sends it for a separate online check.

Firebase AI Logic calls Apple Foundation Models with the detector's candidate text for a short spatial overview. Validated IDs keep the description grounded in existing candidates. A separate, fresh Firebase session calls Gemini only for a confirmed image. App Check uses App Attest before Firebase initialization.

The owner gives October 25, 2026 as the development start date. VisionLens is entered as an existing project. The retained baseline includes the camera pipeline, bundled Core ML detector and category set, local boxes, and an early single-frame review prototype. Work on November 23–30 adds real Firebase AI Logic sessions for Apple Foundation Models and Gemini, App Check, validated output handling, explicit one-image send/cancel gates, English/Korean review screens, review-state recovery, reproducible checks, and an opt-in source-review Debug profile. AI coding assistants were used. Third-party model/software ownership is not claimed.

Application source license: AGPL-3.0-only, with third-party licenses and notices retained. The source and model reproduction materials follow this full-source route.

## Recorded evidence

- Physical candidate: 0.5.0(4), paired iPhone 18 Pro Max / iOS 27.2.1. The owner confirmed a pencil box and a stable pencil label. The owner also confirmed boxes/names and the on-device description with airplane mode enabled and Wi-Fi off; Wi-Fi was restored afterward. Repeated and sustained-use checks remain pending.
- Apple Foundation Models through Firebase: user-provided physical result screen shows ‘Center: possibly pencil’. The Release code awaits the system-only Firebase session and validates candidate IDs before rendering. This is manual UI runtime evidence, not a raw model/API trace or proof of image re-identification.
- Protected request path: a real Gemini result succeeded with App Check enforced before and after, using the signed App Attest configuration. Raw token exchange was not collected.
- Real manual comparisons: the pencil online result names the object and describes its visible details; the owner reports that online AI identified a car key that local detection could not adequately identify. The owner specified changing local labels for the car key and a wrong local category for a blank Post-it, which online AI identified as a sticky note pad. These are single-session manual observations, not an accuracy benchmark. Towel/pencil-holder tests were not performed.
- Public licensed source: [keiD5/visionlens-hybrid-2026](https://github.com/keiD5/visionlens-hybrid-2026). [Public video](https://youtu.be/o-qWYeicFyk) and [submitted entry](https://devpost.com/software/visionlens) are available. The source-review build compiles; another-account runtime remains unverified.

Candidate 0.5.0(8) adds the approved one-request filming top-up and a separate free-tier judging-access window ending December 17, 2026 at 07:00 KST. All 29 offline checks and nine synthetic UI scenarios per device size passed. Filming and judging packages share the same application code but use different private access policies. The owner confirmed the build-7 live/allowance/return flow. Build 8 adds bundled license notices with unchanged Swift code. Fresh physical-camera filming and another-account runtime remain unverified. The disclosed Simulator video is public and the entry is submitted; earlier object observations remain attributed to builds 4/5.

## Judging focus

The official criteria have equal weight. Demonstrate each with observed behavior:

| Criterion | VisionLens evidence to show |
|---|---|
| Technological implementation | Real Firebase AI Logic system-model response offline, followed by the separately chosen protected Gemini path. |
| Design | Preview the exact crop/full frame, cancel before sending, keep result provenance separate, prevent accidental completed-image resend, and return to the camera. |
| Potential impact | A concrete everyday desk task: a stable pencil candidate versus changing car-key names or a sticky note pad misnamed by fixed local categories. No broad accuracy or accessibility-effectiveness claim. |
| Quality of the idea | Make the local detector's limits visible and let the person decide when an online second look is useful. |

Source: https://firebasehybridaihackathon.devpost.com/rules. The Devpost invitation emphasizes on-device processing with cloud assistance; these four equally weighted criteria come from the official rules.

Do not replace any of these with a simulator fixture or mock.

## Earlier physical-filming plan — not the selected video

| Time | Real footage | English narration |
|---|---|---|
| 0:00–0:20 | iPhone with ordinary desk objects | “VisionLens keeps the camera useful offline.” |
| 0:20–0:50 | Airplane mode and actual boxes | “These are local candidates. A model score is not a guarantee.” |
| 0:50–1:20 | Actual on-device description | “Firebase AI Logic calls Apple Foundation Models with text. The photo stays here.” |
| 1:20–2:00 | Real miss, freeze, crop/full selection, explicit Send | “For a second look, I choose exactly one image.” |
| 2:00–2:25 | Actual Gemini result separately | “The online check does not rewrite the local boxes. It can be uncertain.” |
| 2:25–2:40 | Return to camera; real limitations | “Offline detection and a deliberate online second look, with the user in control.” |

This earlier plan is separate from the selected Simulator video. Public source, the published video and the submitted entry are linked above.

## Earlier spoken draft — not the selected video

“VisionLens helps identify everyday objects without a constant internet connection.

The camera runs a bundled local detector. Its boxes show candidates, not guaranteed answers. Here I turn on airplane mode and switch off Wi-Fi. The pencil still has a box and a name.

For a short overview, I choose Describe. Firebase AI Logic calls Apple Foundation Models with candidate names and positions as text. The image stays on this iPhone.

A fixed category list has limits. In our manual checks, a car key received changing local names. A sticky note pad was mistaken for another category.

When I want a second look, I freeze one frame and choose a crop or the full frame. I review the exact image before I send it. Gemini returns a separate online check. It does not rewrite the live local boxes.

This result identified the object and described visible details. It can also be uncertain. App Check protects the Firebase request path.

After the check, I return to a new camera frame. The app prevents an accidental repeat of a completed image and shows the remaining allowance. Closing before Send sends no image. A request that has already been sent cannot be recalled.

VisionLens makes local detection useful, makes its limits visible, and leaves the decision to ask online AI with the user.”

## Selected demonstration and limits

The selected demonstration is a reviewed 120-second video with English onscreen text and a published English subtitle track. It records actual Simulator review interactions and bundled Core ML inference on a labeled AI-generated photograph. Both AI actions are disabled in that walkthrough, and part of the recorded interaction is slowed for readability. The video separates earlier owner-reported physical checks from the generated-input walkthrough. It contains no newly recorded physical-camera, Gemini or Foundation Models response. Its extra generated-input harness/image files are not included in this published checkout.

Do not use Device Hub View Screen for live-camera filming because it conflicts with sensor access. Plan direct iPhone screen recording instead. The original three-object cloud trial is complete. One additional ordinary-object image was approved for filming. The subsequent device read found all four allowances used; the last result is awaiting owner confirmation. Preserve the counter and do not send another image or retry a dispatched failure without a new bounded approval. Device Hub View Screen must stay off.

The video is public on YouTube and the Devpost entry is submitted. The older filming storyboard and spoken draft above are retained as plans, not descriptions of footage in the selected video. Another-account source installation/runtime remains unverified. No new real-image request or external test-build distribution was performed for this video.

## Submission fields — editable draft

**Project title:** VisionLens

**Tagline:** Offline object candidates, with an online second look you control.

**Inspiration**

A fast local detector can give a useful answer and still have a limited vocabulary. A car key may receive changing names; a sticky note pad may be mistaken for another category. VisionLens lets the person review those limits and choose when an online check is worth sending a photo.

**What it does**

The iPhone camera draws local boxes and candidate names without requiring an internet connection. For a short overview, Firebase AI Logic calls Apple Foundation Models with candidate names and positions as text. For another look at an object, the person freezes one frame, selects a crop or the full frame, reviews it, and explicitly sends that image to Gemini. Online results have their own provenance and do not replace the live local boxes.

**How it was built**

The existing Swift iOS app combines AVFoundation, Vision and a bundled Core ML detector. The submission-period integration adds Firebase AI Logic system-only and Gemini-only sessions, App Check with App Attest, structured response validation, English/Korean review screens and request-state handling. AI coding assistants were used. Existing work and third-party model/software are disclosed in the repository notices.

**Challenges**

The local model's category list does not include a dedicated car-key or sticky-note label. A detector score is not a calibrated probability of being right. The app therefore keeps local candidates separate from the online response and validates on-device summary IDs against the frozen detections. The quality pass also handles cancellation, background dismissal, persistent trial accounting and accidental resend after completion.

**Accomplishments supported by evidence**

The owner confirmed a stable pencil candidate and on-device description with airplane mode enabled and Wi-Fi off. Manual online checks identified a pencil, a car key with unstable local names and a blank sticky note pad with a wrong local category. The unchanged implementation passed 29 offline logic/budget/access-policy checks and nine synthetic UI scenarios on each of two screen sizes; candidate build 8 also passes bundled-notice and signed Release checks. These are individual manual observations and software checks, not a measured recognition benchmark.

**What was learned**

Hybrid AI needs a clear handoff that people can understand: what the local detector proposed, exactly what image will leave the device, and where the new answer came from. A useful on-device text feature should work with the evidence the detector actually has, rather than claim to see the image again.

**Next steps**

Measure repeated recognition and label stability under varied distance and lighting, complete sustained-use and accessibility checks, and evaluate category coverage before changing the detector. The licensed source and disclosed English video are public; another-account source installation/runtime remains unverified.

**Built with:** Swift, UIKit, SwiftUI, AVFoundation, Vision, Core ML, Ultralytics YOLOe, Firebase AI Logic, Apple Foundation Models, Gemini, Firebase App Check, App Attest, Xcode, XCTest.

## Testing instructions — source-review route

Source-based testing instructions are available in the [public repository](https://github.com/keiD5/visionlens-hybrid-2026#source-review-without-app-store-distribution). The optional Debug source-review route compiles and requires the reviewer's own private Firebase setup. A hosted or preinstalled test build is not supplied, and another-account installation remains unverified. App Store launch and TestFlight are not mandatory contest steps. The free-tier judging policy through December 17, 2026 at 07:00 KST is approved and prepared; the original trial is complete and the separate single filming allowance is not judging access. A source build with AI configuration disabled is not presented as working full-feature judging access. Do not include service keys or private configuration in these instructions.

Requirements: a supported physical iPhone with Apple Foundation Models available, Apple Intelligence enabled and the on-device model ready. Local camera detection supports iOS 16+, but the on-device generative feature requires iOS 26+ and supported hardware. Use the English app UI and ordinary objects without confidential text or personal information.

1. Follow the public README source-review setup, install your signed build and open VisionLens. Allow camera access. Confirm a live preview; keep Device Hub screen interaction stopped.
2. Place a pencil on a plain surface. Observe a box and candidate name. Enable airplane mode and turn Wi-Fi off; verify local boxes still update.
3. Tap **Describe**. Review the frozen frame, then tap **Summarize on iPhone**. The resulting **On-device summary** describes local candidate names and positions. It does not verify the names from the photograph.
4. Tap **New camera frame** or **Close** and verify that the live camera resumes. Restore the network connection.
5. With the final approved judging policy active, show a car key or blank sticky note pad. Record the local name or missing box. Tap **Check with AI** and review the object crop or **Full frame**. Closing at this point sends no image.
6. For an intentional online check, confirm the exact preview and tap **Send this one image** once. Read the separate **Online check** result; it may be uncertain. A dispatched request cannot be recalled, including if you choose **Stop waiting**.
7. After a successful check, confirm that **Check complete** is disabled and the area cannot be changed. Tap **New camera frame** to resume local detection. The online result does not rename the live local boxes.

Do not expect universal recognition: the bundled model has 90 fixed categories. The observed pencil/car-key/sticky-note cases are not guaranteed outcomes for every design, distance or lighting condition. Offline cold start, sustained use and a full VoiceOver task audit remain unverified.
