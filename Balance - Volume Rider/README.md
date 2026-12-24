# BALANCE — Auto Volume Leveler (ReaScript for REAPER)

**English** | [Español](README.es.md)

[![Support](https://img.shields.io/badge/Support-Donate-46d9b5?style=flat-square)](https://ko-fi.com/paranoidaudio)

**BALANCE** is an interactive ReaScript (Lua) auto-leveler for REAPER that analyzes a track's time selection and writes clean, musical **Pre-FX** or **Post-FX** volume automation — complete with peak ceiling protection, >4.5 kHz sibilance protection, live audible preview, manual cyan-point curve editing, 21 presets, and a built-in **ES / EN** interface with a resizable manual window.

---

## Installation

1. Copy `Balance_Auto_Volume_Leveler_v4_0.lua` into your REAPER `Scripts/` directory (e.g., `Scripts/YourCollection/Balance_Auto_Volume_Leveler_v4_0.lua`).
2. In REAPER, open **Actions > Show action list...** (`?`).
3. Click **New action... > Load ReaScript...** and select `Balance_Auto_Volume_Leveler_v4_0.lua`.
4. Run it from the Action List (or assign a toolbar button / keyboard shortcut).

---

## Processing Flow

```text
Selected Track + Time Selection
  └─> Audio Analysis (30–500 ms blocks: RMS, Peak, >4.5 kHz Sibilance Energy)
       └─> Gain Calculation ((Target RMS - Block RMS) × Strength, clamped to ±Gain Limit)
            └─> Direction Filter (Both / Cut Only / Lift Only)
                 └─> Sibilance Protector & Peak Ceiling Clamp
                      └─> Curve Smoothing (0%–100%) + Final Protection Pass
                           └─> Envelope Point Generation & Manual Cyan Point Edits
                                └─> Live Preview Transaction (Pre-FX or Post-FX Volume)
                                     └─> Continue (Write) or Cancel (Full Revert)
```

---

## Highlights

* **Audible Live Preview**: clicking **Apply...** writes a temporary, transaction-safe volume envelope so you can audition and tweak in real time before committing (or cancel with full revert).
* **Direct Cyan Point Editing**: drag nodes, hold `Shift` for vertical fine-tuning, double-click to add points, right-click to delete, or `Ctrl+Drag` to draw curves freehand.
* **Sibilance & Peak Protection**: protects harsh consonants (>4.5 kHz) from unwanted boosts and keeps peaks under your ceiling.
* **Direct Waveform Navigation**: click or drag anywhere on open waveform space to move REAPER's edit cursor, double-click to play, or press `Space` for Play/Stop.
* **21 Factory Presets**, **Auto RMS** target detection, **ES / EN** toggle, and a built-in **`? Manual`** window with persistent zoom.

---

## Documentation

* [BALANCE v4.0 User Manual (EN)](BALANCE%20v4.0%20User%20Manual%20(EN).pdf)
* [BALANCE v4.0 Manual de Usuario (ES)](BALANCE%20v4.0%20Manual%20de%20Usuario%20(ES).pdf)