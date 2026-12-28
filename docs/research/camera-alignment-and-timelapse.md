# Research: On-Device Guided Camera Alignment & Timelapse Export

**Date:** 2026-12-27  
**Ticket:** [research-camera-alignment-and-timelapse.md](../product/decisions/research-camera-alignment-and-timelapse.md)

## Summary

Offshoot's signature camera loop—**semi-transparent `Baseline` ghost overlay + tilt/heading brackets + haptic lock feedback + on-device MP4 `Timelapse` export**—is 100% achievable on-device with native iOS and Android APIs and zero backend. Post-capture perspective warping (`VNHomographicImageRegistrationRequest`) is built into iOS Vision, while Android lacks a drop-in equivalent—making **live ghost + sensor/haptic guidance** the highest-leverage core for both platforms, with optional iOS Vision micro-alignment as a focused prototype spike.

---

## Platform API Mapping

| Capability | iOS (Swift / Native) | Android (Kotlin / Native) | Shared KMP (`:shared`) |
| :--- | :--- | :--- | :--- |
| **Live Camera + Ghost Overlay** | `AVCaptureSession` + `AVCapturePhotoOutput` behind SwiftUI ghost `Image` + bracket HUD | CameraX `Preview` + `ImageCapture` behind Compose ghost `Image` + bracket HUD | Stores `Baseline` file path & target orientation metadata |
| **Orientation & Angle Matching** | `CoreMotion` (`CMMotionManager.startDeviceMotionUpdates()` → `attitude` pitch/roll/yaw) | `SensorManager` (`Sensor.TYPE_ROTATION_VECTOR` → `getRotationMatrixFromVector` + `getOrientation`) | Shared tolerance comparison logic (`AlignmentGuidance` state: tilt up/down/left/right/locked) |
| **Haptic Feedback** | `UIImpactFeedbackGenerator` / `UINotificationFeedbackGenerator` (or `CoreHaptics` for progressive ticks) | `HapticFeedback` / `Vibrator` (`VibrationEffect.createPredefined`) | Triggered on state transitions from shared `AlignmentGuidance` |
| **Post-Capture Alignment (Optional)** | Vision `VNTranslationalImageRegistrationRequest` (X/Y shift) or `VNHomographicImageRegistrationRequest` (3×3 warp applied via Core Image `CIPerspectiveCorrection` / Metal) | No built-in Vision equivalent; requires OpenCV or sensor-matrix `Canvas`/`OpenGL` transform | Stores optional aligned file path alongside raw original |
| **On-Device Timelapse MP4 Export** | `AVAssetWriter` + `AVAssetWriterInputPixelBufferAdaptor` with explicit `CMTime` per frame | `MediaCodec` (`video/avc`, `COLOR_FormatSurface`) + `MediaMuxer` (`MUXER_OUTPUT_MPEG_4`) | Supplies ordered `Snapshot` list + target FPS/dimensions |

---

## Key Technical Findings & Gotchas

1. **Why Live Guidance + Haptics Matters Most for Plants:**
   - Vision homographic alignment works by matching visual features between the `Baseline` and new `Snapshot`. Because plants grow, bloom, and drop leaves over weeks, visual registration relies on **stable background features** (pot rim, windowsill, fence, garden edging).
   - Guiding the user into a close match *at capture time* (semi-transparent ghost + gentle tilt/roll brackets + haptic "lock" when within ±3–5°) produces great results even when foliage changes dramatically—and avoids uncanny warping artifacts.
2. **Run Vision Alignment Off the Main Thread (iOS):**
   - `VNImageRequestHandler.perform(...)` is compute-heavy and must run on a background queue. Vision computes the transform matrix (`warpTransform`), which must then be applied separately via Core Image (`CIPerspectiveCorrection`), vImage, or Metal.
3. **Android `MediaCodec` + `MediaMuxer` Gotchas:**
   - **Resolution multiples:** Many Android hardware H.264 encoders require width and height to be **multiples of 16** (e.g., `1088×1920` or `1080×1920` → safer `1072×1904` or `720×1280` where both divide cleanly by 16!). Odd dimensions can crash or silently corrupt output.
   - **Surface input avoids YUV color corruption:** Feeding bitmaps onto `MediaCodec.createInputSurface()` via EGL avoids manual YUV420 color-plane bugs (green/purple tint).
   - **Presentation Timestamps (PTS):** Compute playback-timeline PTS explicitly (`frameIndex * (1_000_000L / targetFps)` microseconds), never capture wall-clock timestamps.

---

## Primary Sources

- Apple Developer Documentation — Vision `VNTranslationalImageRegistrationRequest`, `VNHomographicImageRegistrationRequest`, and *Aligning Similar Images* sample: [developer.apple.com/documentation/vision](https://developer.apple.com/documentation/vision)
- Apple Developer Documentation — `AVAssetWriter` & `CMMotionManager`: [developer.apple.com/documentation/avfoundation](https://developer.apple.com/documentation/avfoundation)
- Android Developers — CameraX Overview & `MediaCodec` / `MediaMuxer`: [developer.android.com/media/camera/camerax](https://developer.android.com/media/camera/camerax)
