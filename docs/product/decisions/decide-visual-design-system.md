---
status: done
type: prototype
blocked_by: []
---

# Decide: Visual Design System & Senior-Friendly Aesthetic

## Question

What exact visual tokens, typography, and component patterns define Offshoot's **Senior-Friendly Warmth** (inspired by Structured)?

Specifically decide & prototype:
1. Earthy Light Mode (warm parchment/cream surfaces, sage/moss greens, terracotta accents) and Dark Mode (deep moss/charcoal surfaces) color palette meeting WCAG AA/AAA contrast.
2. Rounded typography hierarchy (`SF Pro Rounded` on iOS, rounded Material 3 scale on Android) verified at large Dynamic Type sizes.
3. Tactile vertical timeline card layout for `Planting`s and `Snapshot`s, plus friendly icons/badges distinguishing `Pot`, `Patch`, and `Corner`.
4. iOS 26 Liquid Glass legibility guidelines (including *Reduce Transparency* fallback verification).

## Resolution

Settled through interactive visual prototypes (`Quiet Conservatory` + `Botanical Editorial` + `Classic Tapered Pot & Tall Vine` watermark):

### 1. Color Palette — **Quiet Conservatory**
Subtle, artistic earthy tones so real plant photographs carry the main bursts of color:

| Token | Light Mode | Dark Mode | Role |
| :--- | :--- | :--- | :--- |
| **Paper (`background`)** | `#F5F6F2` | `#131816` | Stone-cream / twilight pine canvas |
| **Card (`surface`)** | `#FCFDFB` | `#1B2220` | Timeline & planting cards |
| **Card Border (Default)** | `#E1E5DC` | `#2A3531` | Subtle card edge |
| **Card Border (`Comfort View`)** | `#A4B0A4` | `#4D615A` | High-clarity border |
| **Surface Tint** | `#E9EDE6` | `#232D2A` | Subtle pills & active default tab tint |
| **Primary (Muted Pine)** | `#3D5A4C` | `#8AB09E` | Primary actions, active tab, watermark stroke |
| **On Primary** | `#F9FBF9` | `#0F1613` | Text/icons on primary fill |
| **Accent (Antique Ochre)** | `#947B50` | `#C4AD82` | Timeline focus markers & warm secondary highlight |
| **Ink (`onBackground`)** | `#1C2621` | `#ECF0EE` | Primary high-contrast text |
| **Muted (`onSurfaceVariant`)** | `#5F6D66` | `#95A49D` | Secondary metadata & inactive icons |

### 2. Typography — **Botanical Editorial**
- **iOS:** Native **New York** (`.fontDesign(.serif)`) for screen titles, card headings, and italic Latin `Species` names; native **SF Pro** for body copy, controls, and tabular dates/temperatures (`0 KB` bundled fonts, full native Dynamic Type).
- **Android:** Bundled **Newsreader** (serif) for headings & italic `Species` names; native system sans-serif (**Roboto**) for body copy and controls.

### 3. Signature Background Art — **Classic Tapered Pot & Tall Vine**
- Single-shade monochrome botanical line-art rendered in the `Primary` stroke color at ~8–9% opacity: a classic tapered terracotta pot (rim + saucer + small base offshoot) anchored cleanly above the bottom navigation bar in the lower-right corner, with a tall climbing vine and curled tendril along the right margin.

### 4. Navigation & Low-Click UX
- **3-Tab Always-Labeled Bottom Bar:** **`Garden`** | **`Snap`** | **`Settings`** using clean monochrome native line icons (SF Symbols on iOS / Material Outlined icons on Android), never colorful emoji or mystery unlabeled icons.
- **Structured-Inspired Vertical Timeline:** Soft cards with generous spacing, photo thumbnails, and subtle monochrome `Pot` / `Patch` / `Corner` indicators.

### 5. Accessibility & **`Comfort View`**
- **Automatic OS Adaptation:** Automatically detects and responds to system accessibility settings (**Dynamic Type / Large Text**, **Increase Contrast**, **Bold Text**, **Reduce Transparency**) so users with enlarged system text get enhanced legibility without configuring anything.
- **Optional In-App `Comfort View` Toggle (Settings):** Framed positively around comfort and outdoor sunlight readability (never labeled "Senior Mode"). Enabling `Comfort View` scales base typography up, applies strong card borders, switches translucent Liquid Glass bars to solid high-contrast surfaces, and renders filled primary active tab pills.

