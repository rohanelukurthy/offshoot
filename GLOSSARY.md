# Offshoot

The core domain for tracking how indoor plants, outdoor flower beds, and green spaces evolve visually over time.

## Language

**Space**:
A named physical area where a user keeps one or more plantings, such as a living room, patio, or backyard.
_Avoid_: Folder, group, room, zone

**Planting**:
A single tracked plant, flower bed, or green corner observed from a consistent vantage point over time. Each planting has an **Arrangement Style** (`Pot`, `Patch`, or `Corner`) used for friendly UI labels and icons, without changing its underlying identity.
_Avoid_: Scene, spot, subject, item, entry

**Snapshot**:
A single timestamped photograph of a planting, along with optional capture context such as location, local weather, alignment data, and notes.
_Avoid_: Photo, capture, frame, log

**Baseline**:
The reference snapshot for a planting that defines the target camera angle and framing for future snapshots.
_Avoid_: Template, anchor, guide photo

**Species**:
A botanical plant identity (common name, genus, or scientific name) tagged on a planting or snapshot. A single planting—such as a mixed flower bed—may be tagged with multiple species.
_Avoid_: Tag, breed, plant type, category

**Timelapse**:
An animated sequence or before-and-after comparison generated from a planting's chronological snapshots for viewing or sharing.
_Avoid_: Video, reel, slideshow
