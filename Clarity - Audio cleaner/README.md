# CLARITY — Auto Pop & Click Remover (ReaScript for REAPER)

**English** | [Español](README.es.md)

[![Support](https://img.shields.io/badge/Support-Donate-46d9b5?style=flat-square)](https://ko-fi.com/paranoidaudio)

**CLARITY** is a reversible pop, click, and mouth-noise restoration ReaScript for REAPER featuring native spectral editing preview, local 512-sample FFT spectrogram editing, non-destructive WAV reconstruction (Natural periodic, short AR, and Spectral Rescue), exact 32-bit float A–B difference auditioning, and a built-in **EN / ES** interface and quick manual. Original audio files are never overwritten.

---

## Installation

1. In REAPER (**7.51+** required for the `IP_SPECEDIT` API), go to **Options > Show REAPER resource path in explorer/finder**.
2. Copy `Clarity_Pop_Click_Remover_v3_2_EN_ES.lua` into the `Scripts/` folder (e.g., `Scripts/YourCollection/Clarity_Pop_Click_Remover_v3_2_EN_ES.lua`).
3. Open **Actions > Show action list...**, click **New action... > Load ReaScript...**, select `Clarity_Pop_Click_Remover_v3_2_EN_ES.lua`, and click **Run**.

> No SWS Extension or ReaImGui required.

---

## Restoration Workflow

```text
Selected Audio Item (optional time selection: 40 ms – 180 s)
  └─> 1. DETECT: Choose preset & tuning parameters ──> Analyze
       └─> 2. REVIEW: Overview waveform & 512-sample FFT spectrogram
            ├─> Enable / exclude candidates or add manual "+ Cursor" markers
            └─> Adjust time, frequency bounds, attenuation & padding / Solo Band
       └─> 3. REPAIR / WAV
            ├─> Spectral Preview (reversible native REAPER spectral edits)
            └─> Full WAV Reconstruction (Natural / Short AR / Spectral Rescue)
                 ├─> Full Band or Selected Band (linear-phase IFFT residual)
                 ├─> A / B audition & exact 32-bit float A–B Difference check
                 └─> Confirm / Confirm WAV (active take source swap, Ctrl+Z undo)
```

---

## Key Features

- **Two non-destructive workflows**: temporary native REAPER spectral editing preview or full binary copy WAV reconstruction.
- **12 factory presets**: tailored for digital clicks, vocal/mouth clicks, instruments, low-end pops, intensive search, delicate legato vocals, podcast vocals, vinyl micro-clicks, clean guitar, piano attacks, soft plosives, and isolated loud clicks.
- **Interactive 512-sample FFT spectrogram**: drag a rectangle directly on the local spectrogram to adjust time and frequency bounds of the selected candidate, or switch to the local waveform view.
- **Four WAV reconstruction modes**:
  - `Strict Natural` — pitch-period detection and phase-aligned cycle bridging.
  - `Short AR` — regularized autoregressive prediction for cores up to 3 ms.
  - `Natural + Spectral Rescue` *(default)* — tries Natural, then short AR, and falls back to local attenuation above 1 kHz (up to 12 dB per region).
  - `Spectral Rescue Only` — skips waveform prediction and applies local high-frequency attenuation directly.
- **Band control & verification**: Full Band or Selected Band (linear-phase IFFT residual) plus exact 32-bit float `Original - Repaired` difference auditioning (`DELTA | A-B`).
- **Safe session handling**: persists window size, position, docking state, and UI language (`EN` / `ES`) in REAPER ExtState; detects external edits during preview before restoring; supports `Ctrl+Z` undo on commit.

---

## Requirements & Compatibility

- **REAPER**: `7.51+` (native `IP_SPECEDIT` spectral editing API).
- **Dependencies**: None (no SWS, no ReaImGui).
- **Supported WAV formats (reconstruction)**: RIFF WAV PCM `16 / 24 / 32`-bit or IEEE float `32 / 64`-bit (max repair core: `40 ms`).
- **Source items**: Standard trimming is supported. Items with playrate changes, pitch shifts, loops, or stretch markers should be consolidated first with **Glue**.