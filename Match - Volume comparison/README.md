# MATCH — Two-Track Leveler v1.3 (ReaScript for REAPER)

**English** | [Español](README.es.md)

[![Support](https://img.shields.io/badge/Support-Donate-31d4bf?style=flat-square)](https://ko-fi.com/ParanoidAudio)

**MATCH** is a lightweight, zero-dependency two-track level matcher for REAPER. It samples Channel 1/2 peak meters in real time during playback to match Track **B** (Target) to Track **A** (Reference), modifying only Track B's volume fader (`D_VOL`) inside a single Undo block, with peak protection, mixer selection follow, a bilingual **ES / EN** interface, and a resizable quick manual.

---

## Installation

1. In REAPER, go to **Options > Show REAPER resource path in explorer/finder**.
2. Copy `Match track leveler 1.3.lua` into the `Scripts/` folder (e.g., `Scripts/YourCollection/Match track leveler 1.3.lua`).
3. Open **Actions > Show action list...**, click **New action... > Load ReaScript...**, select `Match track leveler 1.3.lua`, and click **Run**.

> No SWS Extension or ReaImGui required.

---

## Workflow

```text
Track A (Reference — never modified)  &  Track B (Target — D_VOL only)
  └─> 1. Select tracks via dropdowns or mixer capture ("Follow B" optional)
  └─> 2. Choose duration (3 / 5 / 10 / 20 s), Mode & Peak Protection (-1 dB)
  └─> 3. Start playback (not recording) ──> Click "MEASURE & MATCH B TO A"
       ├─> Samples Ch 1/2 peak meters with -60 dB gate (cancels on jumps/fader moves)
       └─> Applies fader adjustment to B in one REAPER Undo block (Ctrl+Z)
```

---

## Key Features

- **Non-invasive Reference**: Track **A** is strictly read-only. Only Track **B**'s volume fader (`D_VOL`) is modified upon completing a valid measurement.
- **Two measurement modes**:
  - **Peak average**: Energy average of sampled Ch 1/2 peak meter readings (with a `-60 dB` noise gate).
  - **Max peak**: Matches the highest transient peak detected during the window.
- **Peak protection & safety limits**: With **Peak protection: ON**, upward gain on Track B is capped so its projected peak stays below `-1.0 dB`. Maximum gain per run is clamped to `±18 dB` and Track B's fader remains within `-90` to `+12 dB`.
- **Mixer integration**: Capture Track A or B directly from REAPER's mixer selection, swap A/B instantly, or enable **Follow B: ON** to update Track B automatically as you click tracks in the mixer (never changes during an active measurement).
- **Strict safety guards**: Automatically aborts without touching faders if either track is muted, if Track B is not in `Trim/Read` (or a global automation override is active), if Track B is at `-inf`, or if playback jumps, loops, or faders move mid-measurement.
- **Bilingual UI & standalone manual**: Instant **ES | EN** toggle and a `? Manual` button that launches a resizable quick manual window (`Match_Manual_v1_3.lua`, with built-in fallback). Saves language, window geometry, and manual zoom automatically in `ExtState` (`MatchTrackLeveler`).

---

## Keyboard Shortcuts

| Input | Action |
| :--- | :--- |
| `Space` | Play / Stop REAPER transport (when idle) |
| `Esc` | Close built-in manual, cancel active measurement, or quit |
| `Ctrl+Z` (in REAPER) | Undo the fader adjustment applied to Track B |

---

## Requirements & Technical Notes

- **Dependencies**: None (no SWS, no ReaImGui).
- **Metering note**: Measurement is based on sampled Channel 1/2 track peak meters (`Track_GetPeakInfo`), not sample-accurate RMS or LUFS.
- **Track B requirements**: Automation mode set to `Trim/Read` (no global automation override), unmuted, and fader above `-inf dB`.