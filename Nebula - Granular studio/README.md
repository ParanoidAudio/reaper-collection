# NEBULA — Granular Studio (JSFX for REAPER)

**English** | [Español](README.es.md)

[![Support](https://img.shields.io/badge/Support-Donate-f5b84d?style=flat-square)](https://ko-fi.com/ParanoidAudio)

<p align="center">
  <img src="../images/Nebula.png" alt="NEBULA — Granular Studio" width="850">
</p>

**NEBULA** is a real-time stereo granular processor JSFX for REAPER featuring a 4-grain overlapping Hann-windowed engine, intelligent **Freeze** buffer capture, live **Grain Field** DSP visualization, **A/B** comparison, 18 factory presets, built-in **EN / ES** language switching, and an integrated quick manual (`? MANUAL`).

---

## Installation

1. In REAPER, go to **Options > Show REAPER resource path in explorer/finder**.
2. Copy `Nebula.jsfx` into the `Effects/` folder (e.g., `Effects/YourCollection/Nebula.jsfx`).
3. Open the **FX** browser on any track or Aux bus, press **F5** (if already open), and search for `NEBULA - Granular Studio` under **JS**.

> No external extensions or third-party libraries required.

---

## Signal Flow

```text
Stereo Input (L / R)
  └─> 1. Circular History Buffer (1,048,576 samples · ~21.8 s at 48 kHz)
       ├─> Live Mode: continuous capture with automatic reset on transport seek
       └─> Freeze Mode: enters ARMED until enough history fills, then locks FROZEN
  └─> 2. 4-Voice Overlapping Granular Engine (Interpolated Hann Windows)
       ├─> Position (10–2000 ms), Spray (0–650 ms), and Grain Size (30–240 ms)
       ├─> Pitch (±12 st), Pitch Drift (0–50 cent), Reverse (0–100%), Spread & Motion
       └─> Real-time DSP lane telemetry (G1–G4) inside the Grain Field display
  └─> 3. Tone Shaping, Stereo Width & Output
       ├─> 1-pole High-Pass (20–1500 Hz) and Low-Pass (500–18000 Hz) filters
       ├─> Mid/Side Width (0–150%), Dry/Wet Mix (0–100%), and Output (-24 to +6 dB)
       └─> Real-time peak meters: IN, WET, and OUT