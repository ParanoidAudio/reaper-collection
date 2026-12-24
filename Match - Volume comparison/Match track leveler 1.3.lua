-- @description MATCH | Igualador de Dos Pistas (Medidores A/B + Proteccion de Picos + ES/EN + Manual)
-- @version 1.3
-- Creado por Julio Guzman
-- ReaScript Lua para REAPER. Sin extensiones (sin SWS ni ReaImGui).
-- Compara medidores de pistas (promedio energetico de picos muestreados 1/2; NO RMS/LUFS).
-- Solo modifica D_VOL de la pista objetivo (B) al completar una medicion valida.

local r = reaper

local EXT_SECTION    = "MatchTrackLeveler"
local MANUAL_VERSION = "1.3"

local lang = r.GetExtState(EXT_SECTION, "lang")
if lang ~= "es" and lang ~= "en" then lang = "es" end

-- === DICCIONARIO BILINGÜE (ES / EN) ===
local I18N = {
  es = {
    win_title       = "MATCH v1.3 | Igualador de dos pistas | ParanoidAudio",
    subtitle        = "IGUALADOR DE DOS PISTAS  |  v1.3 | ParanoidAudio",
    btn_swap        = "Invertir A / B",
    btn_manual      = "? Manual",
    pick_placeholder= "Seleccionar pista...",
    panel_a         = "A / REFERENCIA",
    panel_b         = "B / OBJETIVO",
    fader_fmt       = "Fader %+.1f dB",
    fader_none      = "Fader --",
    tag_intact      = "Intacto",
    tag_adjustable  = "Ajustable",
    btn_use_a       = "Usar seleccion mixer como A",
    btn_use_b       = "Usar mixer como B",
    btn_follow_on   = "Seguir B: ON",
    btn_follow_off  = "Seguir B: OFF",
    lbl_duration    = "Medicion",
    mode_peak       = "Modo: pico maximo",
    mode_avg        = "Modo: promedio de picos",
    prot_on         = "Proteccion picos: ON",
    prot_off        = "Proteccion picos: OFF",
    measuring_pct   = "Midiendo... %d%%",
    btn_cancel      = "Cancelar",
    hint_measuring  = "No cambies el fader ni la posicion de reproduccion.",
    btn_run         = "MEDIR Y AJUSTAR B A A",
    res_line1       = "A: %+.1f dB   B: %+.1f dB   Ajuste: %+.1f dB",
    res_line2       = "Fader B: %+.1f -> %+.1f dB  |  B estimado: %+.1f dB",
    hint_ready      = "Solo se modifica B. Limite de ajuste: +/-18 dB.",
    hint_pick       = "Selecciona dos pistas distintas en los paneles A y B.",
    footer_note     = "Medicion aproximada de medidores 1/2; no es RMS ni LUFS.",
    st_init         = "Selecciona referencia y objetivo. Reproduce el fragmento.",
    st_proj_chg     = "Cambiaste de proyecto.",
    st_pick_two     = "Elige dos pistas diferentes.",
    st_unmute       = "Desactiva el mute en ambas pistas.",
    st_auto_mode    = "Pon la pista objetivo en Trim/Read y desactiva la automatizacion global.",
    st_fader_inf    = "El fader objetivo esta en -inf. Subelo antes de medir.",
    st_play_needed  = "Reproduce el proyecto (sin grabar) para medir.",
    st_cancelled    = "Medicion cancelada. Faders intactos.",
    st_measuring    = "Midiendo... No cambies los faders ni la reproduccion.",
    st_low_audio    = "No hay suficiente audio en ambas pistas. No se modifico nada.",
    st_low_level    = "Nivel insuficiente. No se modifico nada.",
    st_fader_moved  = "Los faders cambiaron. Vuelve a medir.",
    st_reaper_fail  = "REAPER no confirmo el valor solicitado. Revisa la pista.",
    st_done_lim     = "Ajustado con limite de seguridad. Revisa el resultado.",
    st_done_ok      = "Ajuste realizado. Referencia intacta. Ctrl+Z para deshacer.",
    st_guard_cancel = "%s Medicion cancelada.",
    st_trk_changed  = "Cambio de pista o fader. No se aplico el ajuste.",
    st_play_jump    = "Salto de reproduccion. Vuelve a medir sin saltos ni bucle.",
    st_meter_err    = "Lectura de medidor invalida.",
    st_no_tracks    = "No hay pistas.",
    st_track_picked = "Listo. Reproduce y pulsa Medir y ajustar.",
    st_sel_one      = "Selecciona solo una pista (o A y una B).",
    st_sel_diff     = "Selecciona una pista distinta de la otra en el mixer.",
    st_captured     = "Pista %s tomada del mixer. Lista para medir.",
    st_swapped      = "Referencias invertidas. Seguimiento B desactivado.",
    st_follow_off   = "Seguimiento desactivado.",
    st_err_manual   = "Manual abierto integrado (no se pudo crear ventana externa).",
    undo_label      = "MATCH: igualar nivel de pista",
    man_title       = "MANUAL RAPIDO  |  MATCH v1.3 | ParanoidAudio",
    back_btn        = "Volver",
    up_btn          = "Subir",
    down_btn        = "Bajar",
    footer_man      = "Rueda: scroll  •  Esc: volver"
  },
  en = {
    win_title       = "MATCH v1.3 | Two-Track Leveler |ParanoidAudio",
    subtitle        = "TWO-TRACK LEVELER  |  v1.3 |ParanoidAudio",
    btn_swap        = "Swap A / B",
    btn_manual      = "? Manual",
    pick_placeholder= "Select track...",
    panel_a         = "A / REFERENCE",
    panel_b         = "B / TARGET",
    fader_fmt       = "Fader %+.1f dB",
    fader_none      = "Fader --",
    tag_intact      = "Intact",
    tag_adjustable  = "Adjustable",
    btn_use_a       = "Use mixer selection as A",
    btn_use_b       = "Use mixer as B",
    btn_follow_on   = "Follow B: ON",
    btn_follow_off  = "Follow B: OFF",
    lbl_duration    = "Duration",
    mode_peak       = "Mode: max peak",
    mode_avg        = "Mode: peak average",
    prot_on         = "Peak protection: ON",
    prot_off        = "Peak protection: OFF",
    measuring_pct   = "Measuring... %d%%",
    btn_cancel      = "Cancel",
    hint_measuring  = "Do not move faders or jump playback position.",
    btn_run         = "MEASURE & MATCH B TO A",
    res_line1       = "A: %+.1f dB   B: %+.1f dB   Gain: %+.1f dB",
    res_line2       = "Fader B: %+.1f -> %+.1f dB  |  Est. B: %+.1f dB",
    hint_ready      = "Only track B is modified. Gain limit: +/-18 dB.",
    hint_pick       = "Select two different tracks in panels A and B.",
    footer_note     = "Approximate Ch 1/2 meter measurement; not RMS or LUFS.",
    st_init         = "Select reference and target tracks, then play the passage.",
    st_proj_chg     = "Active project changed.",
    st_pick_two     = "Choose two different tracks.",
    st_unmute       = "Unmute both tracks first.",
    st_auto_mode    = "Set target track to Trim/Read and disable global automation override.",
    st_fader_inf    = "Target fader is at -inf. Raise it before measuring.",
    st_play_needed  = "Start playback (not recording) to measure.",
    st_cancelled    = "Measurement cancelled. Faders untouched.",
    st_measuring    = "Measuring... Do not change faders or playback.",
    st_low_audio    = "Not enough audio on both tracks. Nothing modified.",
    st_low_level    = "Insufficient signal level. Nothing modified.",
    st_fader_moved  = "Faders changed during measurement. Please measure again.",
    st_reaper_fail  = "REAPER did not confirm the requested fader value. Check the track.",
    st_done_lim     = "Matched with safety limit applied. Review the result.",
    st_done_ok      = "Match applied. Reference untouched. Press Ctrl+Z to undo.",
    st_guard_cancel = "%s Measurement cancelled.",
    st_trk_changed  = "Track or fader changed. No adjustment applied.",
    st_play_jump    = "Playback jump detected. Measure again without jumps or looping.",
    st_meter_err    = "Invalid meter reading.",
    st_no_tracks    = "No tracks in project.",
    st_track_picked = "Ready. Play the audio and click Measure & Match.",
    st_sel_one      = "Select only one track (or A plus one B).",
    st_sel_diff     = "Select a track different from the other slot in the mixer.",
    st_captured     = "Track %s captured from mixer. Ready to measure.",
    st_swapped      = "Reference and target swapped. Follow B disabled.",
    st_follow_off   = "Follow B disabled.",
    st_err_manual   = "Opened built-in manual (external window could not be written).",
    undo_label      = "MATCH: match track volume level",
    man_title       = "QUICK MANUAL  |  MATCH v1.3 | ParanoidAudio",
    back_btn        = "Back",
    up_btn          = "Up",
    down_btn        = "Down",
    footer_man      = "Wheel: scroll  •  Esc: back"
  }
}

local function T(key)
  local tbl = I18N[lang] or I18N.es
  return tbl[key] or I18N.es[key] or key
end

-- === ESTADO GENERAL ===
local proj = r.EnumProjects(-1, "")
local ref, dst = r.GetSelectedTrack(proj, 0), r.GetSelectedTrack(proj, 1)
local durations = {3, 5, 10, 20}
local di, peakmode, protect = 2, false, true
local maxgain, ceiling, gate = 18, -1, -60
local job, result = nil, nil
local status_key, status_args = "st_init", {}
local lastclick = false
local followB = false
local previousSelection = nil
local ui = {
  manual_overlay = false,
  manual_scroll = 0,
  pending_manual_reopen = nil
}

local function set_status(key, ...)
  status_key = key
  status_args = {...}
end

local function get_status_text()
  local fmt = T(status_key)
  if #status_args > 0 then
    local resolved = {}
    for i, v in ipairs(status_args) do
      if type(v) == "table" and v.tkey then
        resolved[i] = T(v.tkey)
      else
        resolved[i] = v
      end
    end
    local ok, s = pcall(string.format, fmt, table.unpack(resolved))
    return ok and s or fmt
  end
  return fmt
end

-- === UTILIDADES Y MOTOR DE MEDICIÓN (INTACTO) ===
local function clamp(x, a, b) return math.max(a, math.min(b, x)) end
local function db(x) return 20 * math.log(math.max(x, 1e-12), 10) end
local function amp(x) return 10 ^ (x / 20) end
local function valid(t) return t and r.ValidatePtr2(proj, t, "MediaTrack*") end
local function val(t, k) return r.GetMediaTrackInfo_Value(t, k) end
local function sameproject() return r.EnumProjects(-1, "") == proj end

local function track_label(t)
  if not valid(t) then return T("pick_placeholder") end
  local _, n = r.GetTrackName(t, "")
  return string.format("%d | %s", val(t, "IP_TRACKNUMBER"), n)
end

local function modeok(t)
  local global = r.GetGlobalAutomationOverride()
  return r.GetTrackAutomationMode(t) == 0 and (global == -1 or global == 0 or global == 5)
end

local function playing()
  return (r.GetPlayStateEx(proj) & 1) == 1 and (r.GetPlayStateEx(proj) & 4) == 0
end

local function peak(t)
  local a, b = r.Track_GetPeakInfo(t, 0), r.Track_GetPeakInfo(t, 1)
  if not a or not b or a ~= a or b ~= b or a < 0 or b < 0 then return nil end
  return math.sqrt((a * a + b * b) / 2), math.max(a, b)
end

local function guard()
  if not sameproject() then return "st_proj_chg" end
  if not valid(ref) or not valid(dst) or ref == dst then return "st_pick_two" end
  if val(ref, "B_MUTE") ~= 0 or val(dst, "B_MUTE") ~= 0 then return "st_unmute" end
  if not modeok(dst) then return "st_auto_mode" end
  if val(dst, "D_VOL") <= 0 then return "st_fader_inf" end
  if not playing() then return "st_play_needed" end
  return nil
end

local function cancel(key, ...)
  job = nil
  if key then
    set_status(key, ...)
  else
    set_status("st_cancelled")
  end
end

local function start()
  local err = guard()
  if err then set_status(err); return end
  result = nil
  local now = r.time_precise()
  job = {
    a = ref, b = dst,
    va = val(ref, "D_VOL"), vb = val(dst, "D_VOL"),
    start = now, last = now,
    pos = r.GetPlayPositionEx(proj),
    sumA = 0, sumB = 0, ta = 0, tb = 0, pa = 0, pb = 0, n = 0,
    duration = durations[di], peakmode = peakmode, protect = protect
  }
  set_status("st_measuring")
end

local function calc(j)
  if j.ta < 0.45 or j.tb < 0.45 or j.n < 10 then return nil, "st_low_audio" end
  local a = j.peakmode and j.pa or math.sqrt(j.sumA / j.ta)
  local b = j.peakmode and j.pb or math.sqrt(j.sumB / j.tb)
  if a <= 0 or b <= 0 then return nil, "st_low_level" end
  local da, dd = db(a), db(b)
  local requested = da - dd
  local old = db(j.vb)
  local correction = clamp(requested, -maxgain, maxgain)
  local adjusted = clamp(old + correction, -90, 12)
  correction = adjusted - old
  if j.protect and j.pb > 0 then
    correction = math.min(correction, math.max(-maxgain, ceiling - db(j.pb)))
    adjusted = clamp(old + correction, -90, 12)
    correction = adjusted - old
  end
  return {
    a = da, b = dd, old = old, new = adjusted,
    delta = correction, requested = requested,
    estimate = dd + correction,
    limited = math.abs(correction - requested) > 0.05
  }
end

local function finish(j)
  local out, err_k = calc(j)
  if not out then cancel(err_k); return end
  local e = guard()
  if e then cancel(e); return end
  if math.abs(val(ref, "D_VOL") - j.va) > 0.000001 or math.abs(val(dst, "D_VOL") - j.vb) > 0.000001 then
    cancel("st_fader_moved"); return
  end
  if math.abs(out.delta) > 0.005 then
    r.Undo_BeginBlock2(proj)
    local ok = r.SetMediaTrackInfo_Value(dst, "D_VOL", amp(out.new))
    local actual = val(dst, "D_VOL")
    r.TrackList_AdjustWindows(false)
    r.UpdateArrange()
    r.Undo_EndBlock2(proj, T("undo_label"), -1)
    if not ok or math.abs(actual - amp(out.new)) > 0.00001 then
      cancel("st_reaper_fail"); return
    end
    out.new = db(actual)
    out.delta = out.new - out.old
    out.estimate = out.b + out.delta
  end
  result = out
  job = nil
  set_status(out.limited and "st_done_lim" or "st_done_ok")
end

local function tick()
  if not job then return end
  local j = job
  local err = guard()
  if err then cancel("st_guard_cancel", { tkey = err }); return end
  if ref ~= j.a or dst ~= j.b
     or math.abs(val(ref, "D_VOL") - j.va) > 0.000001
     or math.abs(val(dst, "D_VOL") - j.vb) > 0.000001 then
    cancel("st_trk_changed"); return
  end
  local now = r.time_precise()
  local dt = now - j.last
  if dt < 0.025 then return end
  local p = r.GetPlayPositionEx(proj)
  if math.abs((p - j.pos) - dt * r.Master_GetPlayRate(proj)) > 0.4 then
    cancel("st_play_jump"); return
  end
  j.last = now
  j.pos = p
  local a, pa = peak(ref)
  local b, pb = peak(dst)
  if not a or not b then cancel("st_meter_err"); return end
  local w = math.min(dt, 0.15)
  if a >= amp(gate) then j.sumA = j.sumA + a * a * w; j.ta = j.ta + w end
  if b >= amp(gate) then j.sumB = j.sumB + b * b * w; j.tb = j.tb + w end
  j.pa = math.max(j.pa, pa)
  j.pb = math.max(j.pb, pb)
  j.n = j.n + 1
  if now - j.start >= j.duration then finish(j) end
end

-- === MANUAL INDEPENDIENTE REDIMENSIONABLE (CON FALLBACK INTEGRADO) ===
local MANUAL_SCRIPT_SOURCE = [===[
-- @description MATCH Track Leveler — Ventana de Manual (auto-generado)
-- @version 1.3

local r = reaper
local EXT_SECTION = "MatchTrackLeveler"
local MANUAL_VERSION = "1.3"

local lang = r.GetExtState(EXT_SECTION, "lang")
if lang ~= "es" and lang ~= "en" then lang = "es" end

local DEFAULT_ZOOM = 1.15
local font_zoom = tonumber(r.GetExtState(EXT_SECTION, "manual_zoom")) or DEFAULT_ZOOM
if font_zoom < 0.75 or font_zoom > 2.40 then font_zoom = DEFAULT_ZOOM end

local DATA = {
  es = {
    win_title = "Manual — MATCH Igualador de Dos Pistas",
    header = "Manual Rápido — Guía de Igualación A / B",
    header_short = "Manual — MATCH",
    close_btn = "Cerrar",
    footer = "Arrastra bordes para redimensionar  •  Ctrl+Rueda o A-/A+: zoom  •  Esc: cerrar",
    sections = {
      {
        title = "1. Flujo de trabajo rápido",
        entries = {
          { col = {0.31, 0.83, 0.75}, head = "Elegir pista A (Referencia) y pista B (Objetivo)",
            desc = "Selecciona ambas pistas desde sus menús desplegables o captúralas directamente del mixer con 'Usar selección mixer como A/B'. La pista A nunca se modifica; solo se ajusta el fader (D_VOL) de B." },
          { col = {0.92, 0.73, 0.43}, head = "Reproducir y pulsar 'MEDIR Y AJUSTAR B A A'",
            desc = "Inicia la reproducción en el fragmento representativo (sin grabar) y pulsa el botón principal. Durante la ventana elegida (3, 5, 10 o 20 s) no muevas faders ni saltes de posición." },
          { col = {0.28, 0.76, 0.56}, head = "Deshacer al instante y seguimiento en el mixer",
            desc = "Cada ajuste crea un único bloque de Undo en REAPER (Ctrl+Z restaura el fader B). Activa 'Seguir B: ON' para que el objetivo cambie automáticamente al seleccionar otra pista en el mixer (nunca durante una medición activa)." }
        }
      },
      {
        title = "2. Modos de medición y protecciones",
        entries = {
          { col = {0.31, 0.83, 0.75}, head = "Promedio de picos vs Pico máximo",
            desc = "Promedio de picos calcula el promedio energético de las lecturas de los medidores 1/2 (con puerta de silencio a -60 dB). Pico máximo iguala el transitorio más alto detectado. Nota: es medición aproximada de medidores 1/2, no RMS ni LUFS." },
          { col = {0.92, 0.73, 0.43}, head = "Protección de picos (-1 dB) y límites",
            desc = "Con 'Protección picos: ON', la subida en B se frena si su pico máximo proyectado superaría -1 dB. Además, el cambio máximo por medición está acotado a +/-18 dB y el fader B queda dentro de -90 a +12 dB." },
          { col = {0.86, 0.36, 0.40}, head = "Condiciones de seguridad obligatorias",
            desc = "Ambas pistas deben ser distintas y no estar silenciadas (Mute). La pista B debe estar en modo Trim/Read (sin global automation override) y con el fader por encima de -inf. Saltos de reproducción o bucles cancelan la medición sin tocar nada." }
        }
      },
      {
        title = "3. Controles y atajos",
        entries = {
          { col = {0.31, 0.83, 0.75}, head = "Invertir A / B",
            desc = "Intercambia al instante la referencia y el objetivo (desactiva automáticamente 'Seguir B' para evitar cambios accidentales)." },
          { col = {0.92, 0.73, 0.43}, head = "Atajos de teclado",
            desc = "Espacio: Play/Stop del transporte de REAPER (cuando no está midiendo). Esc: cancela la medición en curso o cierra la ventana. Ctrl+Z en REAPER: deshace el ajuste aplicado a B." }
        }
      }
    }
  },
  en = {
    win_title = "Manual — MATCH Two-Track Leveler",
    header = "Quick Manual — A / B Level Matching Guide",
    header_short = "Manual — MATCH",
    close_btn = "Close",
    footer = "Drag edges to resize  •  Ctrl+Wheel or A-/A+: zoom  •  Esc: close",
    sections = {
      {
        title = "1. Quick Workflow",
        entries = {
          { col = {0.31, 0.83, 0.75}, head = "Select Track A (Reference) and Track B (Target)",
            desc = "Pick tracks via the dropdown menus or capture them from REAPER's mixer with 'Use mixer selection as A/B'. Track A is never modified; only Track B's volume fader (D_VOL) is adjusted." },
          { col = {0.92, 0.73, 0.43}, head = "Play audio and click 'MEASURE & MATCH B TO A'",
            desc = "Start playback over a representative section (not recording) and click the main button. Avoid moving faders or jumping playback during the chosen window (3, 5, 10, or 20 s)." },
          { col = {0.28, 0.76, 0.56}, head = "Instant Undo & Mixer Follow",
            desc = "Every match creates a single REAPER Undo block (Ctrl+Z restores Track B's fader). Enable 'Follow B: ON' to automatically update Track B when you select another track in the mixer (never changes mid-measurement)." }
        }
      },
      {
        title = "2. Measurement Modes & Safety Guards",
        entries = {
          { col = {0.31, 0.83, 0.75}, head = "Peak Average vs Max Peak",
            desc = "Peak Average computes the energy average of sampled Ch 1/2 peak meter readings (gated at -60 dB). Max Peak matches the highest transient peak detected. Note: this is approximate Ch 1/2 meter sampling, not RMS or LUFS." },
          { col = {0.92, 0.73, 0.43}, head = "Peak Protection (-1 dB) & Limits",
            desc = "With 'Peak protection: ON', upward gain on Track B is capped so its projected peak never crosses -1 dB. Gain per run is clamped to +/-18 dB and the target fader stays within -90 to +12 dB." },
          { col = {0.86, 0.36, 0.40}, head = "Required Safety Conditions",
            desc = "Both tracks must be distinct and unmuted. Track B must be in Trim/Read mode (with no global automation override) and above -inf dB. Playback jumps or loops cancel the measurement without touching faders." }
        }
      },
      {
        title = "3. Controls & Shortcuts",
        entries = {
          { col = {0.31, 0.83, 0.75}, head = "Swap A / B",
            desc = "Instantly swaps the reference and target tracks (automatically disables 'Follow B' to prevent accidental reassignment)." },
          { col = {0.92, 0.73, 0.43}, head = "Keyboard Shortcuts",
            desc = "Space: toggles REAPER transport Play/Stop (when idle). Esc: cancels an active measurement or closes the window. Ctrl+Z in REAPER: undoes the fader change on Track B." }
        }
      }
    }
  }
}

local scroll_y, max_scroll, last_cap, last_hb = 0, 0, 0, 0
local last_win = { dock = 0, x = nil, y = nil, w = 720, h = 600 }

local function clamp(v, a, b) return math.max(a, math.min(b, v)) end
local function hit(x, y, w, h) return gfx.mouse_x >= x and gfx.mouse_x <= x + w and gfx.mouse_y >= y and gfx.mouse_y <= y + h end
local function wrap(s, mw)
  local out, cur = {}, ""
  for word in s:gmatch("%S+") do
    local t = cur == "" and word or (cur .. " " .. word)
    if gfx.measurestr(t) > mw and cur ~= "" then out[#out + 1] = cur; cur = word else cur = t end
  end
  if cur ~= "" then out[#out + 1] = cur end
  return out
end

local function load_state()
  local str = r.GetExtState(EXT_SECTION, "manual_win_state")
  local d, x, y, w, h = str:match("([^,]+),([^,]+),([^,]+),([^,]+),([^,]+)")
  d, x, y, w, h = tonumber(d), tonumber(x), tonumber(y), tonumber(w), tonumber(h)
  if w and h and w >= 340 and h >= 260 then last_win = { dock=d or 0, x=x, y=y, w=w, h=h } end
end
local function save_state()
  if last_win.x and last_win.y and last_win.w >= 340 and last_win.h >= 260 then
    r.SetExtState(EXT_SECTION, "manual_win_state", string.format("%d,%d,%d,%d,%d", last_win.dock or 0, last_win.x, last_win.y, last_win.w, last_win.h), true)
  end
end
local function on_exit() r.SetExtState(EXT_SECTION, "manual_hb", "0", false); save_state() end

local function loop()
  local now = r.time_precise()
  if now - last_hb >= 0.2 then
    r.SetExtState(EXT_SECTION, "manual_hb", tostring(now), false)
    r.SetExtState(EXT_SECTION, "manual_ver", MANUAL_VERSION, false)
    last_hb = now
  end
  local ext_l = r.GetExtState(EXT_SECTION, "lang")
  if (ext_l == "es" or ext_l == "en") and ext_l ~= lang then lang = ext_l end
  local cmd = r.GetExtState(EXT_SECTION, "manual_cmd")
  if cmd == "close" then r.SetExtState(EXT_SECTION, "manual_cmd", "", false); on_exit(); return end
  if cmd == "focus" then
    r.SetExtState(EXT_SECTION, "manual_cmd", "", false)
    local d, wx, wy = gfx.dock(-1, 0, 0, 0, 0)
    local cw, ch = gfx.w, gfx.h
    gfx.quit()
    gfx.init(DATA[lang].win_title, cw, ch, d, wx, wy)
  end
  local key = gfx.getchar()
  if key < 0 or key == 27 then on_exit(); return end
  local w, h = gfx.w, gfx.h
  if w >= 340 and h >= 260 then
    local d, wx, wy = gfx.dock(-1, 0, 0, 0, 0)
    last_win = { dock=d, x=wx, y=wy, w=w, h=h }
  end
  local cap = gfx.mouse_cap
  local click = (cap & 1 == 1) and (last_cap & 1 == 0)
  if (cap & 4 == 4) and gfx.mouse_wheel ~= 0 then
    font_zoom = clamp(math.floor((font_zoom + (gfx.mouse_wheel > 0 and 0.1 or -0.1)) * 20 + 0.5) / 20, 0.75, 2.40)
    r.SetExtState(EXT_SECTION, "manual_zoom", string.format("%.2f", font_zoom), true)
    gfx.mouse_wheel = 0
  end
  if key == 43 or key == 61 then font_zoom = clamp(font_zoom + 0.1, 0.75, 2.40); r.SetExtState(EXT_SECTION, "manual_zoom", string.format("%.2f", font_zoom), true) end
  if key == 45 then font_zoom = clamp(font_zoom - 0.1, 0.75, 2.40); r.SetExtState(EXT_SECTION, "manual_zoom", string.format("%.2f", font_zoom), true) end

  local data = DATA[lang] or DATA.es
  local ui_sc = clamp(math.sqrt((w / 680) * (h / 580)), 0.80, 1.45)
  local txt_sc = clamp(ui_sc * font_zoom, 0.80, 2.50)
  local hdr_h, ftr_h, pad = math.floor(46 * ui_sc), math.floor(26 * ui_sc), math.floor(16 * ui_sc)
  local view_y, view_h = hdr_h + 10, math.max(60, h - hdr_h - ftr_h - 18)
  local content_w = math.max(180, w - pad * 2 - 14)

  gfx.set(0.065, 0.085, 0.10, 1); gfx.rect(0, 0, w, h, 1)
  local f_sec, f_hd, f_bd = math.floor(15 * txt_sc), math.floor(13.5 * txt_sc), math.floor(12.5 * txt_sc)
  local ls = math.max(3, math.floor(3.5 * txt_sc))
  local y_cur, total_h = view_y - scroll_y, 6
  for _, sec in ipairs(data.sections) do
    gfx.setfont(1, "Segoe UI", f_sec, string.byte("b"))
    local _, sh = gfx.measurestr("Ag")
    if y_cur + sh >= hdr_h and y_cur <= h - ftr_h then
      gfx.set(0.31, 0.83, 0.75, 1); gfx.x, gfx.y = pad, y_cur; gfx.drawstr(sec.title)
    end
    y_cur = y_cur + sh + 8; total_h = total_h + sh + 8
    for _, en in ipairs(sec.entries) do
      gfx.setfont(1, "Segoe UI", f_hd, string.byte("b"))
      local hl = wrap(en.head, content_w - 28); local _, hh = gfx.measurestr("Ag")
      gfx.setfont(1, "Segoe UI", f_bd)
      local bl = wrap(en.desc, content_w - 28); local _, bh = gfx.measurestr("Ag")
      local ch = 16 + #hl * (hh + ls) + 4 + #bl * (bh + ls) - ls
      if y_cur + ch >= hdr_h and y_cur <= h - ftr_h then
        gfx.set(0.105, 0.14, 0.16, 1); gfx.rect(pad, y_cur, content_w, ch, 1)
        gfx.set(en.col[1], en.col[2], en.col[3], 1); gfx.rect(pad, y_cur, 5, ch, 1)
        local cy = y_cur + 8
        gfx.setfont(1, "Segoe UI", f_hd, string.byte("b")); gfx.set(0.90, 0.94, 0.94, 1)
        for _, ln in ipairs(hl) do gfx.x, gfx.y = pad + 14, cy; gfx.drawstr(ln); cy = cy + hh + ls end
        cy = cy + 3
        gfx.setfont(1, "Segoe UI", f_bd); gfx.set(0.72, 0.80, 0.82, 1)
        for _, ln in ipairs(bl) do gfx.x, gfx.y = pad + 14, cy; gfx.drawstr(ln); cy = cy + bh + ls end
      end
      y_cur = y_cur + ch + 8; total_h = total_h + ch + 8
    end
    y_cur = y_cur + 10; total_h = total_h + 10
  end
  max_scroll = math.max(0, total_h - view_h)
  if gfx.mouse_wheel ~= 0 then scroll_y = clamp(scroll_y - (gfx.mouse_wheel > 0 and 50 or -50), 0, max_scroll); gfx.mouse_wheel = 0 end
  scroll_y = clamp(scroll_y, 0, max_scroll)

  if max_scroll > 0 then
    local th = math.max(26, view_h * (view_h / total_h))
    local ty = view_y + (view_h - th) * (scroll_y / max_scroll)
    gfx.set(1, 1, 1, 0.08); gfx.rect(w - pad - 6, view_y, 6, view_h, 1)
    gfx.set(0.31, 0.83, 0.75, 0.75); gfx.rect(w - pad - 6, ty, 6, th, 1)
  end

  gfx.set(0.085, 0.115, 0.135, 1); gfx.rect(0, 0, w, hdr_h, 1)
  gfx.set(0.17, 0.24, 0.26, 1); gfx.line(0, hdr_h, w, hdr_h)
  gfx.setfont(1, "Segoe UI", math.floor(15 * ui_sc), string.byte("b")); gfx.set(0.31, 0.83, 0.75, 1)
  gfx.x, gfx.y = pad, hdr_h * 0.5 - 9; gfx.drawstr(w > 520 and data.header or data.header_short)

  local bh = math.floor(26 * ui_sc); local by = (hdr_h - bh) * 0.5
  local bx_cl = w - pad - 64
  local bx_ln = bx_cl - 58
  local bx_zp = bx_ln - 36
  local bx_zm = bx_zp - 36
  local function mbtn(x, bw, txt, bg)
    local ov = hit(x, by, bw, bh)
    gfx.set(bg[1], bg[2], bg[3], ov and 1 or 0.85); gfx.rect(x, by, bw, bh, 1)
    gfx.setfont(1, "Segoe UI", 12, string.byte("b")); local tw, th = gfx.measurestr(txt)
    gfx.set(0.92, 0.96, 0.96, 1); gfx.x, gfx.y = x + (bw - tw) * 0.5, by + (bh - th) * 0.5; gfx.drawstr(txt)
    return ov and click
  end
  if mbtn(bx_zm, 32, "A-", {0.17, 0.24, 0.27}) then font_zoom = clamp(font_zoom - 0.1, 0.75, 2.40); r.SetExtState(EXT_SECTION, "manual_zoom", string.format("%.2f", font_zoom), true) end
  if mbtn(bx_zp, 32, "A+", {0.17, 0.24, 0.27}) then font_zoom = clamp(font_zoom + 0.1, 0.75, 2.40); r.SetExtState(EXT_SECTION, "manual_zoom", string.format("%.2f", font_zoom), true) end
  if mbtn(bx_ln, 52, lang == "es" and "ES|en" or "es|EN", {0.14, 0.33, 0.30}) then
    lang = (lang == "es") and "en" or "es"; r.SetExtState(EXT_SECTION, "lang", lang, true)
  end
  if mbtn(bx_cl, 64, data.close_btn, {0.42, 0.20, 0.23}) then on_exit(); return end

  gfx.set(0.08, 0.105, 0.125, 1); gfx.rect(0, h - ftr_h, w, ftr_h, 1)
  gfx.setfont(1, "Segoe UI", 11); gfx.set(0.62, 0.70, 0.73, 1)
  local fw, fh = gfx.measurestr(data.footer)
  gfx.x, gfx.y = math.max(8, (w - fw) * 0.5), h - ftr_h + (ftr_h - fh) * 0.5; gfx.drawstr(data.footer)

  last_cap = cap; gfx.update(); r.defer(loop)
end

load_state()
if last_win.x and last_win.y then gfx.init(DATA[lang].win_title, last_win.w, last_win.h, last_win.dock, last_win.x, last_win.y)
else gfx.init(DATA[lang].win_title, last_win.w, last_win.h, last_win.dock) end
r.atexit(on_exit)
loop()
]===]

local function get_script_dir()
  local info = debug.getinfo(1, "S")
  local src = info and info.source or ""
  if src:sub(1, 1) == "@" then src = src:sub(2) end
  local dir = src:match("^(.*[/\\])")
  if dir and dir ~= "" then return dir end
  local sep = package.config:sub(1, 1)
  return r.GetResourcePath() .. sep .. "Scripts" .. sep
end

local function launch_manual_script()
  local sep = package.config:sub(1, 1)
  local path = get_script_dir() .. "Match_Manual_v1_3.lua"
  local f = io.open(path, "wb")
  if not f then
    path = r.GetResourcePath() .. sep .. "Scripts" .. sep .. "Match_Manual_v1_3.lua"
    f = io.open(path, "wb")
  end
  if not f then
    ui.manual_overlay = true
    ui.manual_scroll = 0
    set_status("st_err_manual")
    return
  end
  f:write(MANUAL_SCRIPT_SOURCE)
  f:close()
  local cmd_id = r.AddRemoveReaScript(true, 0, path, true)
  if cmd_id and cmd_id > 0 then
    r.Main_OnCommand(cmd_id, 0)
  else
    ui.manual_overlay = true
    ui.manual_scroll = 0
    set_status("st_err_manual")
  end
end

local function open_manual()
  r.SetExtState(EXT_SECTION, "lang", lang, true)
  local hb = tonumber(r.GetExtState(EXT_SECTION, "manual_hb")) or 0
  local running = (r.time_precise() - hb) < 0.8
  local running_ver = r.GetExtState(EXT_SECTION, "manual_ver")
  if running and running_ver == MANUAL_VERSION then
    r.SetExtState(EXT_SECTION, "manual_cmd", "focus", false)
    return
  end
  if running and running_ver ~= MANUAL_VERSION then
    r.SetExtState(EXT_SECTION, "manual_cmd", "close", false)
    ui.pending_manual_reopen = r.time_precise() + 0.18
    return
  end
  launch_manual_script()
end

-- === INTERFAZ RESPONSIVA Y PERSISTENCIA DE VENTANA ===
local DW, DH = 780, 552
local last_win = { dock = 0, x = nil, y = nil, w = DW, h = DH }
local last_win_save_t, last_win_str = 0, nil

local function load_window()
  local str = r.GetExtState(EXT_SECTION, "win_state_v1") or ""
  local d, x, y, w, h = str:match("^(%-?%d+),(%-?%d+),(%-?%d+),(%d+),(%d+)$")
  d, x, y, w, h = tonumber(d), tonumber(x), tonumber(y), tonumber(w), tonumber(h)
  if d and x and y and w and h and w >= 540 and h >= 360 and w <= 16000 and h <= 16000 then
    last_win = { dock = d, x = x, y = y, w = w, h = h }
  end
end

local function save_window(force)
  if last_win.w >= 540 and last_win.h >= 360 and last_win.x and last_win.y then
    local s = string.format("%d,%d,%d,%d,%d", math.floor(last_win.dock or 0), math.floor(last_win.x), math.floor(last_win.y), math.floor(last_win.w), math.floor(last_win.h))
    if s ~= last_win_str and (force or r.time_precise() - last_win_save_t > 0.35) then
      r.SetExtState(EXT_SECTION, "win_state_v1", s, true)
      last_win_str = s
      last_win_save_t = r.time_precise()
    end
  end
end

local C = {
  bg     = {0.065, 0.085, 0.10},
  panel  = {0.105, 0.14,  0.16},
  text   = {0.90,  0.94,  0.94},
  muted  = {0.62,  0.70,  0.73},
  accent = {0.31,  0.83,  0.75},
  gold   = {0.92,  0.73,  0.43},
  line   = {0.17,  0.24,  0.26},
  active = {0.14,  0.33,  0.30},
  hover  = {0.17,  0.26,  0.29}
}

local scale, ox, oy, mx, my = 1, 0, 0, 0, 0
local clicked = false

local function col(c, a) gfx.set(c[1], c[2], c[3], a or 1) end

local function rect(x, y, w, h, c)
  col(c)
  gfx.rect(ox + x * scale, oy + y * scale, math.max(0, w * scale), math.max(0, h * scale), 1)
end

local function font(sz, bold)
  gfx.setfont(1, "Arial", math.max(8, math.floor((sz or 15) * scale + 0.5)), bold and string.byte("b") or 0)
end

local function shorten(s, maxw)
  if not maxw or gfx.measurestr(s) <= maxw * scale then return s end
  local base = s
  while #base > 0 and gfx.measurestr(base .. "...") > maxw * scale do
    local p = utf8.offset(base, -1)
    base = base:sub(1, (p or #base) - 1)
  end
  return base .. "..."
end

local function text(x, y, s, c, sz, maxw, align, bold)
  font(sz, bold)
  s = shorten(s, maxw)
  col(c or C.text)
  local sw = gfx.measurestr(s) / scale
  if align == "center" then x = x + (maxw - sw) / 2
  elseif align == "right" then x = x + maxw - sw end
  gfx.x = ox + x * scale
  gfx.y = oy + y * scale
  gfx.drawstr(s)
end

local function button(x, y, w, h, s, fn, enabled, active, sz)
  local hover = mx >= x and mx < x + w and my >= y and my < y + h
  rect(x, y, w, h, active and C.active or (hover and enabled and C.hover or C.panel))
  font(sz or 15)
  local _, sh = gfx.measurestr(s)
  text(x + 6, y + (h - sh / scale) / 2, s, enabled and (active and C.accent or C.text) or C.muted, sz or 15, w - 12, "center")
  if clicked and hover and enabled then clicked = false; fn() end
end

local function draw_lang_toggle(x, y, w, h, enabled)
  local half = w * 0.5
  local o_es = enabled and mx >= x and mx < x + half and my >= y and my < y + h
  local o_en = enabled and mx >= x + half and mx < x + w and my >= y and my < y + h
  rect(x, y, half, h, lang == "es" and C.active or (o_es and C.hover or C.panel))
  rect(x + half, y, half, h, lang == "en" and C.active or (o_en and C.hover or C.panel))
  rect(x + half, y, 1, h, C.line)
  font(13, true)
  local _, sh = gfx.measurestr("ES")
  text(x, y + (h - sh / scale) / 2, "ES", lang == "es" and C.accent or C.muted, 13, half, "center", true)
  text(x + half, y + (h - sh / scale) / 2, "EN", lang == "en" and C.accent or C.muted, 13, half, "center", true)
  if clicked and enabled then
    if o_es and lang ~= "es" then
      clicked = false; lang = "es"; r.SetExtState(EXT_SECTION, "lang", lang, true)
    elseif o_en and lang ~= "en" then
      clicked = false; lang = "en"; r.SetExtState(EXT_SECTION, "lang", lang, true)
    end
  end
end

local function pick(which)
  local tracks, items = {}, {}
  for i = 0, r.CountTracks(proj) - 1 do
    local t = r.GetTrack(proj, i)
    tracks[#tracks + 1] = t
    local _, n = r.GetTrackName(t, "")
    n = n:gsub("[|!#<>%c]", " ")
    items[#items + 1] = string.format("%d - %s", i + 1, n)
  end
  if #items == 0 then set_status("st_no_tracks"); return end
  gfx.x = gfx.mouse_x
  gfx.y = gfx.mouse_y
  local choice = gfx.showmenu(table.concat(items, "|"))
  if tracks[choice] then
    if which == 1 then ref = tracks[choice] else dst = tracks[choice]; followB = false end
    result = nil
    set_status("st_track_picked")
  end
end

local function captureSelection(which, quiet)
  if job or not sameproject() then return false end
  local chosen = nil
  local other = (which == 1) and dst or ref
  local count = r.CountSelectedTracks(proj)
  for i = 0, count - 1 do
    local t = r.GetSelectedTrack(proj, i)
    if valid(t) and t ~= other then
      if chosen then
        if not quiet then set_status("st_sel_one") end
        return false
      end
      chosen = t
    end
  end
  if not chosen then
    if not quiet then set_status("st_sel_diff") end
    return false
  end
  if which == 1 then
    if chosen ~= ref then ref = chosen; result = nil end
  else
    if chosen ~= dst then dst = chosen; result = nil end
  end
  if not quiet then set_status("st_captured", which == 1 and "A" or "B") end
  return true
end

local function followSelection()
  if not sameproject() then previousSelection = nil; return end
  local ids = {}
  for i = 0, r.CountSelectedTracks(proj) - 1 do
    ids[#ids + 1] = tostring(r.GetSelectedTrack(proj, i))
  end
  local key = table.concat(ids, "|")
  local changed = key ~= previousSelection
  previousSelection = key
  if changed and followB and not job then captureSelection(2, true) end
end

local function meter(t, x, y, w, c)
  local p
  if valid(t) and sameproject() then local _, v = peak(t); p = v end
  local v = p and db(p) or -120
  rect(x, y, w, 12, C.line)
  rect(x, y, w * clamp((v + 60) / 66, 0, 1), 12, c)
  for _, d in ipairs({-48, -36, -24, -12, 0}) do
    local xx = x + w * (d + 60) / 66
    rect(xx, y, 1, 12, C.bg)
  end
  text(x, y + 16, "-60", C.muted, 11)
  text(x, y + 16, "0 dB", C.muted, 11, w * 60 / 66, "right")
  return v
end

-- === MANUAL INTEGRADO (FALLBACK) ===
local function wrap_px(s, max_w)
  local out, cur = {}, ""
  for word in tostring(s):gmatch("%S+") do
    local t = cur == "" and word or (cur .. " " .. word)
    if gfx.measurestr(t) > max_w and cur ~= "" then out[#out + 1] = cur; cur = word else cur = t end
  end
  if cur ~= "" then out[#out + 1] = cur end
  return out
end

local function draw_manual_overlay(W, H)
  local data = (lang == "es") and {
    {"1. Flujo rápido", "Elige pista A (Referencia) y pista B (Objetivo) desde los desplegables o el mixer. Inicia la reproducción (sin grabar) y pulsa MEDIR Y AJUSTAR B A A. Solo se ajusta D_VOL de B; Ctrl+Z en REAPER deshace el cambio."},
    {"2. Modos de medición", "Promedio de picos calcula el promedio energético de picos muestreados 1/2 (puerta -60 dB). Pico máximo iguala el transitorio más alto. Es una lectura aproximada de medidores 1/2, no RMS ni LUFS."},
    {"3. Seguridad y límites", "Protección picos ON frena la subida para no superar -1 dB en B. Límite de ajuste +/-18 dB (fader B entre -90 y +12 dB). Requiere pistas distintas, sin mute, B en Trim/Read y reproducción continua sin saltos."},
    {"4. Atajos", "Espacio: Play/Stop (en reposo). Esc: cerrar manual, cancelar medición o salir. Seguir B: actualiza automáticamente la pista objetivo al seleccionarla en el mixer."}
  } or {
    {"1. Quick workflow", "Pick Track A (Reference) and Track B (Target) from the menus or mixer. Start playback (not recording) and click MEASURE & MATCH B TO A. Only Track B's D_VOL changes; Ctrl+Z in REAPER undoes it."},
    {"2. Measurement modes", "Peak average computes the energy average of sampled Ch 1/2 meter peaks (-60 dB gate). Max peak matches the highest transient. Approximate Ch 1/2 meter sampling, not RMS or LUFS."},
    {"3. Safety & limits", "Peak protection ON caps boosts so B stays below -1 dB. Max gain per run +/-18 dB (fader B within -90 to +12 dB). Requires two unmuted distinct tracks, B in Trim/Read, and continuous playback."},
    {"4. Shortcuts", "Space: Play/Stop (when idle). Esc: close manual, cancel scan, or exit. Follow B: automatically tracks your mixer selection for slot B."}
  }
  col(C.bg); gfx.rect(0, 0, W, H, 1)
  gfx.setfont(1, "Arial", 18, string.byte("b")); col(C.accent)
  gfx.x, gfx.y = 20, 14; gfx.drawstr(T("man_title"))
  local function obtn(x, y, w, h, lbl)
    local ov = gfx.mouse_x >= x and gfx.mouse_x <= x + w and gfx.mouse_y >= y and gfx.mouse_y <= y + h
    col(ov and C.hover or C.panel); gfx.rect(x, y, w, h, 1)
    gfx.setfont(1, "Arial", 13, string.byte("b")); local tw, th = gfx.measurestr(lbl)
    col(C.text); gfx.x, gfx.y = x + (w - tw) * 0.5, y + (h - th) * 0.5; gfx.drawstr(lbl)
    if clicked and ov then clicked = false; return true end
    return false
  end
  if obtn(W - 116, 12, 96, 28, T("back_btn")) then ui.manual_overlay = false; return end
  local y = 56 - ui.manual_scroll
  local total = 0
  for _, e in ipairs(data) do
    gfx.setfont(1, "Arial", 13)
    local ls = wrap_px(e[2], math.max(180, W - 64))
    local hh = 40 + #ls * 19
    if y + hh >= 48 and y <= H - 44 then
      col(C.panel); gfx.rect(20, y, W - 40, hh, 1)
      col(C.accent); gfx.rect(20, y, 4, hh, 1)
      gfx.setfont(1, "Arial", 14, string.byte("b")); col(C.accent)
      gfx.x, gfx.y = 34, y + 8; gfx.drawstr(e[1])
      gfx.setfont(1, "Arial", 13); col(C.text)
      for i, l in ipairs(ls) do gfx.x, gfx.y = 34, y + 30 + (i - 1) * 19; gfx.drawstr(l) end
    end
    y = y + hh + 10; total = total + hh + 10
  end
  local max_s = math.max(0, total - (H - 104))
  if gfx.mouse_wheel ~= 0 then
    ui.manual_scroll = clamp(ui.manual_scroll - (gfx.mouse_wheel > 0 and 60 or -60), 0, max_s)
    gfx.mouse_wheel = 0
  end
  if obtn(20, H - 36, 90, 24, T("up_btn")) then ui.manual_scroll = math.max(0, ui.manual_scroll - 100) end
  if obtn(120, H - 36, 90, 24, T("down_btn")) then ui.manual_scroll = math.min(max_s, ui.manual_scroll + 100) end
  gfx.setfont(1, "Arial", 12); col(C.muted)
  gfx.x, gfx.y = 226, H - 30; gfx.drawstr(T("footer_man"))
end

-- === DIBUJO PRINCIPAL ===
local function draw()
  local W, H = gfx.w, gfx.h
  if W < 1 or H < 1 then return end

  if ui.manual_overlay then
    draw_manual_overlay(W, H)
    return
  end

  scale = math.min(W / DW, H / DH)
  ox = (W - DW * scale) / 2
  oy = (H - DH * scale) / 2
  mx = (gfx.mouse_x - ox) / scale
  my = (gfx.mouse_y - oy) / scale

  col(C.bg)
  gfx.rect(0, 0, W, H, 1)

  local pad = 20
  local inner = DW - 2 * pad
  local half = (inner - 14) / 2

  -- Encabezado (sin referencias a Studio Family + ? Manual + ES|EN)
  text(pad, 12, "M A T C H", C.accent, 30, nil, nil, true)
  text(pad, 48, T("subtitle"), C.muted, 13)

  local lang_w = 64
  local man_w  = 86
  local swap_w = 118
  local rx_lang = DW - pad - lang_w
  local rx_man  = rx_lang - 8 - man_w
  local rx_swap = rx_man - 8 - swap_w

  button(rx_swap, 22, swap_w, 32, T("btn_swap"), function()
    ref, dst = dst, ref
    followB = false
    result = nil
    set_status("st_swapped")
  end, not job and sameproject(), false, 13.5)

  button(rx_man, 22, man_w, 32, T("btn_manual"), function()
    open_manual()
  end, not job, false, 13.5)

  draw_lang_toggle(rx_lang, 22, lang_w, 32, not job)

  -- Paneles A y B
  for i, t in ipairs({ref or false, dst or false}) do
    local x = pad + (i - 1) * (half + 14)
    local c = (i == 1) and C.accent or C.gold
    rect(x, 77, half, 154, C.panel)
    rect(x, 77, half, 3, c)
    text(x + 12, 88, i == 1 and T("panel_a") or T("panel_b"), c, 14, nil, nil, true)
    button(x + 10, 110, half - 20, 32, track_label(t) .. "  v", function() pick(i) end, not job and sameproject())
    local v = meter(t, x + 12, 197, half - 24, c)
    text(x + 12, 150, v <= -100 and "-inf dB" or string.format("%+.1f dB", v), c, 27, half - 24)
    text(x + 12, 180, valid(t) and string.format(T("fader_fmt"), db(val(t, "D_VOL"))) or T("fader_none"), C.muted, 13, half - 24)
    text(x + 12, 181, i == 1 and T("tag_intact") or T("tag_adjustable"), C.muted, 12, half - 24, "right")
  end

  -- Captura desde mixer y Seguir B
  button(pad, 239, half, 30, T("btn_use_a"), function() captureSelection(1, false) end, not job and sameproject(), false, 13.5)
  local bwB = (half - 6) * 0.57
  button(pad + half + 14, 239, bwB, 30, T("btn_use_b"), function() captureSelection(2, false) end, not job and sameproject(), false, 13)
  button(pad + half + 14 + bwB + 6, 239, half - bwB - 6, 30, followB and T("btn_follow_on") or T("btn_follow_off"), function()
    followB = not followB
    if followB then captureSelection(2, false) else set_status("st_follow_off") end
  end, not job and sameproject(), followB, 13)

  -- Ventana de medición
  local y = 286
  text(pad, y + 9, T("lbl_duration"), C.muted, 15)
  local bw = (inner - 100) / 4
  for i, d in ipairs(durations) do
    button(pad + 100 + (i - 1) * bw, y, bw - 5, 34, d .. " s", function() di = i end, not job, di == i)
  end

  -- Modo y Protección de picos
  y = 328
  button(pad, y, half, 36, peakmode and T("mode_peak") or T("mode_avg"), function() peakmode = not peakmode end, not job)
  button(pad + half + 14, y, half, 36, protect and T("prot_on") or T("prot_off"), function() protect = not protect end, not job, protect)

  -- Acción principal y resultado
  y = 376
  if job then
    local f = clamp((r.time_precise() - job.start) / job.duration, 0, 1)
    rect(pad, y, inner - 142, 42, C.line)
    rect(pad, y, (inner - 142) * f, 42, C.active)
    text(pad + 12, y + 12, string.format(T("measuring_pct"), math.floor(f * 100)), C.text, 17, inner - 166)
    button(pad + inner - 132, y, 132, 42, T("btn_cancel"), function() cancel() end, true)
    text(pad, 430, T("hint_measuring"), C.muted, 15, inner)
  else
    local ready = sameproject() and valid(ref) and valid(dst) and ref ~= dst
    button(pad, y, inner, 42, T("btn_run"), start, ready, true, 19)
    if result then
      text(pad, 429, string.format(T("res_line1"), result.a, result.b, result.delta), C.accent, 17, inner)
      text(pad, 453, string.format(T("res_line2"), result.old, result.new, result.estimate), C.text, 15, inner)
    else
      text(pad, 431, ready and T("hint_ready") or T("hint_pick"), C.muted, 15, inner)
    end
  end

  rect(pad, 487, inner, 1, C.line)
  text(pad, 496, get_status_text(), C.text, 14, inner)
  text(pad, 520, T("footer_note"), C.muted, 12, inner)
end

local function on_exit()
  save_window(true)
  if job then cancel() end
  gfx.quit()
end

local function loop()
  if ui.pending_manual_reopen and r.time_precise() >= ui.pending_manual_reopen then
    ui.pending_manual_reopen = nil
    launch_manual_script()
  end

  local ext_l = r.GetExtState(EXT_SECTION, "lang")
  if (ext_l == "es" or ext_l == "en") and ext_l ~= lang then lang = ext_l end

  local ch = gfx.getchar()
  if ch < 0 then cancel(); return end
  if ch == 27 then
    if ui.manual_overlay then ui.manual_overlay = false
    elseif job then cancel()
    else return end
  elseif ch == 32 and not job and not ui.manual_overlay and sameproject() then
    r.Main_OnCommand(40044, 0)
  end

  local w, h = gfx.w, gfx.h
  if w >= 540 and h >= 360 then
    local d, wx, wy = gfx.dock(-1, 0, 0, 0, 0)
    last_win = { dock = d or 0, x = wx, y = wy, w = w, h = h }
    save_window(false)
  end

  local down = (gfx.mouse_cap & 1) == 1
  clicked = down and not lastclick
  lastclick = down

  followSelection()
  tick()
  draw()
  gfx.mouse_wheel = 0
  gfx.update()
  r.defer(loop)
end

-- === INICIO ===
load_window()
if last_win.x and last_win.y then
  gfx.init(T("win_title"), last_win.w, last_win.h, last_win.dock, last_win.x, last_win.y)
else
  gfx.init(T("win_title"), last_win.w, last_win.h, last_win.dock)
end
r.atexit(on_exit)
loop()