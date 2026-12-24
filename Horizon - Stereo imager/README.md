# HORIZON — Stereo Imaging (v2.0)
**Platform:** REAPER JSFX (`Horizon.jsfx`) | **Audio I/O:** Stereo (2 in / 2 out) | **Latency (PDC):** 0 samples | **Dependencies:** None

**English** | [Español](README.es.md) &nbsp; [![Support / Donate](https://img.shields.io/badge/Support-Donate-75D9B5?style=flat-square)](https://ko-fi.com/ParanoidAudio)

HORIZON is a zero-latency Mid/Side and mono-compatible stereo imaging JSFX plugin for REAPER created by Julio Guzman, combining a 0–300% Mid/Side width stage, a 6-stage all-pass mono-compatible stereoizer, a 12 dB/oct Mono Bass filter, single-channel Haas delay, crossfeed, dynamic Stereo Safety, and post-mix Mono Check inside a proportionally scaled bilingual interface (`EN / ES`) with a live polar vectorscope, correlation meter, 2D Width/Position pad, and 18 factory presets.

---

## Installation & Requirements

### Requirements
- **Host:** REAPER (Windows, macOS, or Linux) with native JSFX support.
- **External dependencies:** None (no SWS, ReaPack, or `js_ReaScriptAPI` required).
- **Audio / MIDI:** Stereo (`Left` / `Right` in and out); no MIDI required.
- **Latency (PDC):** `0` samples (zero-latency processing across all stages).

### Step-by-Step Installation
1. Open REAPER and go to **Options > Show REAPER resource path in explorer/finder...**
2. Open the **`Effects`** folder (you can place it in a subfolder such as `Effects/Horizon/`).
3. Copy `Horizon.jsfx` into that folder.
4. Return to REAPER, open the **FX Browser**, and press **`F5`** (or right-click > *Scan for new plugins*).
5. Search for **`HORIZON - Stereo Imaging`** and insert it on any mono or stereo track or bus.

---

## Signal Flow & Workflow

```text
Stereo Input (L/R)
  |
  +-------------------------------------------------------------+ (Dry Path)
  |                                                             |
  +--> [Single-Channel Haas Delay (1-30 ms, Left or Right)]     |
  |      |                                                      |
  |      v                                                      |
  |    [Mid / Side Encode]                                      |
  |      |                                                      |
  |      +--> Mid  --> [6-Stage All-Pass Stereoizer] --+        |
  |      |         --> [Mid Gain (dB)]                 |        |
  |      |                                             v        |
  |      +--> Side --> (+ Stereoizer) --> [Mono Bass 12 dB/oct] |
  |                --> [Side Low-Pass] --> [Width & Side Gain]  |
  |                --> [Dynamic Stereo Safety Limiter]          |
  |      |                                                      |
  |      v                                                      |
  |    [Mid / Side Decode] --> [Crossfeed] --> [Position Bal.]  |
  |                                                             |
  +------------------------------+------------------------------+
                                 v
                     [Dry / Wet Mix (0-100%)]
                                 v
                       [Output Gain (dB)]
                                 v
                    [Post-Mix Mono Check (L+R)]
                                 v
                        Stereo Output (L/R)
```

---

## Key Features & Controls Summary

### Core Architecture & Interface (`v2.0`)
- **4 Interface Views:** `STAGE`, `SPACE / SAFETY`, `MONITOR` (dedicated `INPUT / WET / OUTPUT` sample-peak meters + sample rate and tempo readout), and `? HELP` (built-in quick guide), plus a `HOST PARAMS` toggle to show/hide REAPER's native sliders.
- **Live Vectorscope, Correlation & 2D Pad:** Includes a true-proportion polar Lissajous vectorscope with ±45° `L / R` and `MID / SIDE` axes, a real-time `-1` to `+1` phase correlation meter with a 1-click `MONO CHECK` button and `SAFE` attenuation readout, plus an interactive 2D `WIDTH / POSITION PAD` (`0–300%` Width with a `100%` reference line and `-100%` to `+100%` Position).
- **18 Factory Presets:** `Natural Stage`, `Focused Vocal`, `Mono to Stereo`, `Wide Chorus`, `Ultra Panorama`, `Shoegaze Wall`, `Mono Bass Club`, `Soft Crossfeed`, `Haas Left`, `Haas Right`, `Dream Stereo`, `Airy Sides`, `Distant Stage`, `Tight Center`, `Master Polish`, `Mono Safe Wide`, `Side Focus`, and `Mono Reference`.
- **Workflow Tools & Persistence:** Instant `STORE A` / `A/B` comparison, `UNDO`, `VARY` (subtly randomizes `Width`, `Stereoize`, `Position`, `Mono bass`, `Mid gain`, and `Side gain`), `INIT` (resets with `Mix` at `100%` and `Stereo safety` at `0%`), bilingual `EN / ES` switch, uniform letterboxed scaling (`@gfx 1000 700`), and project persistence via `@serialize` (active preset, Undo buffer, and UI language).

### Controls Reference (15 Host Sliders)
| Section | Parameter | Range / Options | Default | Function |
|---|---|---|---|---|
| **STAGE** | `Width` (`slider1`) | `0` to `300 %` (step `1`) | `100 %` | Mid/Side stereo width (`0%` = mono, `100%` = original). |
| **STAGE** | `Stereoize` (`slider2`) | `0` to `100 %` (step `1`) | `0 %` | 6-stage all-pass stereoizer; creates real stereo width even on mono tracks with 100% mono compatibility. |
| **STAGE** | `Position` (`slider3`) | `-100` to `100 %` (step `1`) | `0 %` | Attenuation-only stereo balance (reduces the opposite channel without boosting). |
| **STAGE** | `Mono bass` (`slider4`) | `0` to `400 Hz` (step `5`) | `120 Hz` | 12 dB/oct Butterworth high-pass on Side to keep lows centered (`0 Hz` = off). |
| **STAGE** | `Mid gain` (`slider5`) | `-12` to `6 dB` (step `0.1`) | `0.0 dB` | Center (Mid) channel level. |
| **STAGE** | `Side gain` (`slider6`) | `-18` to `6 dB` (step `0.1`) | `0.0 dB` | Stereo sides (Side) channel level. |
| **SPACE / SAFETY** | `Crossfeed` (`slider7`) | `0` to `50 %` (step `1`) | `0 %` | Symmetrical L/R blend for natural headphone or stage cohesion. |
| **SPACE / SAFETY** | `Haas delay` (`slider8`) | `1` to `30 ms` (step `0.1`) | `12.0 ms` | Single-channel precedence delay time. |
| **SPACE / SAFETY** | `Haas side` (`slider9`) | `Left` (`0`) / `Right` (`1`) | `Right` | Selects which channel receives the Haas delay. |
| **SPACE / SAFETY** | `Haas mix` (`slider10`) | `0` to `100 %` (step `1`) | `0 %` | Haas delay blend (`100%` = pure delay without stereo comb filtering). |
| **SPACE / SAFETY** | `Side low pass` (`slider11`) | `1000` to `18000 Hz` (step `100`) | `18000 Hz` | Low-pass filter on the Side channel (`18000 Hz` = bypass). |
| **SPACE / SAFETY** | `Stereo safety` (`slider12`) | `0` to `100 %` (step `1`) | `0 %` | Dynamically limits excessive Side energy relative to Mid (`0%` by default so it never fights Width). |
| **CORRELATION** | `Mono check` (`slider13`) | `Stereo` (`0`) / `Mono` (`1`) | `Stereo` | Sums final output to mono for phase checks (works even at `Mix = 0%`). |
| **BOTTOM BAR** | `Mix` (`slider14`) | `0` to `100 %` (step `1`) | `100 %` | Dry/Wet blend (warns in amber as `Mix (DRY)` below `5%`). |
| **BOTTOM BAR** | `Output` (`slider15`) | `-24` to `6 dB` (step `0.1`) | `0.0 dB` | Final output trim. |

### Mouse & Control Shortcuts
| Interaction | Action |
|---|---|
| **Left-drag vertically** on any knob | Adjust parameter value |
| **Hold `Ctrl` + drag** on any knob | Fine precision adjustment (`5×` finer) |
| **Mouse wheel** over any knob | Step parameter up/down (`Ctrl` + wheel = single step) |
| **Drag on the 2D Pad** | Simultaneously adjust `Position` (X) and `Width` (Y) |
| **Right-click** on any knob, fader, or 2D Pad | Reset parameter to factory default (`0% / 100%` on 2D Pad) |
| **`STORE A` / `A/B` / `UNDO` / `VARY` / `INIT`** | Snapshot A, compare A/B, revert last change, nudge Stage, or reset |

---

## Technical Notes & Honest DSP Details
- **Zero Latency:** All stages run at `0` samples of latency (no lookahead buffer, no PDC required).
- **100% Mono-Compatible Stereoizer:** `Stereoize` feeds the Mid signal through a 6-stage all-pass cascade (`180 Hz` to `9.5 kHz`) and adds it exclusively to the Side channel; when summed to mono (`L + R`), the Side channel cancels completely, leaving the original Mid untouched.
- **Haas Delay Mono Caution:** Unlike `Stereoize`, `Haas delay` delays one channel by `1–30 ms` and can introduce comb filtering when summed to mono—use `MONO CHECK` to verify phase compatibility.
- **Sample-Peak Metering:** The `IN`, `WET`, and `OUT` bars display decaying sample-peak levels in dBFS (turning red above `0 dBFS`), not True Peak (oversampled) or LUFS loudness.