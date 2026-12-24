# FRACTURE — Distortion & Rhythm Designer
**v1.1.1 Chaos Edition** | Stereo JSFX Plugin for **REAPER**

**English** | [Español](README.es.md)

[![Support on Ko-fi](https://img.shields.io/badge/Support-Ko--fi-FF5E5B?style=flat-square&logo=ko-fi&logoColor=white)](https://ko-fi.com/ParanoidAudio)

<p align="center">
  <img src="../images/Fracture.png" alt="FRACTURE — Distortion & Rhythm Designer" width="850">
</p>

---

## Overview

**Fracture** is a stereo multi-stage distortion and tempo-synced rhythm designer built natively in JSFX for REAPER. It combines nine nonlinear saturation models, full-band or 3-band multiband waveshaping, FIR oversampling (up to 8x), synthetic amp/cabinet coloration, dynamic drive, bounded feedback fuzz, bitcrushing, and a 16-step glitch sequencer with 16 real-time audio manipulation actions, transient/MIDI one-shot triggering, pattern morphing, and 160 factory presets across 20 banks.

---

## Installation & Requirements

### Requirements
- **DAW:** REAPER (any modern version with standard JSFX support).
- **Dependencies:** None (100% native EEL2/JSFX, zero external libraries or ReaScripts required).
- **Audio I/O:** Stereo (`Left` / `Right` input and output).
- **MIDI (Optional):** Standard MIDI Note-On routing to the track for MIDI-triggered rhythm actions (notes `36–43`).

### Step-by-Step Installation
1. Download or extract `Fracture.jsfx`.
2. In REAPER, open **Options → Show REAPER resource path in explorer/finder**.
3. Open the `Effects` folder (you may place it directly inside `Effects` or in a custom subfolder such as `Effects/Distortion/`).
4. Copy `Fracture.jsfx` into that folder.
5. In REAPER's **FX Browser**, press `F5` (or restart REAPER) to rescan plugins.
6. Search for **`Fracture`** and insert it on any stereo track or bus.

---

## Signal Flow & Workflow

```text
Stereo Input (L/R)
  │
  ├──[Dry Path]───────────────────────────────────► Delay Align (16 spls if FIR OS > Off) ──┐
  │                                                                                         │
  └──[Wet Path]──► Input Gain ──► Pre HP ──► Noise Gate (Threshold / Depth)                 │
                     │                                                                      │
                     ├──► Fast/Slow Envelope Follower ──► Dynamic Drive & Transient Trigger │
                     │                                                                      │
                     ▼                                                                      │
                  Amp Color (EQ + Gain) ◄── Bounded Feedback Fuzz                           │
                     │                                                                      │
                     ▼                                                                      │
                  Waveshaper (9 Models | Full-band or 3-Band | FIR OS Off/2x/4x/8x)         │
                     │                                                                      │
                     ▼                                                                      │
                  Spectral Focus ──► Synthetic Cabinet ──► DC Blocker                       │
                     │                                                                      │
                     ▼                                                                      │
                  Bit Depth & Sample Hold ──► Tone LP ──► Auto Level (RMS + Trim)           │
                     │                                                                      │
                     ▼                                                                      │
                  Stereo Width (M/S) ──► History Buffer (~21.8s @ 48kHz)                    │
                     │                                                                      │
                     ▼                                                                      │
                  16-Step Rhythm Lab & Chaos Triggers (Transient / MIDI / Pattern Morph)    │
                     │                     (Rhythm Mix & Rhythm Pan)                        │
                     ▼                                                                      │
                  Global Mix (Dry/Wet) ◄────────────────────────────────────────────────────┘
                     │
                     ▼
                  Output Gain ──► Startup Fade (Raised Cosine) ──► Peak Guard (-1 dBFS) ──► Out (L/R)
```

---

## Key Features & Main Controls

### Top Bar & Persistent Master Bar (`1000 × 700` Scalable UI)
- **Preset Browser:** `<`, dropdown menu, and `>` to navigate **160 factory presets** organized in **20 thematic banks** (Saturation, Shoegaze, Vocals, Digital/Lo-Fi, Glitch, Gates, Tape FX, Amp/Cab, Bass, Dynamics, Industrial, Odd Meters, Transient/MIDI Triggers, Cinematic, and Spectral Color).
- **Workflow Utilities:** `STORE A` / `A/B` state comparison, `UNDO`, `VARY` (musical randomization within the current bank), `INIT`, `? MANUAL` (built-in quick guide), and live `ES` / `EN` language switch.
- **Master Bar:** Always-visible `IN`, `WET`, and `OUT` peak meters in dB, plus **Global Mix (%)** and **Output (dB)** horizontal faders.
- **Mouse Controls:** Vertical drag on knobs (`Ctrl` or `Shift` + drag for fine adjustment), mouse wheel stepping, and **right-click** to reset any knob or fader to its default value.

### 1. DRIVE
- **9 Saturation Models:** `Clean`, `Tube`, `Tape`, `Hard clip`, `Fuzz`, `Fold`, `Asymmetric`, `Rectifier`, and `Digital`.
- **Core Shaping:** `Drive` (`0–48 dB`), `Bias` (`-100 to 100%`), `Tone LP` (`500–20000 Hz`), `Input` (`-24 to 12 dB`), `Pre HP` (`20–2000 Hz`), `Noise gate` (`-90 to -20 dB`), `Gate depth` (`0–100%`), `Auto level`, and `Peak guard` (`-1 dBFS` sample-peak limiter).

### 2. MULTIBAND
- **3-Band Split:** Toggle between `Full band` and `3 bands` with adjustable `Low crossover` (`80–1000 Hz`) and `High crossover` (`1500–8000 Hz`), plus independent `Low`, `Mid`, and `High drive offset` (`-24 to +24 dB`).
- **Lo-Fi & Stereo:** `Bit depth` (`4–24` bits), `Sample hold` (`1–32` samples), and M/S `Stereo width` (`0–200%`).

### 3. RHYTHM LAB
- **Tempo-Synced Sequencer:** 11 step divisions (`1/4` to `1/64`, triplets, dotted), 7 pattern lengths (`4, 5, 6, 7, 8, 12, 16` steps), `Repeats` (`2–8`), `Duty` (`10–100%`), `Rhythm mix` (`0–100%`), `Fade` (`0.5–20 ms`), deterministic `Chance` (`0–100%`), `Swing` (`0–65%`), `Repeat shift` (`-12 to +12 st`), and automatable `Live repeat`.
- **16 Step Actions:** `Pass`, `Gate`, `Mute`, `Repeat`, `Reverse`, `Slow`, `Octave`, `Swell`, `Decay`, `Tremolo`, `Pingpong`, `Tape stop`, `Accelerate`, `Reverse repeat`, `Scatter`, and `Micro loop`. Left-click cycles actions; right-click opens the full action menu.

### 4. AMP / COLOR
- **FIR Oversampling:** `Off`, `2x`, `4x`, `8x` Blackman-windowed FIR oversampling on the nonlinear stage (`16 samples` PDC latency when active, with aligned dry path).
- **Coloration & Dynamics:** `Amp color` (4 EQ/gain profiles), synthetic `Cabinet` (5 filter profiles), `Dynamic drive` (`-100 to +100%`), envelope-guarded `Feedback fuzz` (`0–80%`), `Spectral focus` (`0–100%` at `100–10000 Hz`), `Startup fade` (`0–200 ms`), and `Auto level trim` (`-12 to +6 dB`).

### 5. CHAOS / TRIGGER
- **One-Shot Triggers:** Trigger rhythm actions via audio `Transient`, `MIDI`, or `Both` with adjustable `Trigger sensitivity` (`0–100%`), `Trigger length` (`1/16` to `1 bar 4/4`), and `MIDI channel` (`0=all`, `1–16`). MIDI notes `36–43` map to *Repeat, Gate, Mute, Reverse, Slow, Octave, Tape stop,* and *Scatter*.
- **Pattern Morph & Pan:** Deterministic `Pattern morph` (`0–100%`) against 8 built-in `Pattern B` templates, plus alternating `Rhythm pan` (`0–100%`).

### 6. OUTPUT / USER
- **User Slots:** 4 per-instance user preset slots (`Save User` / `Load User`) stored directly inside your REAPER project.
- **Utilities:** One-click `Rhythm Bypass` and `Host Parameters` toggle to show/hide native REAPER sliders.