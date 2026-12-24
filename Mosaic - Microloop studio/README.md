# MOSAIC — Microloop Studio (JSFX for REAPER)

**English** | [Español](README.es.md)

[![Support](https://img.shields.io/badge/Support-Donate-f5b84d?style=flat-square)](https://ko-fi.com/ParanoidAudio)

**MOSAIC** is a real-time stereo microloop and rhythmic stutter processor JSFX for REAPER featuring automatic or manual (**Hold**) capture, tempo sync, forward/reverse/alternate playback, pitch-linked speed control, a live waveform and pattern display, **A/B** comparison, 18 factory presets, built-in **EN / ES** language switching, and an integrated quick manual (`? MANUAL`).

---

## Installation

1. In REAPER, go to **Options > Show REAPER resource path in explorer/finder**.
2. Copy `Mosaic.jsfx` into the `Effects/` folder (e.g., `Effects/YourCollection/Mosaic.jsfx`).
3. Open the **FX** browser on any track or Aux bus, press **F5** (if already open), and search for `MOSAIC - Microloop Studio` under **JS**.

> No external extensions or third-party libraries required.

---

## Signal Flow

```text
Stereo Input (L / R)
  └─> 1. Circular Capture Buffer (1,048,576 samples · ~21.8 s at 48 kHz)
       ├─> Auto Mode: captures rhythmic cycles based on Length/Tempo, Repeats, and Rest
       └─> Manual Mode: locks and repeats the captured slice while Hold is engaged
  └─> 2. Microloop & Playback Engine
       ├─> Tempo Sync (8 musical divisions) or Free Length (20–2000 ms)
       ├─> Direction (Forward, Reverse, Alternate), Speed (±12 st), Gate (%), and Fade (ms)
       └─> Live display with real buffer waveform and active repetition pattern grid
  └─> 3. Stereo Width, Mix & Output
       ├─> Mid/Side Width (0–150%), Dry/Wet Mix (0–100%), and Output (-24 to +6 dB)
       └─> Real-time peak meters: IN, WET, and OUT
```

---

## Key Features

- **Automatic & manual capture (`Auto` / `Manual` + `Hold`)**: Trigger rhythmic repeat/rest cycles automatically or freeze a live microloop on demand using the automatable **Hold** toggle.
- **Live Capture / Repeat display**: Renders the actual captured or recent input waveform alongside a pattern grid showing direction (`>` / `<`), **Gate** length, and the currently playing repetition.
- **Tempo sync & click-free looping**: Choose from 8 BPM-relative musical divisions (`1/16` to `1/1`, dotted and triplet) or free length in milliseconds, with smooth cosine edge crossfades (`Fade`) to eliminate clicks.
- **18 factory presets**: Covering subtle repeats and rhythmic stutters (`Soft Repeat`, `Glitch Eighth`, `Sixteenth Stutter`, `Triplet Breakdown`), reverse and pitch-shifted textures (`Reverse Tiles`, `Mirror Loop`, `Octave Scatter`, `Slow Motion`), and live/send setups (`Aux Mosaic Wall`, `Live Hold Pad`).
- **A/B compare, Undo & Vary**: Store a reference snapshot with **STORE A**, swap instantly with **A/B**, revert the last edit with **UNDO**, nudge loop length with **VARY**, or reset via **INIT** (including Mix to `0%`).
- **Always-visible output strip**: `IN`, `WET`, and `OUT` peak meters plus **Mix** and **Output** faders remain anchored at the bottom across every tab.
- **Bilingual EN / ES UI & built-in manual**: Switch languages in one click from the header (saved with plugin state) and open the 3-page quick guide via **`? MANUAL`**.

---

## Mouse & Keyboard Controls

| Input | Action |
| :--- | :--- |
| Vertical drag on knob | Adjust parameter value |
| Horizontal drag on footer fader | Adjust **Mix** or **Output** |
| `Ctrl` + drag | Fine precision mode |
| Mouse wheel over control | Stepped adjustment (`Ctrl` + wheel: minimum step) |
| Right-click on knob / fader / toggle | Reset parameter to its default value |
| Click on discrete controls (`Mode`, `Hold`, `Sync`, `Division`, `Direction`) | Toggle state or open choice menu |
| `Esc` | Close the integrated manual (`? MANUAL`) and return to previous tab |

---

## Requirements & Compatibility

- **REAPER**: Works on any modern REAPER release supporting standard JSFX.
- **Dependencies**: None.
- **Aux / Send tip**: Load the `Aux Mosaic Wall` preset or set **Mix** to `100%` and **Output** around `-5 dB`.
- **Metering note**: `IN`, `WET`, and `OUT` meters display peak levels with smooth decay (not LUFS).