# PRISM — Modulation Studio (JSFX for REAPER)

**English** | [Español](README.es.md)

[![Support](https://img.shields.io/badge/Support-Donate-8acce3?style=flat-square)](https://ko-fi.com/ParanoidAudio)

**PRISM** is a zero-latency stereo modulation studio for REAPER featuring 4-point Cubic Hermite interpolation, multi-voice architecture (1–4 voices), multi-shape LFO (Sine, Triangle, Organic), wet-bus analog BBD warmth, and Mid/Side stereo shaping with a 12 dB/oct Mono Bass filter — all with a built-in **EN / ES** interface.

---

## Installation

1. In REAPER, go to **Options > Show REAPER resource path in explorer/finder**.
2. Copy `Prism.jsfx` into the `Effects/` folder (e.g., `Effects/YourCollection/Prism.jsfx`).
3. Restart REAPER or press **F5** inside the FX Browser and search for `PRISM`.

---

## Signal Flow

```text
Input (L/R)
  └─> Feedback Sum (Soft-Clipped, -80% to +80%)
       └─> 4-Point Cubic Hermite Multi-Tap Delay (1–4 Voices, LFO + Phase Spread)
            └─> Wet High-Pass (20–1500 Hz) ──> Wet Low-Pass (500–18000 Hz)
                 ├─> Feedback Tap (Soft-Clipped)
                 └─> Analog BBD Warmth Saturator (Wet Bus Only)
                      └─> Mid/Side Encode
                           ├─> Side: Width (0%–200%) ──> Mono Bass HPF (12 dB/oct)
                           └─> Mid:  Thru
                      └─> Mid/Side Decode
                           └─> Dry/Wet Mix ──> Output Gain ──> Peak Meters & Scope
```

---

## Highlights

* **Zero Latency (0 samples PDC)** with smooth, click-free parameter slewing.
* **Chorus, Flanger & Vibrato** in one studio-grade engine.
* **Interactive Modulation Field**: drag directly on the waveform display to sweep **Rate (X)** and **Depth (Y)**.
* **Live Voice Taps (L / R)** scope and automatic mode detection (`CHORUS`, `FLANGER`, `VIBRATO`).
* **18 Curated Factory Presets**, A/B comparison, Undo, subtle Vary macro, and persistent **EN / ES** language selection.

---

## Documentation

* [PRISM v2.7 User Manual (EN)](PRISM%20v2.7%20User%20Manual%20(EN).pdf)
* [PRISM v2.7 Manual de Usuario (ES)](PRISM%20v2.7%20Manual%20de%20Usuario%20(ES).pdf)