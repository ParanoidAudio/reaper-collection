# ORBIT — Stereo Delay v2.1 (JSFX for REAPER)

**English** | [Español](README.es.md)

[![Support](https://img.shields.io/badge/Support-Donate-38b6f5?style=flat-square)](https://ko-fi.com/ParanoidAudio)

<p align="center">
  <img src="../images/Orbit.png" alt="ORBIT — Stereo Delay" width="850">
</p>

**ORBIT** is an independent, zero-dependency stereo delay and ping-pong JSFX plugin for REAPER. It combines true stereo/ping-pong routing (`Left first`, `Right first`, or `Stereo legacy`), tempo sync, ducking, quadrature LFO modulation, soft tape feedback saturation, 48 built-in presets, an interactive Echo Map, a bilingual **ES / EN** interface, and a built-in quick manual.

---

## Installation

1. In REAPER, go to **Options > Show REAPER resource path in explorer/finder**.
2. Copy `Orbit.jsfx` into the `Effects/` folder (e.g., `Effects/YourCollection/Orbit.jsfx`).
3. Open the FX Browser in REAPER, press **F5** to refresh, and load **JS: ORBIT - Stereo Delay**.

> No SWS Extension or ReaImGui required.

---

## Signal Flow

```text
Stereo Input (L/R)
  ├─> Ping Start Router (Left first / Right first / Stereo legacy)
  ├─> Dual Ring Buffers (20–4000 ms or Tempo Sync) + Quadrature LFO Motion
  ├─> Feedback Loop (0–85%): Low-Pass ──> Cross Matrix (0–100%) ──> Tape Saturation
  ├─> Wet Shaping: High-Pass ──> Mid/Side Width (0–150%) ──> Input-Driven Ducking
  └─> Dry/Wet Mix (0–100%) ──> Output Gain (-24 to +6 dB) ──> Safety Limiter (-0.9 dBFS)
```

---

## Key Features

- **True Ping-Pong & Stereo Motion**: Choose how input enters the delay lines (`Left first`, `Right first`, or `Stereo legacy`) and morph continuously from independent stereo (`Cross 0%`) to full ping-pong (`Cross 100%`).
- **48 Built-in Presets**: Organized into 6 categories (*Original v2.0*, *Stereo Motion*, *Crystal*, *Velvet*, *Cassette*, and *Liminal*) covering vocal slaps, dotted/triplet rhythms, tape echoes, ducked leads, and 100% wet aux sends.
- **Interactive Echo Map & Test Pulse**: Visualizes left/right echo taps and decay in real time, displays live interval, cross, ducking, and limiter attenuation, and includes `CLEAR` (buffer flush) and `TEST` (440 Hz ping-pong audition pulse).
- **Workflow Tools**: `STORE A` / `A/B` comparison, `UNDO` (swaps last edit), `VARY` (subtle randomization of Time, Feedback, Cross, and Duck), `INIT` (resets all controls including `Mix 0%`), and `HOST PARAMS` toggle.
- **Built-in Protection**: Feedback capped at `85%`, invalid-sample guard, and a transparent output safety limiter at `-0.9 dBFS`.
- **Bilingual UI & Quick Manual**: Live **ES | EN** toggle (saved with the project) and `? MANUAL` tab directly inside the interface.

---

## Controls & Mouse Shortcuts

| Input | Action |
| :--- | :--- |
| **Vertical Drag** | Adjust knob value |
| **`Ctrl` + Drag / Wheel** | Fine adjustment |
| **Mouse Wheel** | Step parameter up / down |
| **Right-Click** | Reset control to factory default |

---

## Requirements & Technical Notes

- **Dependencies**: None (native REAPER JSFX).
- **Aux Send Usage**: Set `Mix` to `100%` (or load any `* Aux` preset).
- **Memory**: Allocates `maxmem=4000000` with dual 1,048,576-sample ring buffers.