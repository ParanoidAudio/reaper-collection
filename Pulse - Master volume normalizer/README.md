# PULSE — Master Region Leveler v1.1 (ReaScript for REAPER)

**English** | [Español](README.es.md)

[![Support](https://img.shields.io/badge/Support-Donate-f5b84d?style=flat-square)](https://ko-fi.com/ParanoidAudio)

**PULSE** is a non-destructive Master region loudness leveler for REAPER powered by native Dry Run Render measurement (zero file exports), an interactive loudness/gain visor, reversible **A/B** envelope preview, peak ceiling protection, and a built-in **EN / ES** interface with a resizable quick manual.

---

## Installation

1. In REAPER (**6.30+** required), go to **Options > Show REAPER resource path in explorer/finder**.
2. Copy `Pulse_Master_Region_Leveler_v1_1.lua` into the `Scripts/` folder (e.g., `Scripts/YourCollection/Pulse_Master_Region_Leveler_v1_1.lua`).
3. Open **Actions > Show action list...**, click **New action... > Load ReaScript...**, select `Pulse_Master_Region_Leveler_v1_1.lua`, and click **Run**.

> No SWS Extension or ReaImGui required.

---

## Workflow

```text
Project Regions (Intro, Verse, Chorus... optional [target] tags in names)
  └─> 1. Analyze (Native Dry Run Render — Action 42441, zero audio exports)
       ├─> Existing Master envelope points are snapshotted & restored safely
       └─> Measures LUFS-I / RMS-I, Peak & True Peak per active region
  └─> 2. Shape & Fine-Tune (Interactive Visor + 3 Tabs)
       ├─> Drag Target LUFS (green dashed) or Peak Ceiling (red) lines
       ├─> Drag cyan region nodes for manual dB overrides (turn gold)
       └─> Configure Pre-FX / Post-FX, Direction, Strength, Max ±dB & Ramps
  └─> 3. Reversible A/B Preview ──> Confirm
       ├─> Prompts before temporarily replacing existing envelope automation
       ├─> Instant A (Original) / B (Preview) envelope toggle without open Undo
       └─> Confirm commits cleanly into one REAPER Undo block (Ctrl+Z)