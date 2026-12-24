# AFTERGLOW 4 — Warm Memory Reed Studio
**Version 4.0 | REAPER JSFX Instrument (Stereo)**

**English** | [Español](README.es.md)  
[![Support on Ko-fi](https://img.shields.io/badge/Support-Ko--fi-FF5E5B?style=flat-square&logo=ko-fi&logoColor=white)](https://ko-fi.com/paranoidaudio)

<p align="center">
  <img src="../images/Afterglow.png" alt="AFTERGLOW 4 — Warm Memory Reed Studio" width="850">
</p>

---

**AFTERGLOW 4** is a zero-latency, stereo JSFX reed and memory-keyboard synthesizer built natively for REAPER. Powered by 28 real-time synthesis models, up to 4 simultaneous layers (`Single`, `Dual`, and `XY Quad` with bilinear morphing), 288 level-calibrated factory presets across 33 banks, optional coloration stages (`Tape`, 12-band chromatic `Resonance`, and `Grain Cloud`), and a built-in stereo Echo + FDN Room reverb, it delivers warm, organic reed textures with a fully bilingual (`EN` / `ES`) scalable interface.

---

## Installation & Requirements

### Requirements
- **DAW:** REAPER (Windows, macOS, or Linux) with standard JSFX support.
- **Dependencies:** None. Pure real-time EEL2 synthesis with no external audio samples or third-party libraries.
- **I/O:** MIDI input (`in_pin:none`) → Stereo audio output (`Left`, `Right`).

### Step-by-Step Installation
1. Download and extract `Afterglow_v4_0.jsfx`.
2. In REAPER, open **Options → Show REAPER resource path in explorer/finder...**
3. Open the `Effects` folder (you may place it inside a subfolder such as `Effects/Instruments/`).
4. Copy `Afterglow_v4_0.jsfx` into that folder.
5. In REAPER, open the **FX Browser**, press **F5** (or rescan FX), and search for `AFTERGLOW 4`.
6. Insert it on a MIDI-armed track with monitoring enabled.

---

## Signal Flow & Workflow

```text
MIDI Input (Ch 1-16: Notes, Pitch Bend +/-2 st, CC1*, CC11, CC64, CC120/123)
   │
   ▼
[ 28 Synthesis Models ] ──► Layers: Single (16v) | Dual (32v) | XY Quad (64v)
   │                        Bilinear Morphing (Morph X / Morph Y, 22 ms smooth)
   ▼
[ Polyphonic Energy Scaling ] + [ Patch Makeup (slider28, calibrated per preset) ]
   │
   ▼
[ Optional Coloration ] ──► Resonance (12-band C3-B3) ─► Tape (Wow/Flutter/Sat) ─► Grain Cloud (3 Hann)
   │
   ▼
[ Tone (1-pole LPF) ] ──► [ Cross-Stereo Echo (173/239 ms) ] ──► [ 4-Line FDN Room Reverb ]
   │
   ▼
[ Master Trim (Fixed) ] ──► [ Sample-Peak Limiter (+/-0.90) ] ──► Stereo Out (L / R)
```
*\*CC1 Mod Wheel modulates vibrato (4.8 Hz) and tremolo on models 14–27.*

---

## Key Features

- **28 Real-Time Synthesis Models (`0–27`):**
  - *Family 1 (`0–13`):* Classic Chebyshev harmonic models with sub-octave warmth and sine air layer (`Reed Keys` through `Reed Brass`).
  - *Family 2 (`14–27`):* Breath-infused reed/pipe models with bandpass air noise, formants, and CC1 Mod Wheel expression (`Hall Reed Soft` through `Evening Reed`).
- **Multi-Layer Engine & XY Morphing:** Switch between `Single` (16 voices), `Dual` (32 voices, A↔B), and `XY Quad` (64 voices, A/B/C/D) with real-time XY pad morphing.
- **288 Factory Presets (33 Banks):** 168 `Single` presets (28 model banks × 6 variations) and 120 `Dual` / `XY Quad` presets (5 blend banks × 24 presets), each with calibrated `Patch makeup`.
- **Fixed `Master trim`:** Output trim stays locked when browsing presets, using `INIT`, `A/B`, or `UNDO`.
- **Bilingual UI & Backward-Compatible Persistence:** Instant `EN` / `ES` switching in the top tab bar; `@serialize` stores language, active tab, `HOST PARAMS` visibility, `UNDO`, and `STORE A` state without breaking older v4.0 projects.

---

## Main Controls Overview

| Tab / Section | Key Controls |
| :--- | :--- |
| **Top Bar** | `<` / `>` Preset nav, 33-bank Preset Menu, `STORE A`, `A/B`, `UNDO`, `PANIC`, `INIT` |
| **INSTRUMENT** | `Attack`, `Release`, `Warmth`, `Keys`, `Air`, `Drift` |
| **SPACE / TONE** | `Chorus`, `Spread`, `Room`, `Room Size`, `Tone` |
| **MODEL / HALO** | `Model` (Layer A), `Halo`, `Texture`, `Body`, `Space Decay`, `Echo` |
| **LAYERS / XY** | `Layers` (`Single`/`Dual`/`XY Quad`), `Model B/C/D`, interactive `XY Pad` (`Morph X`/`Y`), `Tape`, `Resonance`, `Grain Cloud` |
| **Bottom Bar** | `OUTPUT / PEAK` meter, `LIMIT` indicator, fixed `Master trim` fader |
| **? HELP & Display** | `SOLO FOCUS` button (dries out envelopes/space for solo lines), `HOST PARAMS` toggle, `? HELP`, `EN` / `ES` |

---

## Shortcuts & Interaction

- **Drag vertically (knobs) / horizontally (Master trim):** Adjust parameter value.
- **`Ctrl` + Drag:** Fine adjustment (`5×` precision).
- **Mouse Wheel:** Stepped increments (`Ctrl` + Wheel = 1 minimum step).
- **Right-Click on any control:** Reset to default value.
- **XY Pad (`LAYERS / XY`):** Drag horizontally (`Morph X`) and vertically (`Morph Y`, active in `XY Quad`).
- **Host Transport Stop:** Automatically silences all active voices.

---

## Technical Notes & Precautions

- **Latency (PDC):** `0 samples`.
- **Sample-Peak Limiter (Not True Peak):** Fixed ceiling at `±0.90` (`≈ -0.915 dBFS`) with no lookahead. Protects internal headroom but does not guarantee True Peak (`dBTP`) or LUFS compliance.
- **Output Meter:** Measures sample peak (`200 ms` decay), not RMS or LUFS loudness.
- **Synthetic FDN Reverb (Not IRs):** Uses a 4-line orthogonal FDN with 2 allpass diffusers. Avoid automating `Room Size` during continuous playback, as changing delay lengths clears the reverb/echo buffers.
- **Mod Wheel (CC1):** Active on models `14–27`; has no audible effect on models `0–13`.
- **CPU Usage in `XY Quad`:** Running up to 64 voices alongside `Resonance`, `Tape`, and `Grain Cloud` increases CPU load; monitor performance during dense sustained passages.