# CONTOUR — Dynamics (v2.0)
**Platform:** REAPER JSFX (`Contour.jsfx`) | **Audio I/O:** Stereo (2 in / 2 out) | **Latency (PDC):** 0 samples | **Dependencies:** None

**English** | [Español](README.es.md) &nbsp; [![Support / Donate](https://img.shields.io/badge/Support-Donate-ED9F63?style=flat-square)](https://ko-fi.com/paranoidaudio)

CONTOUR is a zero-latency stereo dynamics processor JSFX plugin for REAPER that combines a soft-knee RMS compressor, a fast-opening soft expander/gate, a dual-envelope transient shaper, and a silence-guarded split-band de-esser in a single proportionally scaled bilingual interface (`EN / ES`) with an interactive transfer curve, 2.5-second gain reduction history, 18 factory presets, and built-in parallel compression.

---

## Installation & Requirements

### Requirements
- **Host:** REAPER (Windows, macOS, or Linux) with native JSFX support.
- **External dependencies:** None (no SWS, ReaPack, or `js_ReaScriptAPI` required).
- **Audio / MIDI:** Stereo (`Left` / `Right` in and out); no MIDI required.
- **Latency (PDC):** `0` samples (zero-latency processing across all stages).

### Step-by-Step Installation
1. Open REAPER and go to **Options > Show REAPER resource path in explorer/finder...**
2. Open the **`Effects`** folder (you can place it in a subfolder such as `Effects/Contour/`).
3. Copy `Contour.jsfx` into that folder.
4. Return to REAPER, open the **FX Browser**, and press **`F5`** (or right-click > *Scan for new plugins*).
5. Search for **`CONTOUR - Dynamics`** and insert it on any audio track or bus.

---

## Signal Flow & Workflow

```text
Stereo Input (L/R)
  |
  +-----------------------------------------------------------+ (Dry Path)
  |                                                           |
  +--> [Sidechain 1-Pole HPF (20-500 Hz)]                     |
  |      |                                                    |
  |      +--> [12 ms RMS Detector] --> [Soft-Knee Compressor] |
  |      |                         --> [Soft Expander / Gate] |
  |      +--> [Dual Envelope (1.5 ms / 45 ms)]                |
  |                                --> [Transient Shaper]     |
  |                                                           |
  v                                                           |
[Split-Band De-Esser (2.5-10 kHz, silence-guarded)]           |
  |                                                           |
  v                                                           |
[Combined Gain Stage: Comp + Gate + Transient + Makeup/Auto]  |
  |                                                           |
  +----------------------------+------------------------------+
                               v
                   [Dry / Wet Mix (0-100%)]
                               v
                     [Output Gain (dB)]
                               v
                      Stereo Output (L/R)
```

---

## Key Features & Controls Summary

### Core Architecture & Interface (`v2.0`)
- **4 Interface Views:** `COMPRESS`, `GATE / SHAPE`, `MONITOR` (dedicated `INPUT / WET / OUTPUT` peak meters + sample rate and tempo readout), and `? HELP` (built-in quick guide), plus a `HOST PARAMS` toggle to show/hide REAPER's native sliders.
- **Interactive Transfer Curve & Live Telemetry:** Drag horizontally directly on the transfer curve to adjust `Threshold`, watch the live input dot track the curve, monitor `GAIN REDUCTION` alongside a 1-click `AUTO MAKEUP` button, track auxiliary readouts (`GATE`, `TRANS`, `DE-ESS`), and inspect the scrolling 2.5-second `GR HISTORY` graph.
- **18 Level-Balanced Factory Presets:** `Vocal Gentle`, `Vocal Close`, `Rap Control`, `Choir Glue`, `Soft Breath`, `Bass Steady`, `Guitar Smooth`, `Drum Punch`, `Transient Soft`, `Parallel Crush`, `De-ess Only`, `Quiet Expander`, `Vocal Glue`, `Tight Rap`, `Warm Bus`, `Dark Control`, `Gentle Expander`, and `Slow Pad Level`.
- **Workflow Tools & Persistence:** Instant `STORE A` / `A/B` comparison, `UNDO`, `VARY` (subtly randomizes `Threshold`, `Ratio`, `Attack`, `Release`, `Knee`, and `Makeup` for quick variations), `INIT` (resets with `Mix` at `100%`), bilingual `EN / ES` switch, uniform letterboxed scaling (`@gfx 1000 700`), and project persistence via `@serialize` (active preset, Undo buffer, and UI language).

### Controls Reference (15 Host Sliders)
| Section | Parameter | Range / Options | Default | Function |
|---|---|---|---|---|
| **COMPRESS** | `Threshold` (`slider1`) | `-60` to `0 dB` (step `0.5`) | `-20.0 dB` | RMS compression threshold (also draggable on curve). |
| **COMPRESS** | `Ratio` (`slider2`) | `1` to `12 :1` (step `0.1`) | `3.0 :1` | Compression ratio (`1:1` = off, `12:1` = firm limiting). |
| **COMPRESS** | `Attack` (`slider3`) | `1` to `150 ms` (step `1`) | `15 ms` | Compressor attack time. |
| **COMPRESS** | `Release` (`slider4`) | `10` to `1000 ms` (step `5`) | `140 ms` | Compressor recovery time (also scales gate release). |
| **COMPRESS** | `Knee` (`slider5`) | `0` to `18 dB` (step `0.5`) | `6.0 dB` | Softens compression onset (`0 dB` = hard knee). |
| **COMPRESS** | `Makeup` (`slider6`) | `-12` to `12 dB` (step `0.1`) | `0.0 dB` | Manual makeup gain. |
| **GATE / SHAPE** | `Transient` (`slider7`) | `-100` to `100 %` (step `1`) | `0 %` | Enhances (`+`) or softens (`-`) attacks (up to `±12 dB`). |
| **GATE / SHAPE** | `Gate threshold` (`slider8`) | `-90` to `-20 dB` (step `1`) | `-55 dB` | Level below which the soft expander/gate attenuates. |
| **GATE / SHAPE** | `Gate amount` (`slider9`) | `0` to `100 %` (step `1`) | `0 %` | Expander depth (up to `-24 dB`, fast `3 ms` open). |
| **GATE / SHAPE** | `De-ess` (`slider10`) | `0` to `100 %` (step `1`) | `0 %` | Split-band sibilance reduction (up to `-12 dB`, silence-guarded). |
| **GATE / SHAPE** | `Ess frequency` (`slider11`) | `2500` to `10000 Hz` (step `50`) | `5500 Hz` | Crossover frequency for the split-band de-esser. |
| **GATE / SHAPE** | `Side HP` (`slider12`) | `20` to `500 Hz` (step `5`) | `80 Hz` | Detector sidechain high-pass to prevent sub-bass pumping. |
| **TOP / CURVE** | `Auto makeup` (`slider13`) | `Manual` (`0`) / `Auto` (`1`) | `Manual` | Automatically estimates makeup gain from Threshold & Ratio. |
| **BOTTOM BAR** | `Mix` (`slider14`) | `0` to `100 %` (step `1`) | `100 %` | Dry/Wet blend (warns in amber as `Mix (DRY)` below `5%`). |
| **BOTTOM BAR** | `Output` (`slider15`) | `-24` to `6 dB` (step `0.1`) | `0.0 dB` | Final output trim. |

### Mouse & Control Shortcuts
| Interaction | Action |
|---|---|
| **Left-drag vertically** on any knob | Adjust parameter value |
| **Hold `Ctrl` + drag** on any knob | Fine precision adjustment (`5×` finer) |
| **Mouse wheel** over any knob | Step parameter up/down (`Ctrl` + wheel = single step) |
| **Horizontal drag** on the transfer curve | Directly adjust `Threshold` |
| **Right-click** on any knob, fader, or curve | Reset parameter to its factory default |
| **`STORE A` / `A/B` / `UNDO` / `VARY` / `INIT`** | Snapshot A, compare A/B, revert last change, nudge compressor, or reset |

---

## Technical Notes & Honest DSP Details
- **Zero Latency:** All four dynamics stages run at `0` samples of latency (no lookahead buffer, no PDC required).
- **Stereo-Linked Detector:** The compressor, expander, and transient shaper share a stereo-linked detector (`max(scL², scR²)`) fed through a 1-pole sidechain high-pass filter and a `12 ms` RMS envelope.
- **Auto Makeup Estimation:** `Auto makeup` computes a static gain estimate (`0` to `+12 dB`) from `Threshold` and `Ratio`—it is a practical starting point rather than dynamic loudness matching.
- **Sample-Peak Metering:** The `IN`, `WET`, and `OUT` bars display decaying sample-peak levels in dBFS (turning red above `0 dBFS`), not True Peak (oversampled) or LUFS loudness.
- **Silence-Guarded De-Esser:** Compares high-band energy above `Ess frequency` against full-band energy and only engages when signal power exceeds the internal noise floor, keeping quiet pauses untouched.