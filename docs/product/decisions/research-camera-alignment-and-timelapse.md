---
status: done
type: research
blocked_by: []
---

# Research: On-Device Guided Camera Alignment & Timelapse Export

## Question

What native on-device APIs exist on iOS (SwiftUI / UIKit / AVFoundation / Vision / CoreMotion / CoreHaptics) and Android (CameraX / SensorManager / MediaCodec) to:
1. Guide a user to match a `Baseline` camera angle using a semi-transparent ghost overlay, tilt/heading brackets, and haptic lock feedback.
2. Perform optional post-capture image alignment on-device (`VNHomographicImageRegistrationRequest` / `VNTranslationalImageRegistrationRequest` on iOS, and practical Android equivalents—or whether ghost + haptics alone is sufficient for leafy, growing plants!).
3. Generate and export a shareable `Timelapse` video (MP4) or before-and-after image locally on-device with zero backend.

## Resolution

Findings captured in [camera-alignment-and-timelapse.md](../../research/camera-alignment-and-timelapse.md).

- **Live guidance + haptics** is 100% native on both platforms (`AVCaptureSession` + `CMMotionManager` + `CoreHaptics` on iOS; `CameraX` + `SensorManager` + `VibrationEffect` on Android) with shared tolerance logic in `:shared`.
- **Post-capture alignment** exists on-device in iOS Vision (`VNHomographicImageRegistrationRequest`), has no drop-in Android equivalent, and depends on visible background landmarks as foliage grows.
- **On-device MP4 `Timelapse` export** works via `AVAssetWriter` (iOS) and `MediaCodec` + `MediaMuxer` with `COLOR_FormatSurface` and multiple-of-16 dimensions (Android).

