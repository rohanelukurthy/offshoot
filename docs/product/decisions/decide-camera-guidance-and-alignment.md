---
status: open
type: prototype
blocked_by:
  - research-camera-alignment-and-timelapse
---

# Decide: Guided Baseline Camera, Haptics & Timelapse UX

## Question

Based on [research-camera-alignment-and-timelapse.md](research-camera-alignment-and-timelapse.md), what exact camera guidance, alignment, and `Timelapse` export experience should v1 ship?

Specifically decide & prototype:
1. Ghost overlay of the `Baseline` snapshot (default opacity, slider or toggle) + visual alignment brackets inspired by document/card scanners.
2. Pitch/roll/yaw tolerance thresholds and haptic feedback pattern (subtle ticks as you approach alignment, crisp lock haptic when matched) tuned to feel helpful—not fussy—for older hands.
3. Whether v1 ships **ghost + haptics only** or also runs on-device post-capture alignment (`VNHomographicImageRegistrationRequest` / Android equivalent).
4. Playback & native share formats (before-and-after slider card vs. exported MP4 `Timelapse`).
