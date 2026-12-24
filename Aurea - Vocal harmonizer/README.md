# AUREA — Natural Voice Harmonizer (v3.2.2)

> **Language:** **English** | [Español](README.es.md)
[![Support on Ko-fi](https://img.shields.io/badge/Support-Ko--fi-FF5E5B?style=flat-square&logo=ko-fi&logoColor=white)](https://ko-fi.com/paranoidaudio)

<p align="center">
  <img src="../images/Aurea.png" alt="AUREA — Natural Voice Harmonizer" width="850">
</p>

**AUREA** is a native **REAPER JSFX** vocal harmonizer and choir-building processor designed for natural, musical harmonies without metallic artifacts or resampled pitch-shift fallbacks. It combines a synchronous Overlap-Add (**Natural OLA**) vocal engine with two zero-pitch-shift **Direct** ensemble modes, **7 independent harmony voices**, **7 optional satellite doubles**, per-voice **Crowd** and **Early Room** layers, a choir-only tone/dynamics/stereo safety stage, **208 factory presets across 26 families**, and a scalable **Amber Studio UI** with built-in **EN/ES** localization and an interactive quick manual.

---

## Key Highlights

- **Three Dedicated Audio Engines:** Switch between **Natural OLA** (monophonic F0-tracked vocal harmonization), **Direct ensemble** (zero-pitch-shift vocal/instrument multiplication), and **Direct MIDI gate** (MIDI-gated Direct layers).
- **7 Independent Voices + Layering:** Up to 7 harmony streams, 7 optional satellite doubles (`Ensemble`), 2 mirrored `Crowd` taps per voice, and 2 synthetic `Early Room` reflection taps per voice — all reading from the same per-voice delay history with no feedback loops.
- **Five Harmony Sources:** Automatic **Scale** harmonization, **MIDI Notes**, **MIDI Chord** (with smooth Voice Leading), **MIDI Melody** (single guide melody track), and **MIDI Voices** (independent per-voice control on MIDI channels 2–8).
- **8 Harmony Color Palettes:** Shape Scale and MIDI Melody voicings with *Original*, *Minor triad*, *Minor 7*, *Minor add9*, *Minor 6*, *Sus2*, *Sus4*, and *Phrygian*, choosing between *Stay in key* or *Borrow notes*.
- **Choir-Only Mix & Phase Protection:** Lead audio is never pitch-shifted and bypasses choir processing. Harmonies get dedicated **Tone Match**, **De-ess**, **Personality**, **High/Low Pass**, **Mono Bass**, **Auto Balance**, **Stereo Safety**, **RMS Compression**, and active-voice **Normalization**, plus a master **Peak Guard**.
- **208 Factory Presets & 6 Project Snapshots:** Browse 26 curated musical families while keeping your **Key** and **Scale** locked (with optional locks for MIDI source and harmony color), plus one-click **Undo / Redo** and **A/B + User 1–4** project memories.
- **Bilingual Amber Studio UI (`1100 × 730` scalable):** 6 organized tabs (`HOME`, `VOICES`, `SOUND`, `MOTION`, `SETUP`, `MONITOR`), an interactive 2D **Stage** XY pad, contextual hover hints, and an in-plugin **? Manual** overlay in English and Spanish.

---

## Installation (REAPER)

1. Open REAPER and go to **Options → Show REAPER resource path in explorer/finder**.
2. Open the `Effects` folder (you may create a subfolder such as `Effects/AUREA/`).
3. Copy `Aurea.jsfx` into that folder.
4. In REAPER, open the **FX Browser** and press **F5** (or restart REAPER) to scan for new JSFX plugins.
5. Search for **`AUREA - Natural Voice Harmonizer`** and insert it on a vocal track or auxiliary bus.

**Default REAPER `Effects` directories:**
- **Windows:** `%APPDATA%\REAPER\Effects\`
- **macOS:** `~/Library/Application Support/REAPER/Effects/`
- **Linux:** `~/.config/REAPER/Effects/`

---

## Quick Start

1. **Insert AUREA** on a mono/stereo vocal track (or on an auxiliary send bus).
2. **Choose a Preset** from the top bar (`<` / preset menu / `>`) to load one of the 208 factory configurations.
3. **Set Key & Scale** in the global bar. Your chosen Key and Scale are always preserved when browsing factory presets.
4. **Balance Lead and Choir** using the bottom strip (`Lead`, `Choir`, `Output`).
   - If running AUREA on an **aux send/return bus**, enable **`CHOIR SOLO ON`** in the global bar to mute the dry Lead and output harmonies only.
5. **Shape Space on the Stage:** Drag any numbered voice orb on the **STAGE** panel left/right for **Pan** and up/down for **Depth** (near/far distance and high-frequency softening).
6. **Switch Language Anytime:** Click **`ES | EN`** in the top-right corner to toggle both the interface and the built-in **`? Manual`** between Spanish and English.

---

## Audio Engines

Select the active engine in the global bar (**switch engines while playback is stopped**; switching clears held MIDI states and active voice tails):

| Engine | Best For | Pitch Shifting | Key Behavior |
| :--- | :--- | :---: | :--- |
| **Natural OLA** | Solo monophonic vocals | Yes (F0-tracked OLA) | Tracks vocal pitch (`65–1000 Hz`) and synthesizes up to 7 clean harmony voices + 7 satellite doubles with sparse waveform epoch alignment. |
| **Direct ensemble** | Vocals, choirs, guitars, synths, pads | No | Multiplies any incoming audio across the 7 voice lanes without changing pitch, adding stereo spread, depth, satellites, crowd, and early room. Includes optional **Direct stereo** side preservation and **Mid rescue**. |
| **Direct MIDI gate** | Rhythmic pads, gated vocal beds, MIDI-triggered swells | No | Same zero-pitch-shift Direct processing, gated open/closed by incoming MIDI notes. |

> **Note on Native HQ:** References to **Native HQ** in the Setup tab refer to a separate external companion script run on an auxiliary track — it is not an internal engine inside `Aurea.jsfx`.

---

## Harmony Sources & MIDI Workflows

AUREA receives standard track MIDI (bus 0) independently of the audio route. Configure the source from the global bar:

| Source Mode | How It Works |
| :--- | :--- |
| **Scale** | Harmonizes automatically from the detected Lead pitch using the global **Key**, **Scale**, **Harmony Color**, and each voice's interval (diatonic scale degrees or fixed semitones). |
| **MIDI Notes** | Assigns incoming held MIDI notes directly to active voices in order. |
| **MIDI Chord** | Maps incoming MIDI chords across active voices using **Voice Leading** (`MOTION` tab) for smooth harmonic transitions. |
| **MIDI Melody** | Uses a local MIDI guide track as the pitch reference while applying voice intervals and harmony color. Use **`GUIDE SOLO / AUX`** or **`GUIDE CHOIR / AUX`** on the `HOME` tab for instant routing setup. |
| **MIDI Voices** | Assigns **MIDI channels 2–8** independently to **Voices 1–7** (`Ch 2 → V1`, `Ch 3 → V2`, ..., `Ch 8 → V7`) for full polyphonic voice-by-voice control. |

**MIDI Configuration (`SETUP` tab):**
- **Timing:** `Aligned` (default) delays incoming MIDI internally to match the plugin's audio PDC latency; `Immediate` triggers without alignment delay.
- **Channel:** `All` (omni) or channels `1–16` (`MIDI Voices` always listens to channels `2–8`).
- **Priority:** `Last`, `Highest`, or `Lowest` note when MIDI melody notes overlap.
- **Guide Octave Policy:** `Exact octave` or `Fit octave` (automatically wraps out-of-range guide notes within an octave of the vocal).
- **MIDI Out:** `Pass` (thru) or `Consume notes` (filters note/sustain/all-notes-off events after processing).
- **MIDI Panic:** Instantly clears stuck MIDI notes, sustain pedal latches, and active voice tails.

---

## Interface Guide (6 Tabs + Header & Footer)

### Header & Global Strip
- **Preset Bar:** Previous (`<`), categorized **26-family / 208-preset** browser menu, and Next (`>`).
- **`UNDO / REDO`:** Toggles between the current state and the previous state (automatically snapshots before preset loads, articulation profiles, quick MIDI actions, resets, and symmetry actions).
- **`MEMORY A/B >`:** Store and recall **6 project-persistent snapshots** (`A`, `B`, `User 1`–`User 4`).
- **`? Manual` & `ES | EN`:** Opens the interactive quick manual overlay and switches UI/manual language.
- **Global Bar:** Engine selector, Harmony Source, Key (`C`–`B`), Scale (9 scales), Harmony Color (8 palettes), and **`CHOIR SOLO`**.

### Tabs Overview
1. **`HOME`:** Everyday controls — quick actions (`GUIDE SOLO / AUX`, `GUIDE CHOIR / AUX`, `DIRECT TEST / SOLO`), individual `V1–V7` enable toggles, 9 core parameters (`Ensemble`, `Crowd`, `Width`, `Humanize`, `Tuning`, `Tone Match`, `Sustain`, `Release`, `Early Room`), `RESET NATURAL`, `EDIT VOICES >`, and the interactive **STAGE**.
2. **`VOICES`:** Full 7-voice mixer (Enable, Interval in diatonic degrees or fixed semitones `-12..+12`, Level `-60..0 dB`, Pan `-100..+100%`, Solo `S`, `Edit`), `CLEAR VOICE SOLO`, `SYMMETRY`, interactive **STAGE**, and Selected Voice inspector (`Delay 0–50 ms`, `Depth 0–100%`, `Fine -15..+15 cents`).
3. **`SOUND`:**
   - *Tone & Dynamics (Choir Only):* `Tone Match`, `De-ess`, `Personality`, `High pass` (`0–350 Hz`), `Low pass` (`3000–20000 Hz`, `20000 Hz` = bypass), `Compression` (RMS), `Stereo safety`, `Mono bass` (`0–350 Hz`), `Auto balance`, manual `Balance`, **`MONO CHECK`**, and **`RESET TONE`**.
   - *Space & Symmetry:* `Ensemble`, `Satellite spread`, `Crowd doubles`, `Crowd spread`, `Crowd motion`, `Early room`, `Room size`, `Width`, `Mirror width`, `Mirror satellites`, plus layout tools (`MIRROR + MATCH`, `MIRROR PAN`, `FLIP L/R`, `CENTER ALL`, `MATCH LEVEL`, `RESET ROOM`).
4. **`MOTION`:** Articulation and timing — three one-click profiles (**`FAST MIDI`**, **`NATURAL LEGATO`**, **`SUSTAINED CHOIR`**) that never overwrite your key, intervals, or voice layout; plus `Attack`, `Sustain`, `Release`, `Glide`, `Pitch hold`, `Pitch bridge`, `Articulation`, `Consonants`, `Voice leading`, `Detector` (`Fast` / `Balanced` / `Stable`), `Adaptive attack`, and `Tail` (`Live only` / `Vowel tail`).
5. **`SETUP`:** Harmony mode (`Diatonic` / `Fixed semitones`), input channel (`Mid` / `L` / `R`), color policy (`Stay in key` / `Borrow notes`), MIDI routing/timing/channel/priority/output, `Input trim` (`-18..+18 dB`), `Detection floor` (`-80..-35 dB`), `Confidence` (`65–95%`), `Direct stereo`, `Mid rescue`, `Peak guard`, `Normalize`, `MIDI PANIC`, and preset locks (**`KEEP MIDI SOURCE`** and **`KEEP COLOR`**).
6. **`MONITOR`:** Live diagnostics table for all 7 voices (`VOICE`, `TARGET` note or `DIRECT`, `MEASURED` pitch, live level bar, `STATUS`: `OFF` / `READY` / `HOLD` / `RELEASE` / `WAIT MIDI`, and per-voice `SOLO`), `MEASUREMENT ON/OFF`, `CLEAR SOLO`, MIDI event/Note-on/last channel counters, F0 confidence %, stereo correlation (`+1.00` mono, `0.00` wide stereo, negative = phase warning), and exact reported **PDC** in milliseconds.

### Footer
- Master mix sliders (`Lead`, `Choir`, `Output`), real-time `INPUT` / `CHOIR` / `OUT` level meters, and a live contextual hint bar describing whatever control is under the pointer.

---

## DSP Architecture, Latency & Technical Transparency

AUREA prioritizes clean, predictable behavior and avoids overstating what each DSP stage does:

| Stage | Actual Implementation | Important Distinction |
| :--- | :--- | :--- |
| **PDC / Latency** | Fixed `lat = floor(sr * 0.080 + 0.5)` (**80 ms** at any sample rate), reported via `pdc_delay = lat` on channels `0–2`. | Always 80 ms regardless of sample rate (e.g., 3,528 samples @ 44.1 kHz, 3,840 samples @ 48 kHz). |
| **F0 Pitch Detector** | YIN-like cumulative mean normalized difference on a decimated ~8 kHz stream (`65–1000 Hz`). Modes: `Fast` (14 ms + 26 ms fallback, 6 ms hop), `Balanced` (22 ms, 9 ms hop), `Stable` (32 ms, 12 ms hop). | Monophonic detector designed for solo vocals; use **Direct** modes for polyphonic or mixed sources. |
| **Synthesis Core** | Synchronous Hann-windowed OLA at unity sample rate with sparse low-pass waveform template epoch alignment (`aligned_epoch`). | No resampled pitch-shift fallback; out-of-range targets stay muted instead of substituting the Lead. |
| **Tone Match** | Bounded 3-band relative spectral-envelope compensation (`<350 Hz`, `350–2600 Hz`, `>2600 Hz`, clamped `0.70–1.40×`) matched to the delayed Lead. | Approximate spectral-envelope matching — **not a full formant shifter**. |
| **Voice Personality** | Fixed alternating high-band (`>2.6 kHz`) spectral tilt per voice (`-14%` even / `+12%` odd indices). | Subtle timbral differentiation — **not formant transposition**. |
| **De-ess** | Dynamic high-band (`~5.2 kHz`) sibilance reduction based on high-to-broadband energy ratio, linked to satellites. | Applied **only to harmony voices**, never to the Lead. |
| **Early Room** | 2 synthetic early-reflection delay taps per voice (`6–27 ms` and `11–43 ms` scaled by `Room size`, cross-panned `85/25` and `25/85` L/R). | Synthetic early reflections from per-voice delay history — **not impulse responses (IRs) or diffuse algorithmic reverb**. |
| **Crowd & Ensemble** | 1 satellite double (`12 ms+`) and 2 mirrored crowd taps (`17 ms` / `28 ms` + slow sinusoidal `Crowd motion`) per voice. | Shared per-voice history buffer with bounded gains and unequal offsets — no feedback loops or extra pitch engines. |
| **Choir Compression** | Choir-only RMS-based dynamic gain reduction above `-18 dBFS` RMS (18 ms attack, 180 ms release). | Smooth glue compression on the choir bus — **not a brickwall peak limiter**. |
| **Stereo Safety & Auto Balance** | `Stereo safety` attenuates Side energy when Side power exceeds Mid power (targeting correlation $\ge 0$); `Auto balance` attenuates the louder side (down to `0.5×`). | Pure attenuation only; never artificially boosts Side energy. |
| **Peak Guard** | Instantaneous-attack, 90 ms-release master gain guard targeting `0.95` peak (`~ -0.45 dBFS`). | Protective output peak guard — **not a lookahead true-peak mastering limiter**. |
| **Pitch Bridge & Tail** | `Pitch bridge` bridges brief F0 dropouts (confidence $\ge 0.45$) using live incoming audio; `Tail: Live only` avoids looped vowel resonance. | No frozen waveform cache in `Live only` mode (`Vowel tail` is optional and can sound synthetic). |

---

## Factory Preset Library (208 Presets / 26 Families)

Every family contains **8 presets** (208 total), accessible from the top preset menu:

| # | Family | # | Family |
| :-: | :--- | :-: | :--- |
| 1 | Natural Duets | 14 | Double Tracking |
| 2 | Choir & Gospel | 15 | Chromatic Intervals |
| 3 | Dream Pop & Shoegaze | 16 | MIDI Performance |
| 4 | Double & Mix | 17 | Mirror Duets |
| 5 | Lead Studio | 18 | Symmetric Triads |
| 6 | Indie & Folk | 19 | Quartet Architecture |
| 7 | Pop & RnB | 20 | Grand Balanced Choirs |
| 8 | Gospel & Soul | 21 | MIDI Melody Aux |
| 9 | Chamber Choir | 22 | MIDI Independent Aux |
| 10 | Cinematic Ensemble | 23 | Mono Friendly Studio |
| 11 | Dream Pop | 24 | Atmospheric Mirrors |
| 12 | Shoegaze Walls | 25 | Crowd & Room |
| 13 | Liminal Voices | 26 | Direct Ensemble |

---

## Mouse & Keyboard Controls

| Context | Action | Result |
| :--- | :--- | :--- |
| **Any Slider Bar** | Left-click + drag horizontally | Adjust parameter value |
| **Any Slider Bar** | Mouse wheel up / down | Step parameter up / down by one increment |
| **Interactive Stage (`STAGE`)** | Click a voice orb | Select voice for editing (`Delay`, `Depth`, `Fine`) |
| **Interactive Stage (`STAGE`)** | Left-click + drag a voice orb | Horizontal = **Pan (L/R)**, Vertical = **Depth (Near/Far)** |
| **Quick Manual (`? Manual`)** | Mouse wheel | Scroll manual smoothly |
| **Quick Manual (`? Manual`)** | `Up` / `Down` arrows | Scroll up / down (`70 px` steps) |
| **Quick Manual (`? Manual`)** | `Page Up` / `Page Down` | Scroll one page (`260 px` steps) |
| **Quick Manual (`? Manual`)** | `Esc` | Close quick manual |

---

## Project State, Compatibility & Automation

- **Project Persistence (`@serialize`, `stateVersion 322`):** Saves the active preset index, active UI tab, bank, `Solo Lead` memory, `Keep MIDI source` and `Keep color` locks, selected voice, UI language (`ES` / `EN`), all **6 user memory slots (`A`, `B`, `User 1–4`)**, and the **Undo/Redo** buffer inside your REAPER project.
- **Transient Audition States:** Individual voice solo (`soloVoice`), `MONO CHECK`, and `? Manual` intentionally reset to off when reopening a project.
- **Backward Compatibility:** Hidden sliders `101–109` and `111–113` are retained as inactive placeholders solely to preserve parameter alignment with legacy v3.0 projects.
- **REAPER Automation:** Native JSFX sliders remain hidden (`slider_show(-1, 0)`) in favor of the custom Amber Studio UI, while all active parameters remain automatable through REAPER's track envelopes (`touch()` / `slider_automate()`).

---

## Troubleshooting

- **Silence when `CHOIR SOLO ON` is enabled:** Check `MONITOR` to verify incoming signal level, F0 confidence (`Natural OLA`), or incoming MIDI notes (`WAIT MIDI` status). In `MIDI Notes`, `MIDI Chord`, `MIDI Melody`, `MIDI Voices`, or `Direct MIDI gate`, harmonies remain silent until valid MIDI notes arrive.
- **Stuck MIDI notes or lingering tails:** Click **`MIDI PANIC`** in `SETUP`. AUREA also automatically clears held MIDI notes and voice tails on REAPER transport stop/start or timeline jumps.
- **Phase hollowing in mono:** Open `SOUND`, enable **`MONO CHECK`**, raise **`Stereo safety`** and **`Mono bass`**, and watch the stereo correlation readout in `MONITOR` (keep it at or above `0.00`).
- **Sibilant harmonies:** Increase **`De-ess`** in `SOUND` (only affects harmony voices and their satellites) or lower **`Low pass`**.
- **Thin or canceling input in Direct mode:** Enable **`Mid rescue`** in `SETUP` or switch **`Input`** from `Mid` to `L` or `R`.

---

## Credits & Version

- **Current Version:** `v3.2.2` — Amber Studio UI (ES/EN + Interactive Quick Manual) and preset revision; DSP core from v3.1.
- **Inspiration:** Original REAPER JSFX implementation inspired by the Vocal OLA approach in *Tidal Layers*.
