# Tidal Layers — Ambient Layer Designer (v1.8.5)
**Platform:** REAPER JSFX (`Tidal_Layers.jsfx`) | **Audio I/O:** Stereo (2 in / 2 out) | **Dependencies:** None

**English** | [Español](README.es.md) &nbsp; [![Support / Donate](https://img.shields.io/badge/Support-Donate-38BDF8?style=flat-square)](https://ko-fi.com/ParanoidAudio)

Tidal Layers is a zero-dependency stereo ambient sound-design and reverberation JSFX plugin for REAPER that combines pitch transposition, a 12-voice granular cloud, tempo-synced slow-speed looping, three reverberation engines (Legacy, 8-path Space HQ, and 16-path Velvet HQ with Acoustic Design), diatonic monophonic harmony, stereo phase protection, and nine post-reverb Space FX inside a single proportionally scaled bilingual interface (`ES / EN`) with Night and Sky themes and a silence-gated 3-mode visualizer.

---

## Installation & Requirements

### Requirements
- **Host:** REAPER (Windows, macOS, or Linux) with built-in JSFX support.
- **External dependencies:** None (no SWS, ReaPack, or `js_ReaScriptAPI` required).
- **Audio / MIDI:** Stereo (`Left` / `Right` in and out); no MIDI input required.
- **Declared latency (PDC):** `0` samples (see Technical Notes for the experimental Vocal OLA layer delay).

### Step-by-Step Installation
1. Open REAPER and go to **Options > Show REAPER resource path in explorer/finder...**
2. Open the **`Effects`** folder (you may create a subfolder such as `Effects/TidalLayers/`).
3. Copy `Tidal_Layers.jsfx` into that folder.
4. Return to REAPER, open the **FX Browser**, and press **`F5`** (or right-click > *Scan for new plugins*).
5. Search for **`Tidal Layers - Ambient Layer Designer`** and insert it on an audio track or reverb send bus (for a send bus, set **Signal Route** to `Reverb only` and **Mix** to `100%`, or click **`SEND / 100% WET`** inside *Space > Acoustic Design*).

---

## Signal Flow & Workflow

```text
Stereo Input (L/R)
  |
  +--> [Input Gain]
         |
         +---------------------------------------------------+ (Dry Path)
         |                                                   |
         v (Wet Path — selectable Signal Route)              |
   [Route: Creative | Natural Voice | Reverb Only]           |
         |                                                   |
         +-- Creative / Natural Voice:                       |
         |     Pitch Engine (Classic / Vocal OLA)            |
         |     + Scale Lock (Root Interval / Mono Audio)     |
         |     + Formant Color (approx.) & Tone Match EQ     |
         |     + Diatonic Harmony (Third / Fifth / Both)     |
         |     + 12-Voice Granular Cloud (Freeze / Reverse)  |
         |     + Half/Quarter-Speed Loop & Stereo Detune     |
         |                                                   |
         +-- Reverb Only: bypasses pitch, grains & loop      |
         v                                                   |
   [Reverb Input De-ess] --> [Reverb Engine]                 |
         |  - Legacy | Space HQ (8-path) | Velvet HQ (16)    |
         |  - Types: Classic, Plate, Room, Shimmer, Reverse  |
         |  - Acoustic Design (6 profiles, ER + Late, 1-3x)  |
         |  - Reverb Freeze & Recursive Shimmer FB           |
         v                                                   |
   [Reverb 3-Band EQ (Low / Mid / High)]                     |
         v                                                   |
   [Reverb Ducking] --> [Volume Shape] --> [Autopan]         |
         v                                                   |
   [Post-Reverb Space FX (9 types: Echo, Ping Pong, Chorus,  |
    Tape Wow, Spring Color, Diffused Echo, Pulse, Swell,     |
    Gated Tail)]                                             |
         v                                                   |
   [Wet HP / LP Filters] --> [Stereo Width & Safe Wet]       |
         |                                                   |
         +-----------------------+---------------------------+
                                 v
                     [Dry / Wet Mix (0-100%)]
                                 v
                 [Safe Output Guard & Mono Check]
                                 v
                         [Output Gain (dB)]
                                 v
                        Stereo Output (L/R)
```

---

## Key Features & Controls Summary

### Core Architecture & Interface (`v1.8.5`)
- **8 Interface Views:** `MAIN`, `GRAIN / KEY`, `SPACE` (with `ACOUSTIC DESIGN` and `STEREO / SPACE FX` subpages), `VOICE`, `NOTE MONITOR`, and `DETAIL / USER`, plus an integrated `? MANUAL` overlay.
- **200 Factory Presets + 4 User Slots:** Organized across 24 banks (Standard, Liminal spaces, Shoegaze atmosphere, Vocal spaces, Studio and Rooms, Halls and Stages, Churches and Stone, Chambers and Plates, Vocal Mix, Giant Spaces, Instruments and Mix, Experimental and Cinema, Mono Safe Mix, Echo and Space, Ping Pong Worlds, Chorus and Dream, Tape and Wow, Spring and Resonance, Diffused Echoes, Rhythmic Atmospheres, Swells and Gates, Shoegaze Motion, Vocal Production, and Otherworldly Cinema), plus `GENERATE` for bank-aware variation creation.
- **Silence-Gated 3-Mode Central Visualizer:**
  - **WAVES:** 14×14 3D isometric water-wave mesh driven by real L/R audio, grain impulses, surge, reverb, and ducking; automatically settles to stillness with zero floating particles when playback is paused or output drops below ~-62 dBFS.
  - **FIELD:** Real-time L/R M/S goniometer with output correlation meter (`Rho`).
  - **CLOUD:** Live 12-voice granular cloud plot (stereo pan vs. grain lifecycle) with active ducking bar and flanking L/R level meters.
- **Night-First Dual Theme & Uniform Scaling:** Opens in **NIGHT** (dark ocean slate) by default with instant toggle to **SKY** (matte sky blue). Native `@gfx 2200 1480` initial window with uniform proportional letterboxed scaling at any host window size.
- **Workflow & Session Persistence:** Instant `STORE A` / `A/B` comparison, `UNDO / REDO` (with preset memory), bilingual `ES / EN` switch, host slider toggle (`SHOW / HIDE HOST PARAMS`), full project persistence via `@serialize` (backward compatible with `v1.8.0`–`v1.8.5`), and cross-instance session sync via `gmem=TidalLayersState` (language, theme, display mode, host parameter visibility, and User Slots 1–4).

### Main Controls Overview (64 Host Sliders + Virtual Controls)
| Section / Tab | Main Parameters |
|---|---|
| **MAIN** | `Octave`, `Pitch`, `Grains`, `Length`, `Trigger`, `Clock`, `Division`, `Surge`, `Reverb`, `Decay`, `Reverb Type`, `Volume`, `Shape`, `Volume Sync`, `Speed`, `Loop`, `Smooth`, `Autopan`, `Pan Sync`, `Width`, `Mix`, `HP`, `LP`, `Input`, `Output` |
| **GRAIN / KEY** | `Freeze`, `Reverse`, `Detune`, `Rev Time`, `Scale Lock`, `Key`, `Scale` |
| **SPACE** | `Engine` (`Legacy / Space HQ / Velvet HQ`), `Predelay`, `Diffusion`, `Brightness`, `Motion`, `Shimmer FB`, `Ducking`, `Release` |
| **ACOUSTIC DESIGN** | `Acoustic Profile` (6 rooms + Legacy geometry), `Size`, `Early Mix`, `HF Decay`, `LF Decay`, `Early Width`, `Tail Scale` (`1x`–`3x`, up to `45 s` nominal) |
| **STEREO / SPACE FX** | `Stereo Mode` (`Legacy / Safe Wet / Safe Output`), `Mono Bass`, `Corr. Target`, `Mono Check`, `Post-Reverb Effect` (9 FX), `FX Amount`, `FX Time`, `FX Feedback` |
| **VOICE** | `Signal Route`, `Pitch Layer`, `Tone Match`, `Pitch Window`, `Diatonic Harmony`, `Harmony Mix`, `Pitch Algorithm` (`Classic / Vocal OLA`), `Natural Vocal Start` |
| **NOTE MONITOR** | `Monitor`, `Chroma`, real-time `IN / Expected / WET` pitch readout and 12-pitch-class Chroma bar graph |
| **DETAIL / USER** | `Rev Low / Mid / High EQ` with live response plot, `Reverb Freeze`, `Formant Color`, `De-ess`, `Stereo Detune`, `Detune Mix`, `Save / Load User Slot 1–4` |

### Mouse & Control Shortcuts
| Interaction | Action |
|---|---|
| **Left-drag vertically** on any knob | Adjust parameter value |
| **Hold `Ctrl` or `Shift` + drag** | Fine precision adjustment (`0.2×` speed) |
| **Mouse wheel** over knob or `xctl` bar | Increment / decrement by parameter step |
| **Right-click** on any knob, menu, or Stereo/FX control | Reset parameter to its factory default value |
| **Click central visualizer** or `WAVES / FIELD / CLOUD` | Switch visualizer mode |
| **`STORE A` / `A/B` / `UNDO`** | Capture snapshot A, compare A/B, or toggle Undo/Redo |
| **`<` / Preset Name / `>` / `GENERATE` / `RESET`** | Browse 200 presets + 4 User Slots, generate variations, or reset to `Octave Halo` |

---

## Technical Notes & Honest DSP Precautions
- **Latency (PDC):** `0` samples declared (`pdc_delay` is not set). When **Pitch Algorithm** is set to `Vocal OLA` (experimental), the pitch-shifted layer introduces an approximate **~55 ms** internal delay; keep `Classic` for tight phase alignment or use `Vocal OLA` on monophonic sustained vocals.
- **Acoustic Design vs. Convolution IRs:** Acoustic profiles (`Small room` through `Plate`) use synthetic multi-tap early reflections and an algorithmic 16-path `Velvet HQ` FDN—not recorded impulse responses (IRs). `Velvet HQ` is required for Acoustic Design and automatically enabled when selecting an acoustic profile.
- **Monophonic Detection Limits:** `Scale Lock (Mono Audio)`, `Diatonic Harmony`, `Vocal OLA`, and `Note Monitor` assume a single stable monophonic note. Polyphonic chords, heavy percussion, or dense reverb tails cannot be reliably pitch-tracked.
- **Tone Match & Formant Color:** `Tone Match` applies adaptive spectral EQ (it does not perform exact formant extraction/preservation); `Formant Color` is an approximate spectral envelope shift.
- **Chroma Spectrum:** Displays measured FFT peak energy per pitch class (`C` through `B`); natural harmonics and earlier grains can illuminate notes outside the target scale.
- **Stereo Safety (`Safe Wet` / `Safe Output`):** Limits excessive Side energy relative to Mid based on `Corr. Target` and applies progressive `Mono Bass` high-passing on the wet Side channel. It does not alter Mid energy or compensate for external widening placed downstream.
- **Scale Lock Interactions:** Enabling `Scale Lock` automatically disables `Grain Detune`, `Stereo Detune`, and pitch modulation in `Chorus` / `Tape Wow` Space FX to keep pitch quantized.
- **Memory & Window Sizing:** Uses `8,669,826` floats out of `options:maxmem=10000000`. Initial window hint is `@gfx 2200 1480`; REAPER JSFX cannot programmatically resize host windows across instances without external extensions, so save an FX Chain if you prefer a custom starting window size.
