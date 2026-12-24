-- @description Auto-Nivelador de Volumen / Auto Volume Leveler (ES/EN + Manual Zoom + Edición Manual de Puntos Cian + Navegación en Onda)
-- @version 4.1

local r = reaper

local EXT_SECTION = "AutoNiveladorVolumen"
local MANUAL_VERSION = "4.1"

-- Idioma guardado ("es" o "en")
local lang = r.GetExtState(EXT_SECTION, "lang")
if lang ~= "es" and lang ~= "en" then lang = "es" end

-- Diccionario de textos (Español / English)
local I18N = {
  es = {
    title           = "BALANCE | Auto-Nivelador v4.1",
    title_short     = "BALANCE v4.1",
    fader_on        = "Curva Fader: ON",
    fader_off       = "Curva Fader: OFF",
    fader_on_s      = "Fader: ON",
    fader_off_s     = "Fader: OFF",
    manual_btn      = "? Manual",
    analyze         = "Analizar",
    auto_rms        = "Auto RMS",
    apply           = "Aplicar...",
    cancel_prev     = "Cancelar (Seguir editando)",
    cancel_short    = "Cancelar",
    reset_auto      = "Restaurar auto",
    confirm_write   = "Continuar (%d pts)",
    dest_pre_2c     = "Destino: Pre-FX (Antes de FX)",
    dest_post_2c    = "Destino: Post-FX (Fader principal)",
    dest_pre_1c     = "Destino: Volume (Pre-FX)  [Antes de compresores]",
    dest_post_1c    = "Destino: Volume (Post-FX)  [Fader principal]",
    empty_visor     = "Selecciona una pista y una región de tiempo para ver el análisis",
    prev_badge      = "EDITAR PUNTOS CIAN (%d pts) — Arrastra | Doble clic: +pto | Clic der.: borrar | Ctrl+Arrastra: dibujar",
    prev_badge_s    = "EDITAR CIAN (%d pts) — Arrastra | 2xClic: +pto | Der: borrar",
    lbl_peak        = "Techo Picos %s dB",
    lbl_target      = "Objetivo %s dB",
    lbl_thresh      = "Silencio %s dB",
    leg_rms         = "RMS",
    leg_peaks       = "Picos (%d)",
    leg_sib         = "Sibilancias (%d)",
    leg_res_rms     = "RMS final",
    leg_fader       = "Fader (%d pts)",
    leg_edited      = "Editados (%d)",
    sl_strength     = "Sensibilidad (Intensidad)",
    sl_window_ms    = "Resolución (Ventana)",
    sl_target_db    = "Nivel Objetivo (RMS)",
    sl_thresh_db    = "Umbral de Silencio",
    sl_max_gain     = "Límite de Ganancia (+/-)",
    sl_peak_ceil    = "Techo de Picos (Peak)",
    sl_sibilance    = "Protector Sibilancias",
    act_pk_sib_cut  = "PICO REDUCIDO + SIBILANCIA PROTEGIDA",
    act_pk_sib_cap  = "PICO Y SIBILANCIA PROTEGIDOS (subida frenada)",
    act_pk_cut      = "PICO REDUCIDO (%+.1f dB -> queda en %.1f dB)",
    act_pk_cap      = "PICO PROTEGIDO (subida frenada en techo %.1f dB)",
    act_sib_cap     = "SIBILANCIA PROTEGIDA (subida contenida en %+.1f dB)",
    act_silence     = "SILENCIO (debajo del umbral, sin cambios)",
    act_boost       = "NIVELADO: sube volumen (%+.1f dB)",
    act_cut         = "NIVELADO: baja volumen (%.1f dB)",
    act_none        = "SIN CAMBIOS (0.0 dB)",
    insp_detail     = "%s  |  RMS: %.1f -> %.1f dB  |  Pico: %.1f -> %.1f dB  |  Fader: %+.1f dB",
    pt_hover_hdr    = "PUNTO CIAN #%d/%d%s — Arrastra | Rueda: ±0.5 dB | Clic der.: borrar",
    pt_drag_hdr     = "MOVIENDO PUNTO #%d/%d (Shift: solo vertical y precisión fina)",
    pt_edited_tag   = " [EDITADO]",
    pt_detail       = "Tiempo: %.2fs  |  Fader: %+.1f dB  |  RMS: %.1f -> %.1f dB  |  Pico: %.1f dB",
    pt_peak_warn    = "  [! > Techo]",
    pt_paint_hdr    = "DIBUJANDO CURVA MANUAL (Ctrl+Arrastra) — Fader: %+.1f dB",
    st_init         = "Selecciona una pista y una región de tiempo.",
    st_err_track    = "Error: selecciona primero una pista.",
    st_err_range    = "Error: selecciona una región de tiempo válida.",
    st_err_audio    = "No se pudo leer audio en la región.",
    st_err_valid    = "Error: la pista seleccionada ya no es válida.",
    st_err_env      = "Error: no se pudo activar la envolvente.",
    st_err_silent   = "Todo está debajo del umbral de silencio.",
    st_err_manual   = "Error: no se pudo crear la ventana del manual.",
    st_analyzed     = "Analizado: '%s' (%.1fs | %d bloques | %d pts fader)",
    st_auto_rms     = "Objetivo detectado: %.1f dB RMS",
    st_preview      = "VISTA PREVIA: %d pts | Fader: %+.1f a %+.1f dB — Arrastra puntos cian, doble clic añade, clic der. borra.",
    st_preview_ed   = "EDITADO MANUAL: %d pts (%d modificados) | Fader: %+.1f a %+.1f dB — Ctrl+Z deshace | Enter confirma.",
    st_reset_auto   = "Puntos restaurados al cálculo automático.",
    st_pt_undo      = "Último cambio manual deshecho (Ctrl+Z).",
    st_applied      = "Aplicado: %d pts | %d picos y %d sibilancias protegidos (Ctrl+Z para deshacer)",
    st_applied_man  = "Aplicado: %d pts (%d ajustados manualmente) | Ctrl+Z en REAPER para deshacer",
    st_cancelled    = "Vista previa cancelada. Puedes seguir ajustando.",
    st_long_region  = "Región larga (>2 min): presiona 'Analizar' para cargar el visor.",
    undo_name       = "Auto-Nivelador de Volumen",
    undo_cancel     = "Auto-Nivelador de Volumen (cancelado)",
    dlg_val_cap     = "Valor (%g a %g%s):",
    st_err_val      = "Valor inválido. Introduce un número válido.",
    preset_label = "Preset",
    preset_custom = "Personalizado",
    st_preset = "Preset %s cargado. Puedes afinar los sliders; los puntos dorados se conservan."
  },
  en = {
    title           = "BALANCE | Auto Volume Leveler v4.1",
    title_short     = "BALANCE v4.1",
    fader_on        = "Fader Curve: ON",
    fader_off       = "Fader Curve: OFF",
    fader_on_s      = "Fader: ON",
    fader_off_s     = "Fader: OFF",
    manual_btn      = "? Manual",
    analyze         = "Analyze",
    auto_rms        = "Auto RMS",
    apply           = "Apply...",
    cancel_prev     = "Cancel (Keep editing)",
    cancel_short    = "Cancel",
    reset_auto      = "Reset Auto",
    confirm_write   = "Continue (%d pts)",
    dest_pre_2c     = "Target: Pre-FX (Before FX)",
    dest_post_2c    = "Target: Post-FX (Main Fader)",
    dest_pre_1c     = "Target: Volume (Pre-FX)  [Before compressors]",
    dest_post_1c    = "Target: Volume (Post-FX)  [Main fader]",
    empty_visor     = "Select a track and a time selection to preview the analysis",
    prev_badge      = "EDIT CYAN POINTS (%d pts) — Drag | Dbl-click: +pt | Right-click: del | Ctrl+Drag: draw",
    prev_badge_s    = "EDIT CYAN (%d pts) — Drag | 2xClick: +pt | Right: del",
    lbl_peak        = "Peak Ceiling %s dB",
    lbl_target      = "Target %s dB",
    lbl_thresh      = "Silence %s dB",
    leg_rms         = "RMS",
    leg_peaks       = "Peaks (%d)",
    leg_sib         = "Sibilance (%d)",
    leg_res_rms     = "Result RMS",
    leg_fader       = "Fader (%d pts)",
    leg_edited      = "Edited (%d)",
    sl_strength     = "Sensitivity (Strength)",
    sl_window_ms    = "Resolution (Window)",
    sl_target_db    = "Target Level (RMS)",
    sl_thresh_db    = "Silence Threshold",
    sl_max_gain     = "Gain Limit (+/-)",
    sl_peak_ceil    = "Peak Ceiling",
    sl_sibilance    = "Sibilance Protector",
    act_pk_sib_cut  = "PEAK REDUCED + SIBILANCE PROTECTED",
    act_pk_sib_cap  = "PEAK & SIBILANCE PROTECTED (boost capped)",
    act_pk_cut      = "PEAK REDUCED (%+.1f dB -> now %.1f dB)",
    act_pk_cap      = "PEAK PROTECTED (boost capped at %.1f dB)",
    act_sib_cap     = "SIBILANCE PROTECTED (boost held at %+.1f dB)",
    act_silence     = "SILENCE (below threshold, untouched)",
    act_boost       = "LEVELED: boosting (%+.1f dB)",
    act_cut         = "LEVELED: cutting (%.1f dB)",
    act_none        = "NO CHANGE (0.0 dB)",
    insp_detail     = "%s  |  RMS: %.1f -> %.1f dB  |  Peak: %.1f -> %.1f dB  |  Fader: %+.1f dB",
    pt_hover_hdr    = "CYAN POINT #%d/%d%s — Drag | Wheel: ±0.5 dB | Right-click: delete",
    pt_drag_hdr     = "MOVING POINT #%d/%d (Shift: vertical-only & fine precision)",
    pt_edited_tag   = " [EDITED]",
    pt_detail       = "Time: %.2fs  |  Fader: %+.1f dB  |  RMS: %.1f -> %.1f dB  |  Peak: %.1f dB",
    pt_peak_warn    = "  [! > Ceiling]",
    pt_paint_hdr    = "DRAWING MANUAL CURVE (Ctrl+Drag) — Fader: %+.1f dB",
    st_init         = "Select a track and a time selection.",
    st_err_track    = "Error: select a track first.",
    st_err_range    = "Error: create a valid time selection.",
    st_err_audio    = "Could not read audio in the selected region.",
    st_err_valid    = "Error: the selected track is no longer valid.",
    st_err_env      = "Error: could not activate the volume envelope.",
    st_err_silent   = "Everything is below the silence threshold.",
    st_err_manual   = "Error: could not open the manual window.",
    st_analyzed     = "Analyzed: '%s' (%.1fs | %d blocks | %d fader pts)",
    st_auto_rms     = "Detected target: %.1f dB RMS",
    st_preview      = "PREVIEW: %d pts | Fader: %+.1f to %+.1f dB — Drag cyan pts, dbl-click adds, right-click deletes.",
    st_preview_ed   = "MANUALLY EDITED: %d pts (%d modified) | Fader: %+.1f to %+.1f dB — Ctrl+Z undo | Enter confirms.",
    st_reset_auto   = "Points restored to automatic calculation.",
    st_pt_undo      = "Last manual edit undone (Ctrl+Z).",
    st_applied      = "Applied: %d pts | %d peaks & %d sibilance protected (Ctrl+Z to undo)",
    st_applied_man  = "Applied: %d pts (%d manually adjusted) | Ctrl+Z in REAPER to undo",
    st_cancelled    = "Preview cancelled. You can keep tweaking.",
    st_long_region  = "Long region (>2 min): click 'Analyze' to load the viewer.",
    undo_name       = "Auto Volume Leveler",
    undo_cancel     = "Auto Volume Leveler (cancelled)",
    dlg_val_cap     = "Value (%g to %g%s):",
    st_err_val      = "Invalid value. Enter a valid number.",
    preset_label = "Preset",
    preset_custom = "Custom",
    st_preset = "Preset %s loaded. Fine-tune sliders; gold points are preserved."
  }
}

local function T(key)
  local tbl = I18N[lang] or I18N.es
  return tbl[key] or I18N.es[key] or key
end

-- Parámetros iniciales
local ui = {page=1, direction=0, smoothing=50, lastError=""}
local params = {
  strength   = 80,    -- Sensibilidad / intensidad (0 a 100%)
  window_ms  = 100,   -- Resolución de análisis en ms (30 a 500 ms)
  target_db  = -18.0, -- Nivel RMS objetivo (-36 a -6 dB)
  thresh_db  = -45.0, -- Umbral de silencio (-60 a -20 dB)
  max_gain   = 9.0,   -- Límite máximo de subida o bajada (± dB)
  peak_ceil  = -3.0,  -- Techo máximo de picos (-24 a 0 dB)
  sibilance  = 65,    -- Protección contra sibilancias (0 a 100%)
  use_prefx  = false  -- false = Volume (Post-FX), true = Volume (Pre-FX)
}

-- Presets orientativos para fuentes distintas: ajustan únicamente los siete parámetros.
-- No modifican el destino Pre/Post-FX ni la automatización manual existente.
local presets = {
  { es="Voz hablada / Podcast", en="Spoken voice / Podcast", strength=85, window_ms=150, target_db=-19, thresh_db=-48, max_gain=8, peak_ceil=-3, sibilance=80 },
  { es="Voz cantada", en="Sung vocal", strength=72, window_ms=120, target_db=-20, thresh_db=-47, max_gain=7, peak_ceil=-3, sibilance=75 },
  { es="Sintetizador / Synth", en="Synthesizer / Synth", strength=55, window_ms=180, target_db=-20, thresh_db=-50, max_gain=6, peak_ceil=-3, sibilance=20 },
  { es="Guitarra acústica", en="Acoustic guitar", strength=60, window_ms=140, target_db=-21, thresh_db=-49, max_gain=6, peak_ceil=-4, sibilance=25 },
  { es="Guitarra eléctrica", en="Electric guitar", strength=50, window_ms=180, target_db=-20, thresh_db=-48, max_gain=5, peak_ceil=-3, sibilance=15 },
  { es="Bajo", en="Bass", strength=65, window_ms=220, target_db=-20, thresh_db=-50, max_gain=6, peak_ceil=-3, sibilance=0 },
  { es="Batería / Percusión", en="Drums / Percussion", strength=35, window_ms=100, target_db=-22, thresh_db=-48, max_gain=4, peak_ceil=-4, sibilance=0 },
  { es="Piano / Teclado", en="Piano / Keyboard", strength=55, window_ms=180, target_db=-21, thresh_db=-50, max_gain=6, peak_ceil=-4, sibilance=15 },
  { es="Nivelación suave", en="Gentle leveling", strength=40, window_ms=250, target_db=-21, thresh_db=-48, max_gain=4, peak_ceil=-3, sibilance=50 },
  { es="Voz / Rap rapido", en="Vocal / Fast rap", strength=82, window_ms=60, target_db=-19, thresh_db=-46, max_gain=8, peak_ceil=-4, sibilance=80, smoothing=25 },
  { es="Voz / Shoegaze", en="Vocal / Shoegaze", strength=48, window_ms=240, target_db=-23, thresh_db=-52, max_gain=5, peak_ceil=-5, sibilance=70, smoothing=80 },
  { es="Voz / Coro y dobles", en="Vocal / Choir and doubles", strength=60, window_ms=180, target_db=-24, thresh_db=-50, max_gain=5, peak_ceil=-5, sibilance=65, smoothing=65 },
  { es="Voz / Susurro", en="Vocal / Whisper", strength=65, window_ms=90, target_db=-24, thresh_db=-55, max_gain=8, peak_ceil=-5, sibilance=90, smoothing=50 },
  { es="Instrumento / Pads", en="Instrument / Pads", strength=40, window_ms=400, target_db=-24, thresh_db=-55, max_gain=4, peak_ceil=-5, sibilance=10, smoothing=90 },
  { es="Instrumento / Guitarra shoegaze", en="Instrument / Shoegaze guitar", strength=42, window_ms=300, target_db=-22, thresh_db=-52, max_gain=4, peak_ceil=-4, sibilance=15, smoothing=75 },
  { es="Instrumento / Bajo estable", en="Instrument / Steady bass", strength=76, window_ms=130, target_db=-20, thresh_db=-52, max_gain=7, peak_ceil=-3, sibilance=0, smoothing=60 },
  { es="Correccion / Solo reducir", en="Correction / Cut only", strength=85, window_ms=100, target_db=-22, thresh_db=-50, max_gain=12, peak_ceil=-4, sibilance=60, direction=1, smoothing=35 },
  { es="Correccion / Subir suaves", en="Correction / Lift quiet", strength=65, window_ms=160, target_db=-23, thresh_db=-47, max_gain=5, peak_ceil=-5, sibilance=75, direction=2, smoothing=60 },
  { es="Correccion / Ganancia discreta", en="Correction / Small moves", strength=30, window_ms=350, target_db=-22, thresh_db=-50, max_gain=2, peak_ceil=-3, sibilance=60, smoothing=85 },
  { es="Correccion / Frases rapidas", en="Correction / Fast phrases", strength=70, window_ms=50, target_db=-20, thresh_db=-47, max_gain=6, peak_ceil=-4, sibilance=75, smoothing=15 },
  { es="Correccion / Dinamica natural", en="Correction / Natural dynamics", strength=25, window_ms=500, target_db=-24, thresh_db=-52, max_gain=3, peak_ceil=-4, sibilance=70, smoothing=100 },
}
local selected_preset = 0
local preset_keys = { "strength", "window_ms", "target_db", "thresh_db", "max_gain", "peak_ceil", "sibilance" }

local status_key = "st_init"
local status_args = {}
local status_col = {0.75, 0.78, 0.82}

-- Estados de vista y edición manual
local show_fader_curve = true
local confirm_mode = false
local manual_edited = false
local manual_edit_count = 0
local pt_undo_stack = {}
-- Transacción temporal de escucha: se confirma o se revierte íntegramente.
local live_preview = nil
local live_preview_dirty = false

-- Caché de análisis y vista previa
local cache = {
  track = nil,
  track_name = "",
  t_start = 0,
  t_end = 0,
  window_ms = 0,
  blocks = nil,
  gains = nil,
  prot = nil,       -- 0 = normal, 1 = sibilancia, 2 = pico, 3 = ambos
  env_pts = nil,    -- Puntos exactos que se escribirán en la envolvente
  min_gain = 0.0,
  max_gain = 0.0,
  peak_count = 0,
  sib_count = 0
}

local pending_analyze_at = nil
local pending_manual_reopen_at = nil
local last_seen_track = nil
local last_seen_start = 0
local last_seen_end = 0
local need_window_reanalyze = false

-- Estado guardado de ventana
local last_win = { dock = 0, x = nil, y = nil, w = 950, h = 720 }

-- Definición de controles deslizantes
local sliders = {
  { key = "strength",  label_key = "sl_strength",  min = 0,   max = 100, step = 1,   unit = "%" },
  { key = "window_ms", label_key = "sl_window_ms", min = 30,  max = 500, step = 10,  unit = " ms" },
  { key = "target_db", label_key = "sl_target_db", min = -36, max = -6,  step = 0.5, unit = " dB" },
  { key = "thresh_db", label_key = "sl_thresh_db", min = -60, max = -20, step = 1,   unit = " dB" },
  { key = "max_gain",  label_key = "sl_max_gain",  min = 1,   max = 18,  step = 0.5, unit = " dB" },
  { key = "peak_ceil", label_key = "sl_peak_ceil", min = -24, max = 0,   step = 0.5, unit = " dB" },
  { key = "sibilance", label_key = "sl_sibilance", min = 0,   max = 100, step = 5,   unit = "%" }
}

-- Definición de líneas interactivas dentro del visor
local line_defs = {
  peak_ceil = { min = -24, max = 0,   step = 0.5 },
  target_db = { min = -36, max = -6,  step = 0.5 },
  thresh_db = { min = -60, max = -20, step = 1.0 }
}
local line_order = { "peak_ceil", "target_db", "thresh_db" }

local function clamp(v, mn, mx)
  if v < mn then return mn end
  if v > mx then return mx end
  return v
end

local function set_status(key, col_mode, ...)
  status_key = key
  status_args = {...}
  if col_mode == true or col_mode == "err" then
    status_col = {0.95, 0.45, 0.45}
  elseif col_mode == "preview" then
    status_col = {0.35, 0.88, 1.00}
  elseif col_mode == "edited" then
    status_col = {1.00, 0.88, 0.36}
  elseif col_mode == "info" then
    status_col = {0.75, 0.78, 0.82}
  else
    status_col = {0.45, 0.88, 0.58}
  end
end

local function get_status_text()
  local fmt = T(status_key)
  if #status_args > 0 then
    local ok, res = pcall(string.format, fmt, table.unpack(status_args))
    if ok then return res end
  end
  return fmt
end

local function set_language(new_lang)
  if new_lang ~= "es" and new_lang ~= "en" then return end
  if lang == new_lang then return end
  lang = new_lang
  r.SetExtState(EXT_SECTION, "lang", lang, true)
end

-- === CÓDIGO DE LA VENTANA INDEPENDIENTE DEL MANUAL (SE CREA AUTOMÁTICAMENTE) ===
local MANUAL_SCRIPT_SOURCE = [===[
-- @description Auto-Nivelador de Volumen — Ventana de Manual Redimensionable (auto-generado)
-- @version 4.1

local r = reaper
local EXT_SECTION = "AutoNiveladorVolumen"
local MANUAL_VERSION = "4.1"

local lang = r.GetExtState(EXT_SECTION, "lang")
if lang ~= "es" and lang ~= "en" then lang = "es" end

-- Zoom de texto persistente (0.75 a 2.40, por defecto 1.15 para lectura cómoda)
local DEFAULT_ZOOM = 1.15
local font_zoom = tonumber(r.GetExtState(EXT_SECTION, "manual_zoom")) or DEFAULT_ZOOM
if font_zoom < 0.75 or font_zoom > 2.40 then font_zoom = DEFAULT_ZOOM end

local MANUAL_DATA = {
  es = {
    win_title    = "Manual — Auto-Nivelador de Volumen",
    header       = "Manual Rápido — Guía Visual",
    header_short = "Manual Rápido",
    header_mini  = "Manual",
    close_btn    = "Cerrar",
    footer       = "Arrastra los bordes para redimensionar  •  Ctrl+Rueda o A-/A+ para zoom  •  Rueda/Flechas: scroll  •  Esc: cerrar",
    footer_short = "Ctrl+Rueda o A-/A+: zoom  •  Rueda/Flechas: scroll  •  Esc: cerrar",
    sections = {
      {
        title = "1. ¿Qué ves en el visor? (Colores y curvas)",
        entries = {
          { col = {0.28, 0.35, 0.45}, head = "Barras gris azulado — Picos originales",
            desc = "Nivel máximo instantáneo de cada bloque de audio antes de nivelar." },
          { col = {0.20, 0.50, 0.78}, head = "Barras azules — RMS original",
            desc = "Volumen promedio percibido de cada bloque (sobre el que trabaja el auto-nivelador)." },
          { col = {0.92, 0.30, 0.30}, head = "Barras y puntos rojos — Picos controlados",
            desc = "Pasa el mouse encima para ver la acción exacta: 'PICO REDUCIDO' baja el fader para meter el pico debajo del techo; 'PICO PROTEGIDO' frena la subida de volumen para no cruzar el techo." },
          { col = {0.95, 0.68, 0.16}, head = "Barras y puntos ámbar — Sibilancias protegidas",
            desc = "Detecta consonantes filosas (S, F, T > 4.5 kHz) y evita subirles el volumen para que la voz no suene hiriente." },
          { col = {0.32, 0.95, 0.55}, head = "Línea verde continua — RMS resultante",
            desc = "Muestra qué tan parejo quedará el volumen promedio después de aplicar el ajuste. Se actualiza en vivo cuando corriges puntos cian." },
          { col = {0.28, 0.90, 1.00}, head = "Curva y puntos cian — Fader de volumen (eje derecho +/- dB)",
            desc = "Forma exacta de la automatización y nodos que se escribirán en REAPER. Arriba de la línea central (0 dB) sube el fader; abajo lo atenúa." }
        }
      },
      {
        title = "2. Corrección manual de puntos cian (al presionar 'Aplicar...')",
        entries = {
          { col = {1.00, 0.88, 0.32}, head = "Arrastrar punto (Clic izquierdo) + Precisión (Shift)",
            desc = "Mueve cualquier punto cian arriba/abajo (ganancia) o izquierda/derecha (tiempo). Mantén Shift para bloquear el movimiento solo en vertical y ajustar con precisión fina (0.05 dB). Los puntos editados se marcan en dorado." },
          { col = {0.30, 0.90, 1.00}, head = "Rueda del mouse sobre un punto",
            desc = "Coloca el cursor sobre cualquier punto cian y gira la rueda para subirlo o bajarlo en pasos de 0.5 dB (o 0.1 dB manteniendo Shift)." },
          { col = {0.32, 0.95, 0.55}, head = "Añadir o borrar puntos",
            desc = "Haz doble clic en el visor para crear un punto cian nuevo. Haz clic derecho (o Alt + clic) sobre un punto cian para eliminarlo." },
          { col = {0.72, 0.52, 0.95}, head = "Dibujar curva a mano alzada (Ctrl + Arrastrar) y Deshacer",
            desc = "Mantén Ctrl y arrastra por el visor para moldear varios puntos seguidos de una sola pasada. Usa Ctrl+Z para deshacer el último cambio manual o presiona 'Restaurar auto' para volver a la curva calculada." }
        }
      },
      {
        title = "3. Líneas horizontales arrastrables",
        entries = {
          { col = {1.00, 0.34, 0.34}, head = "Techo de Picos (línea roja)",
            desc = "Tope de seguridad que ningún pico puede superar." },
          { col = {0.30, 0.90, 0.62}, head = "Nivel Objetivo RMS (línea verde punteada)",
            desc = "Volumen promedio al que se acercará la pista. Usa 'Auto RMS' para calcularlo automáticamente." },
          { col = {0.72, 0.52, 0.95}, head = "Umbral de Silencio (línea morada punteada)",
            desc = "Todo lo que esté debajo no se amplifica, evitando subir ruido de fondo o respiraciones." },
          { col = {0.65, 0.72, 0.80}, head = "Tip de control directo",
            desc = "Arrastra cualquier línea o etiqueta directamente en el visor, o coloca el cursor encima y gira la rueda del mouse para moverla paso a paso." }
        }
      },
      {
        title = "4. Controles y flujo de trabajo",
        entries = {
          { col = {0.24, 0.58, 0.88}, head = "Sensibilidad y Resolución (Ventana)",
            desc = "Sensibilidad de 60% a 85% conserva dinámica natural (100% nivela exacto). Ventanas cortas (50–90 ms) reaccionan a sílabas; largas (150–300 ms) nivelan frases." },
          { col = {0.24, 0.58, 0.88}, head = "Pre-FX vs Post-FX",
            desc = "Pre-FX nivela la señal antes de compresores y efectos (ideal para voces). Post-FX automatiza el fader principal de la pista." },
          { col = {1.00, 0.94, 0.72}, head = "Navegación y escucha directa en la onda",
            desc = "Haz clic en cualquier zona libre de la onda (o arrastra) para llevar el cursor de REAPER a ese segundo exacto (si está reproduciendo, salta en vivo). Haz doble clic en modo normal para reproducir desde ahí, o presiona Espacio para Play/Stop sin salir de la ventana." },
          { col = {0.22, 0.74, 0.52}, head = "Confirmar y escribir",
            desc = "Cuando termines de revisar o corregir los puntos cian, presiona 'Confirmar y Escribir' (Enter) para escribir la envolvente exacta en REAPER, o 'Cancelar' (Esc) para volver sin escribir." }
        }
      }
    }
  },
  en = {
    win_title    = "Manual — Auto Volume Leveler",
    header       = "Quick Manual — Visual Guide",
    header_short = "Quick Manual",
    header_mini  = "Manual",
    close_btn    = "Close",
    footer       = "Drag edges to resize  •  Ctrl+Wheel or A-/A+ to zoom  •  Wheel/Arrows: scroll  •  Esc: close",
    footer_short = "Ctrl+Wheel or A-/A+: zoom  •  Wheel/Arrows: scroll  •  Esc: close",
    sections = {
      {
        title = "1. What are you seeing in the viewer? (Colors & Curves)",
        entries = {
          { col = {0.28, 0.35, 0.45}, head = "Slate-gray bars — Original Peaks",
            desc = "Maximum instantaneous peak level of each audio block before leveling." },
          { col = {0.20, 0.50, 0.78}, head = "Blue bars — Original RMS",
            desc = "Average perceived loudness of each block (what the auto-leveler targets)." },
          { col = {0.92, 0.30, 0.30}, head = "Red bars & dots — Controlled Peaks",
            desc = "Hover the mouse over them to see the exact action: 'PEAK REDUCED' pulls the fader down to bring the peak under the ceiling; 'PEAK PROTECTED' caps upward gain so it never crosses the ceiling." },
          { col = {0.95, 0.68, 0.16}, head = "Amber bars & dots — Sibilance Protected",
            desc = "Detects harsh consonants (S, F, T > 4.5 kHz) and holds back gain boosts so vocals stay smooth." },
          { col = {0.32, 0.95, 0.55}, head = "Solid green line — Result RMS",
            desc = "Shows how even your average volume will be after applying the automation. Updates live as you tweak cyan points." },
          { col = {0.28, 0.90, 1.00}, head = "Cyan curve & dots — Volume Fader (right axis +/- dB)",
            desc = "Exact automation curve and envelope points that will be written to REAPER. Above the center line (0 dB) boosts the fader; below attenuates it." }
        }
      },
      {
        title = "2. Manual Cyan Point Editing (after clicking 'Apply...')",
        entries = {
          { col = {1.00, 0.88, 0.32}, head = "Drag a Point (Left-drag) + Precision (Shift)",
            desc = "Move any cyan point up/down (gain) or left/right (time). Hold Shift to lock vertical-only movement with fine precision (0.05 dB). Manually edited points turn gold." },
          { col = {0.30, 0.90, 1.00}, head = "Mouse Wheel over a Point",
            desc = "Hover any cyan point and scroll the wheel to nudge it by ±0.5 dB (or ±0.1 dB while holding Shift)." },
          { col = {0.32, 0.95, 0.55}, head = "Add or Delete Points",
            desc = "Double-click in the viewer to insert a new cyan point. Right-click (or Alt + click) on a cyan point to delete it." },
          { col = {0.72, 0.52, 0.95}, head = "Freehand Curve Sculpting (Ctrl + Drag) & Undo",
            desc = "Hold Ctrl and drag across the viewer to sculpt multiple consecutive points in one stroke. Press Ctrl+Z to undo the last manual edit, or click 'Reset Auto' to restore the auto curve." }
        }
      },
      {
        title = "3. Draggable Horizontal Threshold Lines",
        entries = {
          { col = {1.00, 0.34, 0.34}, head = "Peak Ceiling (red line)",
            desc = "Safety ceiling that no peak is allowed to exceed." },
          { col = {0.30, 0.90, 0.62}, head = "Target RMS Level (dashed green line)",
            desc = "Average loudness the track is leveled toward. Click 'Auto RMS' to detect it automatically." },
          { col = {0.72, 0.52, 0.95}, head = "Silence Threshold (dashed purple line)",
            desc = "Anything below this line is left untouched, preventing noise floor or breaths from being boosted." },
          { col = {0.65, 0.72, 0.80}, head = "Direct Control Tip",
            desc = "Drag any line or label directly inside the viewer, or hover over it and scroll the mouse wheel to step it up/down." }
        }
      },
      {
        title = "4. Controls & Workflow",
        entries = {
          { col = {0.24, 0.58, 0.88}, head = "Sensitivity & Resolution (Window)",
            desc = "60%–85% Sensitivity keeps natural dynamics (100% levels tightly). Shorter windows (50–90 ms) track syllables; longer ones (150–300 ms) ride phrases." },
          { col = {0.24, 0.58, 0.88}, head = "Pre-FX vs Post-FX",
            desc = "Pre-FX levels the signal before compressors and FX (ideal for vocals). Post-FX automates the main track fader." },
          { col = {1.00, 0.94, 0.72}, head = "Direct Waveform Navigation & Playback",
            desc = "Click anywhere on open waveform space (or drag) to move REAPER's cursor to that exact second (seeks live if already playing). Double-click in normal mode to start playback from that spot, or press Space for Play/Stop without leaving the window." },
          { col = {0.22, 0.74, 0.52}, head = "Confirm & Write",
            desc = "Once happy with your cyan points, press 'Confirm & Write' (Enter) to write the exact automation to REAPER, or 'Cancel' (Esc) to go back without writing." }
        }
      }
    }
  }
}

local scroll_y = 0
local max_scroll = 0
local last_cap = 0
local dragging_sb = false
local drag_sb_off = 0
local last_hb = 0
local last_win = { dock = 0, x = nil, y = nil, w = 760, h = 680 }

local function clamp(v, mn, mx)
  if v < mn then return mn end
  if v > mx then return mx end
  return v
end

local function point_in_rect(px, py, x, y, w, h)
  return px >= x and px <= x + w and py >= y and py <= y + h
end

local function set_zoom(new_z)
  local prev_frac = (max_scroll > 0) and (scroll_y / max_scroll) or 0
  font_zoom = clamp(math.floor(new_z * 20 + 0.5) / 20, 0.75, 2.40)
  r.SetExtState(EXT_SECTION, "manual_zoom", string.format("%.2f", font_zoom), true)
  return prev_frac
end

local function load_win_state()
  local str = r.GetExtState(EXT_SECTION, "manual_win_state")
  if str and str ~= "" then
    local d, x, y, w, h = str:match("([^,]+),([^,]+),([^,]+),([^,]+),([^,]+)")
    d, x, y, w, h = tonumber(d), tonumber(x), tonumber(y), tonumber(w), tonumber(h)
    if w and h and w >= 340 and h >= 260 then
      last_win.dock, last_win.x, last_win.y, last_win.w, last_win.h = d or 0, x, y, w, h
    end
  end
end

local function save_win_state()
  if last_win.w and last_win.h and last_win.w >= 340 and last_win.h >= 260 and last_win.x and last_win.y then
    r.SetExtState(EXT_SECTION, "manual_win_state",
      string.format("%d,%d,%d,%d,%d", last_win.dock or 0, last_win.x, last_win.y, last_win.w, last_win.h), true)
  end
end

local function wrap_lines(text, max_w)
  local lines = {}
  local cur = ""
  for word in text:gmatch("%S+") do
    local test = (cur == "") and word or (cur .. " " .. word)
    if gfx.measurestr(test) > max_w and cur ~= "" then
      lines[#lines + 1] = cur
      cur = word
    else
      cur = test
    end
  end
  if cur ~= "" then lines[#lines + 1] = cur end
  return lines
end

local function draw_btn(x, y, w, h, text, bg, hv, clicked, fsz)
  local over = point_in_rect(gfx.mouse_x, gfx.mouse_y, x, y, w, h)
  local c = over and hv or bg
  gfx.set(c[1], c[2], c[3], 1)
  gfx.rect(x, y, w, h, 1)
  gfx.set(1, 1, 1, 0.16)
  gfx.rect(x, y, w, h, 0)
  gfx.set(0.95, 0.96, 0.98, 1)
  gfx.setfont(1, "Segoe UI", fsz, string.byte("b"))
  local tw, th = gfx.measurestr(text)
  gfx.x, gfx.y = x + (w - tw) * 0.5, y + (h - th) * 0.5
  gfx.drawstr(text)
  return over and clicked
end

local function draw_lang_toggle(x, y, w, h, clicked, fsz)
  local half = w * 0.5
  local over_es = point_in_rect(gfx.mouse_x, gfx.mouse_y, x, y, half, h)
  local over_en = point_in_rect(gfx.mouse_x, gfx.mouse_y, x + half, y, half, h)

  local c_es = (lang == "es") and {0.18, 0.44, 0.66} or (over_es and {0.26, 0.29, 0.35} or {0.19, 0.21, 0.25})
  local c_en = (lang == "en") and {0.18, 0.44, 0.66} or (over_en and {0.26, 0.29, 0.35} or {0.19, 0.21, 0.25})

  gfx.set(c_es[1], c_es[2], c_es[3], 1)
  gfx.rect(x, y, half, h, 1)
  gfx.set(c_en[1], c_en[2], c_en[3], 1)
  gfx.rect(x + half, y, half, h, 1)

  gfx.set(1, 1, 1, 0.18)
  gfx.rect(x, y, w, h, 0)
  gfx.line(x + half, y, x + half, y + h)

  gfx.setfont(1, "Segoe UI", fsz, string.byte("b"))
  local tw1, th1 = gfx.measurestr("ES")
  gfx.set(lang == "es" and 1 or 0.72, lang == "es" and 1 or 0.76, lang == "es" and 1 or 0.82, 1)
  gfx.x, gfx.y = x + (half - tw1) * 0.5, y + (h - th1) * 0.5
  gfx.drawstr("ES")

  local tw2, th2 = gfx.measurestr("EN")
  gfx.set(lang == "en" and 1 or 0.72, lang == "en" and 1 or 0.76, lang == "en" and 1 or 0.82, 1)
  gfx.x, gfx.y = x + half + (half - tw2) * 0.5, y + (h - th2) * 0.5
  gfx.drawstr("EN")

  if clicked then
    if over_es and lang ~= "es" then
      lang = "es"
      r.SetExtState(EXT_SECTION, "lang", lang, true)
    elseif over_en and lang ~= "en" then
      lang = "en"
      r.SetExtState(EXT_SECTION, "lang", lang, true)
    end
  end
end

local function on_exit()
  r.SetExtState(EXT_SECTION, "manual_hb", "0", false)
  save_win_state()
end

local prev_w, prev_h = 0, 0

local function loop()
  local now = r.time_precise()
  if now - last_hb >= 0.20 then
    r.SetExtState(EXT_SECTION, "manual_hb", tostring(now), false)
    r.SetExtState(EXT_SECTION, "manual_ver", MANUAL_VERSION, false)
    last_hb = now
  end

  local ext_lang = r.GetExtState(EXT_SECTION, "lang")
  if (ext_lang == "es" or ext_lang == "en") and ext_lang ~= lang then
    lang = ext_lang
  end

  local cmd = r.GetExtState(EXT_SECTION, "manual_cmd")
  if cmd == "focus" then
    r.SetExtState(EXT_SECTION, "manual_cmd", "", false)
    local d, wx, wy = gfx.dock(-1, 0, 0, 0, 0)
    local cw, ch = gfx.w, gfx.h
    gfx.quit()
    gfx.init(MANUAL_DATA[lang].win_title, cw, ch, d, wx, wy)
  elseif cmd == "close" then
    r.SetExtState(EXT_SECTION, "manual_cmd", "", false)
    on_exit()
    return
  end

  local char = gfx.getchar()
  if char < 0 or char == 27 then
    on_exit()
    return
  end

  local w, h = gfx.w, gfx.h
  if w >= 340 and h >= 260 then
    local d, wx, wy = gfx.dock(-1, 0, 0, 0, 0)
    last_win.dock, last_win.x, last_win.y, last_win.w, last_win.h = d, wx, wy, w, h
  end

  local win_sc = clamp(math.sqrt((w / 680) * (h / 640)), 0.80, 1.90)
  local ui_sc  = clamp(win_sc, 0.84, 1.48)
  local txt_sc = clamp(win_sc * font_zoom, 0.78, 2.80)

  local cap = gfx.mouse_cap
  local ctrl_held = (cap & 4) == 4
  local mouse_down = (cap & 1 == 1) and (last_cap & 1 == 0)
  local mouse_held = (cap & 1 == 1)
  if not mouse_held then dragging_sb = false end

  local keep_scroll_frac = nil
  if prev_w > 0 and (prev_w ~= w or prev_h ~= h) and max_scroll > 0 then
    keep_scroll_frac = scroll_y / max_scroll
  end
  prev_w, prev_h = w, h

  if char == 43 or char == 61 then
    keep_scroll_frac = set_zoom(font_zoom + 0.10)
  elseif char == 45 then
    keep_scroll_frac = set_zoom(font_zoom - 0.10)
  elseif char == 48 then
    keep_scroll_frac = set_zoom(DEFAULT_ZOOM)
  end

  if ctrl_held and gfx.mouse_wheel ~= 0 then
    local step = (gfx.mouse_wheel > 0) and 0.10 or -0.10
    keep_scroll_frac = set_zoom(font_zoom + step)
    gfx.mouse_wheel = 0
  end

  txt_sc = clamp(win_sc * font_zoom, 0.78, 2.80)

  local data = MANUAL_DATA[lang] or MANUAL_DATA.es

  local hdr_h  = math.floor(48 * ui_sc)
  local ftr_h  = math.floor(28 * ui_sc)
  local pad    = math.floor(18 * ui_sc)
  local sb_w   = math.floor(14 * ui_sc)
  local view_y = hdr_h + math.floor(10 * ui_sc)
  local view_h = math.max(60, h - hdr_h - ftr_h - math.floor(18 * ui_sc))
  local content_w = math.max(140, w - pad * 2 - sb_w - math.floor(8 * ui_sc))

  local f_title = math.max(13, math.floor(16.5 * ui_sc))
  local f_btn   = math.max(11, math.floor(12.2 * ui_sc))

  local f_sec   = math.max(13, math.floor(16.0 * txt_sc))
  local f_head  = math.max(12, math.floor(14.5 * txt_sc))
  local f_body  = math.max(11, math.floor(13.5 * txt_sc))
  local line_sp = math.max(3,  math.floor(4.0 * txt_sc))
  local card_px = math.floor(12 * ui_sc)
  local card_py = math.floor(9 * ui_sc)
  local bar_w   = math.max(4, math.floor(5 * ui_sc))
  local txt_off = bar_w + card_px
  local txt_w   = math.max(90, content_w - txt_off - card_px)

  local layout = {}
  local total_h = math.floor(4 * ui_sc)
  for _, sec in ipairs(data.sections) do
    gfx.setfont(1, "Segoe UI", f_sec, string.byte("b"))
    local s_lines = wrap_lines(sec.title, content_w)
    local _, sh = gfx.measurestr("Ag")
    local sec_h = #s_lines * (sh + line_sp)
    layout[#layout + 1] = { kind = "sec", lines = s_lines, y = total_h, sh = sh, h = sec_h }
    total_h = total_h + sec_h + math.floor(10 * ui_sc)

    for _, en in ipairs(sec.entries) do
      gfx.setfont(1, "Segoe UI", f_head, string.byte("b"))
      local h_lines = wrap_lines(en.head, txt_w)
      local _, hh = gfx.measurestr("Ag")

      gfx.setfont(1, "Segoe UI", f_body)
      local b_lines = wrap_lines(en.desc, txt_w)
      local _, bh = gfx.measurestr("Ag")

      local inner_h = #h_lines * (hh + line_sp) + math.floor(3 * txt_sc) + #b_lines * (bh + line_sp) - line_sp
      local card_h = inner_h + card_py * 2

      layout[#layout + 1] = {
        kind = "entry", col = en.col, y = total_h, card_h = card_h,
        h_lines = h_lines, hh = hh,
        b_lines = b_lines, bh = bh
      }
      total_h = total_h + card_h + math.floor(10 * ui_sc)
    end
    total_h = total_h + math.floor(10 * ui_sc)
  end

  max_scroll = math.max(0, total_h - view_h)
  if keep_scroll_frac then
    scroll_y = keep_scroll_frac * max_scroll
  end

  if gfx.mouse_wheel ~= 0 then
    scroll_y = scroll_y - (gfx.mouse_wheel > 0 and 1 or -1) * math.floor(52 * ui_sc)
  end
  if char == 30064 then scroll_y = scroll_y - math.floor(42 * ui_sc) end
  if char == 1685026670 then scroll_y = scroll_y + math.floor(42 * ui_sc) end
  if char == 1885828464 then scroll_y = scroll_y - math.floor(view_h * 0.85) end
  if char == 1885824110 then scroll_y = scroll_y + math.floor(view_h * 0.85) end
  if char == 1752132965 then scroll_y = 0 end
  if char == 6647396 then scroll_y = max_scroll end
  scroll_y = clamp(scroll_y, 0, max_scroll)

  gfx.set(0.10, 0.11, 0.14, 1)
  gfx.rect(0, 0, w, h, 1)

  for _, item in ipairs(layout) do
    local dy = view_y + item.y - scroll_y
    if item.kind == "sec" then
      if dy + item.h + 10 >= hdr_h and dy <= h - ftr_h then
        gfx.setfont(1, "Segoe UI", f_sec, string.byte("b"))
        gfx.set(0.42, 0.84, 1.0, 1)
        local cy = dy
        for _, ln in ipairs(item.lines) do
          gfx.x, gfx.y = pad, cy
          gfx.drawstr(ln)
          cy = cy + item.sh + line_sp
        end
        gfx.set(1, 1, 1, 0.12)
        gfx.line(pad, dy + item.h + math.floor(2 * ui_sc), pad + content_w, dy + item.h + math.floor(2 * ui_sc))
      end
    else
      if dy + item.card_h >= hdr_h and dy <= h - ftr_h then
        gfx.set(0.145, 0.16, 0.20, 1)
        gfx.rect(pad, dy, content_w, item.card_h, 1)
        gfx.set(item.col[1], item.col[2], item.col[3], 0.95)
        gfx.rect(pad, dy, bar_w, item.card_h, 1)
        gfx.set(1, 1, 1, 0.07)
        gfx.rect(pad, dy, content_w, item.card_h, 0)

        local cy = dy + card_py
        gfx.setfont(1, "Segoe UI", f_head, string.byte("b"))
        gfx.set(0.96, 0.97, 1.0, 1)
        for _, ln in ipairs(item.h_lines) do
          gfx.x, gfx.y = pad + txt_off, cy
          gfx.drawstr(ln)
          cy = cy + item.hh + line_sp
        end

        cy = cy + math.floor(3 * txt_sc)
        gfx.setfont(1, "Segoe UI", f_body)
        gfx.set(0.80, 0.84, 0.90, 1)
        for _, ln in ipairs(item.b_lines) do
          gfx.x, gfx.y = pad + txt_off, cy
          gfx.drawstr(ln)
          cy = cy + item.bh + line_sp
        end
      end
    end
  end

  if max_scroll > 0 then
    local track_x = w - pad - sb_w + math.floor(4 * ui_sc)
    local track_w = math.max(6, math.floor(8 * ui_sc))
    gfx.set(1, 1, 1, 0.08)
    gfx.rect(track_x, view_y, track_w, view_h, 1)

    local thumb_h = math.max(28, math.floor(view_h * (view_h / total_h)))
    local thumb_y = view_y + (view_h - thumb_h) * (scroll_y / max_scroll)

    if mouse_down and point_in_rect(gfx.mouse_x, gfx.mouse_y, track_x - 6, view_y, track_w + 12, view_h) then
      if point_in_rect(gfx.mouse_x, gfx.mouse_y, track_x - 6, thumb_y, track_w + 12, thumb_h) then
        dragging_sb = true
        drag_sb_off = gfx.mouse_y - thumb_y
      else
        local frac = clamp((gfx.mouse_y - view_y - thumb_h * 0.5) / math.max(1, view_h - thumb_h), 0, 1)
        scroll_y = frac * max_scroll
        dragging_sb = true
        drag_sb_off = thumb_h * 0.5
      end
    end

    if dragging_sb and mouse_held then
      local frac = clamp((gfx.mouse_y - view_y - drag_sb_off) / math.max(1, view_h - thumb_h), 0, 1)
      scroll_y = frac * max_scroll
      thumb_y = view_y + (view_h - thumb_h) * (scroll_y / max_scroll)
    end

    gfx.set(0.42, 0.78, 1.0, dragging_sb and 0.95 or 0.70)
    gfx.rect(track_x, thumb_y, track_w, thumb_h, 1)
  end

  gfx.set(0.15, 0.17, 0.21, 1)
  gfx.rect(0, 0, w, hdr_h, 1)
  gfx.set(0.28, 0.34, 0.42, 1)
  gfx.line(0, hdr_h, w, hdr_h)

  local btn_h   = math.floor(27 * ui_sc)
  local btn_y   = math.floor((hdr_h - btn_h) * 0.5)
  local gap_b   = math.floor(6 * ui_sc)
  local close_w = math.floor(68 * ui_sc)
  local lang_w  = math.floor(56 * ui_sc)
  local zm_btn  = math.floor(32 * ui_sc)
  local show_pct = (w >= 500)
  local pct_w   = show_pct and math.floor(46 * ui_sc) or 0

  local close_x = w - pad - close_w
  local lang_x  = close_x - gap_b - lang_w
  local zp_x    = lang_x - gap_b - zm_btn
  local pct_x   = zp_x - (show_pct and (pct_w + 2) or 0)
  local zm_x    = (show_pct and pct_x or zp_x) - 2 - zm_btn

  local avail_title_w = zm_x - pad - math.floor(10 * ui_sc)
  gfx.setfont(1, "Segoe UI", f_title, string.byte("b"))
  local title_txt = data.header
  if gfx.measurestr(title_txt) > avail_title_w then
    title_txt = data.header_short
  end
  if gfx.measurestr(title_txt) > avail_title_w then
    title_txt = data.header_mini
  end
  gfx.set(0.95, 0.97, 1.0, 1)
  local _, th_t = gfx.measurestr(title_txt)
  gfx.x, gfx.y = pad, (hdr_h - th_t) * 0.5
  gfx.drawstr(title_txt)

  if draw_btn(zm_x, btn_y, zm_btn, btn_h, "A-", {0.20, 0.23, 0.29}, {0.28, 0.33, 0.42}, mouse_down, f_btn) then
    set_zoom(font_zoom - 0.10)
  end
  if show_pct then
    local pct_lbl = string.format("%d%%", math.floor(font_zoom * 100 + 0.5))
    if draw_btn(pct_x, btn_y, pct_w, btn_h, pct_lbl, {0.16, 0.18, 0.23}, {0.23, 0.27, 0.34}, mouse_down, math.max(10, f_btn - 1)) then
      set_zoom(DEFAULT_ZOOM)
    end
  end
  if draw_btn(zp_x, btn_y, zm_btn, btn_h, "A+", {0.20, 0.23, 0.29}, {0.28, 0.33, 0.42}, mouse_down, f_btn) then
    set_zoom(font_zoom + 0.10)
  end

  draw_lang_toggle(lang_x, btn_y, lang_w, btn_h, mouse_down, f_btn)

  if draw_btn(close_x, btn_y, close_w, btn_h, data.close_btn, {0.30, 0.21, 0.23}, {0.44, 0.26, 0.28}, mouse_down, f_btn) then
    on_exit()
    return
  end

  local ftr_y = h - ftr_h
  gfx.set(0.13, 0.15, 0.18, 1)
  gfx.rect(0, ftr_y, w, ftr_h, 1)
  gfx.set(1, 1, 1, 0.08)
  gfx.line(0, ftr_y, w, ftr_y)

  gfx.setfont(1, "Segoe UI", math.max(10, math.floor(11.0 * ui_sc)))
  gfx.set(0.64, 0.69, 0.76, 1)
  local ftr_txt = data.footer
  if gfx.measurestr(ftr_txt) > (w - 36) then
    ftr_txt = data.footer_short
  end
  local fw, fh = gfx.measurestr(ftr_txt)
  gfx.x, gfx.y = math.max(8, (w - fw) * 0.5), ftr_y + (ftr_h - fh) * 0.5
  gfx.drawstr(ftr_txt)

  gfx.set(0.55, 0.60, 0.68, 0.55)
  gfx.line(w - 13, h - 3, w - 3, h - 13)
  gfx.line(w - 9,  h - 3, w - 3, h - 9)
  gfx.line(w - 5,  h - 3, w - 3, h - 5)

  gfx.mouse_wheel = 0
  last_cap = cap
  gfx.update()
  r.defer(loop)
end

load_win_state()
local init_title = (MANUAL_DATA[lang] or MANUAL_DATA.es).win_title
if last_win.x and last_win.y then
  gfx.init(init_title, last_win.w, last_win.h, last_win.dock, last_win.x, last_win.y)
else
  gfx.init(init_title, last_win.w, last_win.h, last_win.dock)
end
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
  local manual_path = get_script_dir() .. "Balance_Manual_v4.lua"
  local f = io.open(manual_path, "wb")
  if not f then
    local sep = package.config:sub(1, 1)
    manual_path = r.GetResourcePath() .. sep .. "Scripts" .. sep .. "Balance_Manual_v4.lua"
    f = io.open(manual_path, "wb")
  end

  if not f then
    set_status("st_err_manual", "err")
    return
  end

  f:write(MANUAL_SCRIPT_SOURCE)
  f:close()

  local cmd_id = r.AddRemoveReaScript(true, 0, manual_path, true)
  if cmd_id and cmd_id > 0 then
    r.Main_OnCommand(cmd_id, 0)
  else
    set_status("st_err_manual", "err")
  end
end

local function open_manual_window()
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
    pending_manual_reopen_at = r.time_precise() + 0.18
    return
  end

  launch_manual_script()
end

local function load_window_state()
  local str = r.GetExtState(EXT_SECTION, "win_state_v4")
  if str and str ~= "" then
    local d, x, y, w, h = str:match("([^,]+),([^,]+),([^,]+),([^,]+),([^,]+)")
    d, x, y, w, h = tonumber(d), tonumber(x), tonumber(y), tonumber(w), tonumber(h)
    if w and h and w >= 420 and h >= 380 then
      last_win.dock, last_win.x, last_win.y, last_win.w, last_win.h = d or 0, x, y, w, h
    end
  end
end

local function save_window_state()
  if last_win.w and last_win.h and last_win.w >= 420 and last_win.h >= 380 and last_win.x and last_win.y then
    r.SetExtState(EXT_SECTION, "win_state_v4",
      string.format("%d,%d,%d,%d,%d", last_win.dock or 0, last_win.x, last_win.y, last_win.w, last_win.h), true)
  end
end

-- Obtiene o crea la envolvente de volumen
local function ensure_volume_envelope(track, use_prefx)
  local chunk_name = use_prefx and "<VOLENV" or "<VOLENV2"
  local env = r.GetTrackEnvelopeByChunkName(track, chunk_name)

  if not env then
    local sel_tracks = {}
    for i = 0, r.CountSelectedTracks(0) - 1 do
      sel_tracks[#sel_tracks + 1] = r.GetSelectedTrack(0, i)
    end

    r.SetOnlyTrackSelected(track)
    r.Main_OnCommand(use_prefx and 40408 or 40406, 0)

    r.Main_OnCommand(40297, 0)
    for _, tr in ipairs(sel_tracks) do
      r.SetTrackSelected(tr, true)
    end

    env = r.GetTrackEnvelopeByChunkName(track, chunk_name)
  end

  if env then
    local ok, chunk = r.GetEnvelopeStateChunk(env, "", false)
    if ok then
      chunk = chunk:gsub("ACT 0", "ACT 1"):gsub("VIS 0", "VIS 1")
      r.SetEnvelopeStateChunk(env, chunk, false)
    end
  end

  return env
end

-- Analiza RMS, Pico máximo y energía de sibilancias (> 4.5 kHz) por bloque
local function analyze_region(track, t_start, t_end, window_ms)
  local accessor = r.CreateTrackAudioAccessor(track)
  if not accessor then return nil end

  local srate = 44100
  local num_ch = 2
  local step_sec = window_ms / 1000.0
  local block_samples = math.max(64, math.floor(srate * step_sec))
  local buf = r.new_array(block_samples * num_ch)
  local log10 = math.log(10)

  -- Filtro pasa-altos Biquad Butterworth (fc = 4500 Hz)
  local fc = 4500.0
  local w0 = 2.0 * math.pi * fc / srate
  local cos_w0 = math.cos(w0)
  local sin_w0 = math.sin(w0)
  local alpha = sin_w0 / (2.0 * 0.70710678)
  local a0 = 1.0 + alpha
  local b0 = ((1.0 + cos_w0) * 0.5) / a0
  local b1 = -(1.0 + cos_w0) / a0
  local b2 = ((1.0 + cos_w0) * 0.5) / a0
  local a1 = (-2.0 * cos_w0) / a0
  local a2 = (1.0 - alpha) / a0

  local x1L, x2L, y1L, y2L = 0.0, 0.0, 0.0, 0.0
  local x1R, x2R, y1R, y2R = 0.0, 0.0, 0.0, 0.0

  local blocks = {}
  local audio_read=false
  local t = t_start

  while t < t_end do
    local rem = t_end - t
    local cur_sec = math.min(step_sec, rem)
    if cur_sec < 0.01 then break end

    local cur_samples = math.max(32, math.floor(srate * cur_sec))
    buf.clear()
    local ret = r.GetAudioAccessorSamples(accessor, srate, num_ch, t, cur_samples, buf)
    if type(ret)~="number" or ret<0 then r.DestroyAudioAccessor(accessor);return nil end
    if ret>0 then audio_read=true end

    local rms_db = -120.0
    local peak_db = -120.0
    local hf_ratio_db = -60.0

    if ret > 0 then
      local sum_sq = 0.0
      local hf_sum_sq = 0.0
      local max_peak = 0.0
      local total = cur_samples * num_ch

      for i = 1, total, 2 do
        local sL = buf[i]
        local sR = buf[i + 1]
        sum_sq = sum_sq + sL * sL + sR * sR

        local aL = math.abs(sL)
        local aR = math.abs(sR)
        if aL > max_peak then max_peak = aL end
        if aR > max_peak then max_peak = aR end

        local yL = b0 * sL + b1 * x1L + b2 * x2L - a1 * y1L - a2 * y2L
        x2L, x1L = x1L, sL
        y2L, y1L = y1L, yL

        local yR = b0 * sR + b1 * x1R + b2 * x2R - a1 * y1R - a2 * y2R
        x2R, x1R = x1R, sR
        y2R, y1R = y1R, yR

        hf_sum_sq = hf_sum_sq + yL * yL + yR * yR
      end

      local rms = math.sqrt(sum_sq / total)
      if rms > 1e-9 then
        rms_db = 20.0 * (math.log(rms) / log10)
      end

      if max_peak > 1e-9 then
        peak_db = 20.0 * (math.log(max_peak) / log10)
      end

      local hf_rms = math.sqrt(hf_sum_sq / total)
      if hf_rms > 1e-9 and rms > 1e-9 then
        local hf_rms_db = 20.0 * (math.log(hf_rms) / log10)
        hf_ratio_db = hf_rms_db - rms_db
      end
    end

    blocks[#blocks + 1] = {
      time = t + cur_sec * 0.5,
      rms_db = rms_db,
      peak_db = peak_db,
      hf_ratio_db = hf_ratio_db
    }
    t = t + step_sec
  end

  r.DestroyAudioAccessor(accessor)
  return audio_read and blocks or nil
end

-- Protección de sibilancias y techo de picos
local function apply_protection(g, block)
  local is_sib = false
  local is_peak = false

  if params.sibilance > 0 and g > 0.0 then
    local sib_thresh_db = -4.0 - (params.sibilance / 100.0) * 10.0
    if block.hf_ratio_db > sib_thresh_db then
      local sib_amt = clamp((block.hf_ratio_db - sib_thresh_db) / 4.0, 0.0, 1.0)
      g = g * (1.0 - sib_amt)
      if sib_amt >= 0.20 then is_sib = true end
    end
  end

  if block.peak_db > -90.0 then
    local max_allowed_g = params.peak_ceil - block.peak_db
    if g > max_allowed_g then
      g = math.max(max_allowed_g, -params.max_gain)
      is_peak = true
    end
  end

  return clamp(g, -params.max_gain, params.max_gain), is_sib, is_peak
end

local function update_confirm_status()
  if confirm_mode and cache.env_pts then
    if manual_edited then
      set_status("st_preview_ed", "edited", #cache.env_pts, manual_edit_count, cache.min_gain, cache.max_gain)
    else
      set_status("st_preview", "preview", #cache.env_pts, cache.min_gain, cache.max_gain)
    end
  end
end

-- Historial ligero de deshacer (Ctrl+Z) para correcciones manuales de puntos cian
local function clone_env_pts(pts)
  local copy = {}
  for i, p in ipairs(pts) do
    copy[i] = { time = p.time, gain_db = p.gain_db, norm_x = p.norm_x, edited = p.edited }
  end
  return copy
end

local function push_pt_undo()
  if not cache.env_pts then return end
  pt_undo_stack[#pt_undo_stack + 1] = {
    pts = clone_env_pts(cache.env_pts),
    edited_flag = manual_edited
  }
  if #pt_undo_stack > 35 then
    table.remove(pt_undo_stack, 1)
  end
end

-- Recalcula cache.gains interpolando linealmente desde cache.env_pts (igual que REAPER)
local function sync_gains_from_env_pts(mark_edited)
  local env_pts = cache.env_pts
  local blocks = cache.blocks
  if not env_pts or #env_pts == 0 or not blocks or #blocks == 0 then return end

  local n_pts = #env_pts
  local min_g, max_g = env_pts[1].gain_db, env_pts[1].gain_db
  local ed_cnt = 0
  for i = 1, n_pts do
    local g = env_pts[i].gain_db
    if g < min_g then min_g = g end
    if g > max_g then max_g = g end
    if env_pts[i].edited then ed_cnt = ed_cnt + 1 end
  end

  local gains = {}
  local p = 1
  for i = 1, #blocks do
    local bt = blocks[i].time
    while p < n_pts and env_pts[p + 1].time < bt do
      p = p + 1
    end
    local g
    if bt <= env_pts[1].time then
      g = env_pts[1].gain_db
    elseif bt >= env_pts[n_pts].time then
      g = env_pts[n_pts].gain_db
    else
      local p1 = env_pts[p]
      local p2 = env_pts[math.min(n_pts, p + 1)]
      local dt = p2.time - p1.time
      if dt > 1e-6 then
        local frac = clamp((bt - p1.time) / dt, 0.0, 1.0)
        g = p1.gain_db + (p2.gain_db - p1.gain_db) * frac
      else
        g = p1.gain_db
      end
    end
    gains[i] = g
  end

  cache.gains = gains
  cache.min_gain = min_g
  cache.max_gain = max_g
  manual_edit_count = ed_cnt
  if mark_edited ~= nil then
    manual_edited = mark_edited
  else
    manual_edited = true
  end

  if live_preview then live_preview_dirty = true end
  update_confirm_status()
end

local function undo_last_pt_edit()
  if not confirm_mode or #pt_undo_stack == 0 then return false end
  local snap = table.remove(pt_undo_stack)
  cache.env_pts = snap.pts
  sync_gains_from_env_pts(snap.edited_flag)
  set_status("st_pt_undo", manual_edited and "edited" or "preview")
  return true
end

local function insert_env_point(t_click, g_click)
  local env_pts = cache.env_pts
  if not env_pts then return nil end

  local t_start, t_end = cache.t_start, cache.t_end
  local span = math.max(0.001, t_end - t_start)
  local tc = clamp(t_click, t_start + 0.005, t_end - 0.005)

  -- Si está muy cerca de un punto existente, ajusta y selecciona ese punto
  for i, pt in ipairs(env_pts) do
    if math.abs(pt.time - tc) < 0.004 then
      push_pt_undo()
      pt.gain_db = g_click
      pt.edited = true
      sync_gains_from_env_pts(true)
      return i
    end
  end

  push_pt_undo()
  local ins_idx = #env_pts + 1
  for i, pt in ipairs(env_pts) do
    if tc < pt.time then
      ins_idx = i
      break
    end
  end

  table.insert(env_pts, ins_idx, {
    time = tc,
    gain_db = g_click,
    norm_x = clamp((tc - t_start) / span, 0.0, 1.0),
    edited = true
  })

  sync_gains_from_env_pts(true)
  return ins_idx
end

local function delete_env_point(idx)
  local env_pts = cache.env_pts
  if not env_pts or #env_pts <= 2 or not idx or idx < 1 or idx > #env_pts then
    return false
  end
  push_pt_undo()
  table.remove(env_pts, idx)
  sync_gains_from_env_pts(true)
  return true
end

-- PREVISUALIZACIÓN AUDIBLE: conservar la envolvente anterior para poder revertir.
-- Si no existía la envolvente, conservar el estado de la pista para retirarla al cancelar.
local function snapshot_preview(tx)
  if not r.ValidatePtr2(tx.proj,tx.track,"MediaTrack*") or (tx.original_env_chunk and not r.ValidatePtr2(tx.proj,tx.env,"TrackEnvelope*")) then return nil end
  local ok,chunk
  if tx.original_env_chunk then ok,chunk=r.GetEnvelopeStateChunk(tx.env,"",false)
  else ok,chunk=r.GetTrackStateChunk(tx.track,"",false) end
  return ok and chunk or nil
end
local function preview_unchanged(tx)
  if not tx.expected then return true end
  local current=snapshot_preview(tx)
  return current~=nil and current==tx.expected
end
local function write_live_preview_points()
  local tx=live_preview
  if not tx or r.EnumProjects(-1,"")~=tx.proj or not r.ValidatePtr2(tx.proj,tx.track,"MediaTrack*") or not r.ValidatePtr2(tx.proj,tx.env,"TrackEnvelope*") then return false end
  if not preview_unchanged(tx) then ui.lastError="External project edit / Cambio externo: cancela y revisa.";tx.failed=true;live_preview_dirty=false;return false end
  if r.CountAutomationItems(tx.env)>0 or (r.GetPlayStateEx(tx.proj)&4)~=0 then tx.failed=true;live_preview_dirty=false;return false end
  local am=r.GetMediaTrackInfo_Value(tx.track,"I_AUTOMODE")
  local global=r.GetGlobalAutomationOverride and r.GetGlobalAutomationOverride() or -1
  if am>=2 or global>=2 then tx.failed=true;live_preview_dirty=false;ui.lastError="Usa Read o Trim/Read antes de modificar la curva.";return false end
  local env,ts,te=tx.env,tx.t_start,tx.t_end
  r.PreventUIRefresh(1)
  local ok,err=pcall(function()
    r.DeleteEnvelopePointRange(env,ts,te+1e-10)
    assert(r.InsertEnvelopePoint(env,ts,tx.val_start,0,0,false,true),"Start point")
    assert(r.InsertEnvelopePoint(env,te,tx.val_end,0,0,false,true),"End point")
    for _,pt in ipairs(cache.env_pts or {}) do
      if pt.time>ts and pt.time<te then assert(r.InsertEnvelopePoint(env,pt.time,r.ScaleToEnvelopeMode(tx.scale_mode,10^(pt.gain_db/20)),0,0,false,true),"Envelope point") end
    end
    r.Envelope_SortPoints(env)
  end)
  r.PreventUIRefresh(-1);r.UpdateArrange()
  tx.expected=snapshot_preview(tx);tx.failed=not ok or not tx.expected
  live_preview_dirty=false
  if tx.failed then ui.lastError=tostring(err or "Snapshot failed");return false end
  return true
end
local function cancel_live_preview()
  local tx=live_preview;if not tx then return end
  live_preview=nil;live_preview_dirty=false;confirm_mode=false
  local exists=false;local i=0
  while true do local project=r.EnumProjects(i,"");if not project then break end;if project==tx.proj then exists=true;break end;i=i+1 end
  if not exists then return end
  local restore=r.ValidatePtr2(tx.proj,tx.track,"MediaTrack*") and r.ValidatePtr2(tx.proj,tx.env,"TrackEnvelope*")
  if restore and not preview_unchanged(tx) then
    restore=r.MB("The project changed during preview. Restore the original snapshot? This can revert external changes. No leaves the current state. / Cambio externo. Restaurar el estado anterior? No conserva el estado actual.","BALANCE",4)==6
  end
  if restore then
    r.PreventUIRefresh(1)
    local ok
    if tx.original_env_chunk then ok=r.SetEnvelopeStateChunk(tx.env,tx.original_env_chunk,false)
    elseif tx.original_track_chunk then ok=r.SetTrackStateChunk(tx.track,tx.original_track_chunk,false) end
    r.PreventUIRefresh(-1);r.UpdateArrange()
    if not ok then r.MB("Could not restore the preview. Use REAPER undo. / No se pudo restaurar; usa Deshacer.","BALANCE",0) end
  end
  r.Undo_EndBlock2(tx.proj,T("undo_cancel"),-1)
end

local function start_live_preview()
  ui.lastError=""
  local track = cache.track
  if not track or not r.ValidatePtr2(0, track, "MediaTrack*") then return false end
  local chunk_name = params.use_prefx and "<VOLENV" or "<VOLENV2"
  local project=r.EnumProjects(-1,"")
  if (r.GetPlayStateEx(project)&4)~=0 then r.MB("Stop recording before preview. / Deten la grabacion.","BALANCE",0);return false end
  local am=r.GetMediaTrackInfo_Value(track,"I_AUTOMODE")
  local global=r.GetGlobalAutomationOverride and r.GetGlobalAutomationOverride() or -1
  if am>=2 or global>=2 then r.MB("Use Read or Trim/Read before preview. / Usa Read o Trim/Read.","BALANCE",0);return false end
  local old_env = r.GetTrackEnvelopeByChunkName(track, chunk_name)
  if old_env and r.CountAutomationItems(old_env)>0 then
    r.MB("The destination envelope contains automation items. Choose another destination or consolidate them first. / Hay items de automatizacion en el destino.","BALANCE",0);return false
  end
  if old_env and r.CountEnvelopePoints(old_env)>0 and not ui.replaceApproved then
    if r.MB("Preview temporarily replaces points inside the time selection. Continue? / La escucha sustituye temporalmente los puntos de la seleccion. Continuar?","BALANCE",4)~=6 then return false end
  end
  local original_env_chunk, original_track_chunk
  if old_env then
    local ok, chunk = r.GetEnvelopeStateChunk(old_env, "", false)
    if not ok then return false end
    original_env_chunk = chunk
  else
    local ok, chunk = r.GetTrackStateChunk(track, "", false)
    if not ok then return false end
    original_track_chunk = chunk
  end

  r.Undo_BeginBlock2(project)
  local env = ensure_volume_envelope(track, params.use_prefx)
  if not env then
    if original_track_chunk then r.SetTrackStateChunk(track, original_track_chunk, false) end
    r.Undo_EndBlock2(project,T("undo_cancel"), -1)
    return false
  end
  local mode = r.GetEnvelopeScalingMode(env)
  local unity = r.ScaleToEnvelopeMode(mode, 1.0)
  local val_start, val_end = unity, unity
  if r.CountEnvelopePoints(env) > 0 then
    local _, vs = r.Envelope_Evaluate(env, cache.t_start, 0, 0)
    local _, ve = r.Envelope_Evaluate(env, cache.t_end, 0, 0)
    val_start, val_end = vs, ve
  end
  live_preview = {
    proj=project, track = track, env = env, original_env_chunk = original_env_chunk,
    original_track_chunk = original_track_chunk, scale_mode = mode,
    t_start = cache.t_start, t_end = cache.t_end,
    val_start = val_start, val_end = val_end
  }
  return write_live_preview_points()
end

-- Interpola la curva automática recalculada en un instante cualquiera.
local function auto_gain_at(pts, t)
  if not pts or #pts == 0 then return 0 end
  if t <= pts[1].time then return pts[1].gain_db end
  if t >= pts[#pts].time then return pts[#pts].gain_db end
  local lo, hi = 1, #pts
  while hi - lo > 1 do
    local mid = math.floor((lo + hi) / 2)
    if pts[mid].time <= t then lo = mid else hi = mid end
  end
  local a, b = pts[lo], pts[hi]
  local f = (t - a.time) / math.max(1e-9, b.time - a.time)
  return a.gain_db + (b.gain_db - a.gain_db) * f
end

-- Conserva posiciones, inserciones, eliminaciones y valores de puntos editados.
-- Solo los puntos no editados reciben el nuevo cálculo de los sliders.
local function preserve_manual_points(previous_pts)
  if not previous_pts or not cache.env_pts then return end
  local automatic_pts = cache.env_pts
  local merged = clone_env_pts(previous_pts)
  for _, pt in ipairs(merged) do
    if not pt.edited then pt.gain_db = auto_gain_at(automatic_pts, pt.time) end
  end
  cache.env_pts = merged
  sync_gains_from_env_pts(true)
end

-- Recalcula curva, marcadores y puntos exactos de envolvente
-- force_reset se utiliza exclusivamente en el botón Restaurar auto.
local function recompute_preview(force_reset)
  local keep_manual = not force_reset and manual_edited and cache.env_pts
  local previous_pts = keep_manual and clone_env_pts(cache.env_pts) or nil
  if not keep_manual then
    manual_edited = false
    manual_edit_count = 0
    pt_undo_stack = {}
  end

  if not cache.blocks or #cache.blocks == 0 then
    cache.gains = nil
    cache.prot = nil
    cache.env_pts = nil
    cache.min_gain = 0.0
    cache.max_gain = 0.0
    cache.peak_count = 0
    cache.sib_count = 0
    return
  end

  local blocks = cache.blocks
  local raw_gains = {}
  local raw_sib = {}
  local raw_peak = {}
  local factor = params.strength / 100.0

  for i, b in ipairs(blocks) do
    local g = 0.0
    if b.rms_db >= params.thresh_db then
      g = (params.target_db - b.rms_db) * factor
      g = clamp(g, -params.max_gain, params.max_gain)
      if ui.direction==1 then g=math.min(0,g) elseif ui.direction==2 then g=math.max(0,g) end
    end
    local pg, is_s, is_p = apply_protection(g, b)
    raw_gains[i] = pg
    raw_sib[i] = is_s
    raw_peak[i] = is_p
  end

  local smoothed = {}
  local prot = {}
  local p_cnt, s_cnt = 0, 0

  for i = 1, #raw_gains do
    local prev_g = raw_gains[math.max(1, i - 1)]
    local curr_g = raw_gains[i]
    local next_g = raw_gains[math.min(#raw_gains, i + 1)]
    local side=math.min(50,ui.smoothing)/200
    local sg = side * prev_g + (1-2*side) * curr_g + side * next_g
    if ui.smoothing>50 then
      local farPrev=raw_gains[math.max(1,i-2)];local farNext=raw_gains[math.min(#raw_gains,i+2)]
      local wide=(farPrev+4*prev_g+6*curr_g+4*next_g+farNext)/16
      local mix=(ui.smoothing-50)/50;sg=sg+(wide-sg)*mix
    end
    if ui.direction==1 then sg=math.min(0,sg) end
    if blocks[i].rms_db<params.thresh_db and ui.smoothing~=50 then sg=math.min(0,sg) end

    local final_g, is_s2, is_p2 = apply_protection(sg, blocks[i])
    smoothed[i] = final_g

    local is_s = raw_sib[i] or is_s2
    local is_p = raw_peak[i] or is_p2
    local code = 0
    if is_s and is_p then
      code = 3
      p_cnt = p_cnt + 1
      s_cnt = s_cnt + 1
    elseif is_p then
      code = 2
      p_cnt = p_cnt + 1
    elseif is_s then
      code = 1
      s_cnt = s_cnt + 1
    end
    prot[i] = code
  end

  -- Lista exacta de puntos de envolvente que se escribirán en REAPER
  local env_pts = {}
  local t_start, t_end = cache.t_start, cache.t_end
  local span = math.max(0.001, t_end - t_start)
  local last_g = nil
  local min_g, max_g = 0.0, 0.0

  for i, b in ipairs(blocks) do
    local g = smoothed[i]
    if i == 1 or g < min_g then min_g = g end
    if i == 1 or g > max_g then max_g = g end

    local next_g = smoothed[math.min(#smoothed, i + 1)]
    local need_point = (i == 1) or (i == #blocks)
      or (last_g == nil)
      or (math.abs(g - last_g) >= 0.15)
      or (math.abs(next_g - g) >= 0.15)

    if need_point then
      local pt_time = clamp(b.time, t_start + 0.005, t_end - 0.005)
      env_pts[#env_pts + 1] = {
        time = pt_time,
        gain_db = g,
        norm_x = clamp((pt_time - t_start) / span, 0.0, 1.0),
        edited = false
      }
      last_g = g
    end
  end

  cache.gains = smoothed
  cache.prot = prot
  cache.env_pts = env_pts
  cache.min_gain = min_g
  cache.max_gain = max_g
  cache.peak_count = p_cnt
  cache.sib_count = s_cnt

  if previous_pts then preserve_manual_points(previous_pts) end
  if live_preview then live_preview_dirty = true end
  if confirm_mode then
    update_confirm_status()
  end
end

-- Lee el audio de la pista y actualiza caché + visor
local function refresh_analysis(show_errors, keep_manual_for_resolution)
  ui.lastError=""
  -- El cambio de resolución necesita releer el audio original, no el ya nivelado.
  -- Guardar primero las correcciones y restaurar temporalmente la envolvente.
  local saved_pts = nil
  local currentStart,currentEnd=r.GetSet_LoopTimeRange(false,false,0,0,false)
  local was_preview = keep_manual_for_resolution and confirm_mode and live_preview ~= nil and cache.track==r.GetSelectedTrack(0,0) and math.abs(cache.t_start-currentStart)<.001 and math.abs(cache.t_end-currentEnd)<.001
  if keep_manual_for_resolution and manual_edited and cache.env_pts and cache.track==r.GetSelectedTrack(0,0) and math.abs(cache.t_start-currentStart)<.001 and math.abs(cache.t_end-currentEnd)<.001 then
    saved_pts = clone_env_pts(cache.env_pts)
  end
  if live_preview then cancel_live_preview() end
  local track = r.GetSelectedTrack(0, 0)
  if not track then
    cache.blocks = nil
    confirm_mode = false
    recompute_preview()
    if show_errors then set_status("st_err_track", "err") end
    return false
  end

  local t_start, t_end = r.GetSet_LoopTimeRange(false, false, 0, 0, false)
  if t_end - t_start < 0.05 then
    cache.blocks = nil
    confirm_mode = false
    recompute_preview()
    if show_errors then set_status("st_err_range", "err") end
    return false
  end

  local blocks = analyze_region(track, t_start, t_end, params.window_ms)
  if not blocks or #blocks == 0 then
    cache.blocks = nil
    confirm_mode = false
    recompute_preview()
    if show_errors then set_status("st_err_audio", "err") end
    return false
  end

  local _, tr_name = r.GetTrackName(track)
  cache.track = track
  cache.track_name = tr_name
  cache.t_start = t_start
  cache.t_end = t_end
  cache.window_ms = params.window_ms
  cache.blocks = blocks
  recompute_preview(true)
  if saved_pts then preserve_manual_points(saved_pts) end

  if was_preview then
    -- Reutiliza exactamente los nodos existentes, incluso los añadidos o borrados.
    ui.replaceApproved=true
    local started=start_live_preview()
    ui.replaceApproved=false
    if not started then
      if live_preview then cancel_live_preview() end
      set_status("st_err_env", "err")
      return false
    end
    confirm_mode = true
    update_confirm_status()
  else
    set_status("st_analyzed", false, tr_name, t_end - t_start, #blocks, #cache.env_pts)
  end
  return true
end

-- Selecciona un preset sin borrar las correcciones doradas.
local function apply_preset(idx)
  local preset = presets[idx]
  if not preset then return end
  local old_resolution = params.window_ms
  for _, key in ipairs(preset_keys) do params[key] = preset[key] end
  ui.direction=preset.direction or 0;ui.smoothing=preset.smoothing or 50
  selected_preset = idx
  if old_resolution ~= params.window_ms and cache.blocks then
    -- Esta ruta ya conserva puntos manuales y renueva la escucha temporal.
    if not refresh_analysis(false, true) then return end
  else
    recompute_preview()
  end
  set_status("st_preset", "info", preset[lang] or preset.es)
end

local function show_preset_menu()
  local labels = {}
  for i, preset in ipairs(presets) do
    labels[i] = ((selected_preset == i) and "!" or "") .. (preset[lang] or preset.es)
  end
  local result = gfx.showmenu(table.concat(labels, "|"))
  if result and result > 0 then apply_preset(result) end
end

-- Auto-detecta el nivel RMS objetivo
local function auto_detect_target()
  if not refresh_analysis(true) then return end

  local sum_db, count = 0.0, 0
  for _, b in ipairs(cache.blocks) do
    if b.rms_db >= params.thresh_db and b.hf_ratio_db < -9.0 then
      sum_db = sum_db + b.rms_db
      count = count + 1
    end
  end

  if count == 0 then
    for _, b in ipairs(cache.blocks) do
      if b.rms_db >= params.thresh_db then
        sum_db = sum_db + b.rms_db
        count = count + 1
      end
    end
  end

  if count == 0 then
    set_status("st_err_silent", "err")
    return
  end

  local avg_db = math.floor((sum_db / count) * 2 + 0.5) / 2
  params.target_db = clamp(avg_db, -36, -6)
  recompute_preview()
  if not confirm_mode then
    set_status("st_auto_rms", false, params.target_db)
  end
end

-- Al pulsar Aplicar, escribir puntos provisionalmente para escuchar en REAPER.
local function enter_confirm_preview()
  local cur_tr = r.GetSelectedTrack(0, 0)
  local ts, te = r.GetSet_LoopTimeRange(false, false, 0, 0, false)
  local stale = (not cache.blocks) or (not cache.env_pts)
    or (cache.track ~= cur_tr)
    or (math.abs(cache.t_start - ts) > 0.001)
    or (math.abs(cache.t_end - te) > 0.001)
    or (cache.window_ms ~= params.window_ms)
  if stale then
    if not refresh_analysis(true) then return end
  end
  if not start_live_preview() then
    if live_preview then cancel_live_preview() end
    set_status("st_err_env", "err")
    return
  end
  confirm_mode = true
  update_confirm_status()
end

-- Continuar: conservar exactamente los puntos ya escuchados, sin volver a escribirlos.
local function apply_normalization()
  if not live_preview then return end
  if r.EnumProjects(-1,"")~=live_preview.proj or not preview_unchanged(live_preview) or live_preview.failed or (live_preview_dirty and not write_live_preview_points()) then set_status("st_err_env","err");return end
  local tx=live_preview
  if not r.ValidatePtr2(tx.proj,tx.track,"MediaTrack*") or not r.ValidatePtr2(tx.proj,tx.env,"TrackEnvelope*") then set_status("st_err_env","err");return end
  local global=r.GetGlobalAutomationOverride and r.GetGlobalAutomationOverride() or -1
  if (r.GetPlayStateEx(tx.proj)&4)~=0 or r.GetMediaTrackInfo_Value(tx.track,"I_AUTOMODE")>=2 or global>=2 then r.MB("Deten la grabacion y usa Read o Trim/Read antes de confirmar.","BALANCE",0);return end
  local env_pts = cache.env_pts or {}
  local had_manual, man_cnt = manual_edited, manual_edit_count
  live_preview = nil
  live_preview_dirty = false
  r.Undo_EndBlock2(tx.proj,T("undo_name"), -1)
  confirm_mode = false
  pt_undo_stack = {}
  if had_manual then
    set_status("st_applied_man", false, #env_pts, man_cnt)
  else
    set_status("st_applied", false, #env_pts, cache.peak_count, cache.sib_count)
  end
end

-- === INTERFAZ GRÁFICA REESCALABLE E INTERACTIVA (GFX) ===
local active_slider = nil
local active_line = nil
local active_pt = nil
local pt_drag_start_x = 0
local pt_drag_unlock_x = false
local painting_fader = false
local paint_last_x = 0
local paint_last_g = 0
local last_click_time = 0
local last_click_x = 0
local last_click_y = 0
local last_cap = 0
local scrubbing_cursor = false
local scrub_last_x = -9999
local last_nav_click_time = 0
local last_nav_click_x = 0
local last_nav_click_y = 0
local last_lbl_click_time = 0
local last_lbl_click_key = nil
local last_badge_click_time = 0
local last_badge_click_key = nil

local function format_num(val, step)
  local rounded = math.floor(val * 100 + 0.5) / 100
  if math.abs(rounded) < 1e-4 then rounded = 0 end
  if math.abs(rounded - math.floor(rounded + 0.5)) < 1e-4 then
    if step and step < 1 then
      return string.format("%.1f", rounded)
    end
    return string.format("%d", math.floor(rounded + 0.5))
  elseif math.abs(rounded * 10 - math.floor(rounded * 10 + 0.5)) < 1e-3 then
    return string.format("%.1f", rounded)
  else
    return string.format("%.2f", rounded)
  end
end

local function get_slider_by_key(key)
  for _, s in ipairs(sliders) do
    if s.key == key then return s end
  end
  return nil
end

local function prompt_param_value(s)
  if not s then return end
  local cur_str = format_num(params[s.key], s.step)
  local cap_str = string.format(T("dlg_val_cap"), s.min, s.max, s.unit)
  local ok, ret = r.GetUserInputs(T(s.label_key), 1, cap_str, cur_str)

  active_slider = nil
  active_line = nil
  need_window_reanalyze = false

  if not ok or not ret then return end

  -- Acepta punto o coma decimal e ignora unidades escritas (ej: "-18,5 dB")
  local cleaned = ret:gsub(",", "."):match("([%+%-]?%d*%.?%d+)")
  local num = tonumber(cleaned)
  if not num then
    set_status("st_err_val", "err")
    return
  end

  local clamped = clamp(num, s.min, s.max)
  clamped = math.floor(clamped * 100 + 0.5) / 100
  if math.abs(clamped) < 1e-4 then clamped = 0 end

  if math.abs(clamped - params[s.key]) > 1e-6 then
    params[s.key] = clamped
    selected_preset = 0
    if s.key == "window_ms" then
      refresh_analysis(false, true)
    else
      recompute_preview()
    end
  end
end

local DB_MAX, DB_MIN = 0.0, -60.0

local function y_from_db(db, gy, gh)
  local norm = clamp((db - DB_MIN) / (DB_MAX - DB_MIN), 0.0, 1.0)
  return gy + gh * (1.0 - norm)
end

local function db_from_y(py, gy, gh)
  local norm = 1.0 - clamp((py - gy) / gh, 0.0, 1.0)
  return DB_MIN + norm * (DB_MAX - DB_MIN)
end

local function y_from_gain(g_db, gy, gh, fader_range)
  local norm = clamp((g_db + fader_range) / (2.0 * fader_range), 0.0, 1.0)
  return gy + gh * (1.0 - norm)
end

local function gain_from_y(py, gy, gh, fader_range)
  local norm = 1.0 - clamp((py - gy) / gh, 0.0, 1.0)
  return -fader_range + norm * (2.0 * fader_range)
end

local function point_in_rect(px, py, x, y, w, h)
  return px >= x and px <= x + w and py >= y and py <= y + h
end

local function draw_dashed_hline(x1, y, x2, dash, gap)
  local x = x1
  while x < x2 do
    local seg_end = math.min(x + dash, x2)
    gfx.line(x, y, seg_end, y)
    x = x + dash + gap
  end
end

local function draw_button(x, y, w, h, text, bg, hover_bg, clicked, font_sz, border_col)
  local over = point_in_rect(gfx.mouse_x, gfx.mouse_y, x, y, w, h)
  local c = over and hover_bg or bg
  gfx.set(c[1], c[2], c[3], 1)
  gfx.rect(x, y, w, h, 1)

  if border_col then
    gfx.set(border_col[1], border_col[2], border_col[3], border_col[4] or 0.75)
  else
    gfx.set(1, 1, 1, 0.14)
  end
  gfx.rect(x, y, w, h, 0)

  gfx.set(0.95, 0.96, 0.98, 1)
  gfx.setfont(1, "Segoe UI", font_sz, string.byte("b"))
  local tw, th = gfx.measurestr(text)
  while tw>w-8 and font_sz>9 do font_sz=font_sz-1;gfx.setfont(1,"Segoe UI",font_sz,string.byte("b"));tw,th=gfx.measurestr(text) end
  gfx.x = x + (w - tw) * 0.5
  gfx.y = y + (h - th) * 0.5
  gfx.drawstr(text)

  return over and clicked
end

local function draw_lang_toggle(x, y, w, h, clicked, font_sz)
  local half = w * 0.5
  local over_es = point_in_rect(gfx.mouse_x, gfx.mouse_y, x, y, half, h)
  local over_en = point_in_rect(gfx.mouse_x, gfx.mouse_y, x + half, y, half, h)

  local c_es = (lang == "es") and {0.18, 0.44, 0.66} or (over_es and {0.27, 0.30, 0.36} or {0.20, 0.22, 0.26})
  local c_en = (lang == "en") and {0.18, 0.44, 0.66} or (over_en and {0.27, 0.30, 0.36} or {0.20, 0.22, 0.26})

  gfx.set(c_es[1], c_es[2], c_es[3], 1)
  gfx.rect(x, y, half, h, 1)
  gfx.set(c_en[1], c_en[2], c_en[3], 1)
  gfx.rect(x + half, y, half, h, 1)

  gfx.set(1, 1, 1, 0.16)
  gfx.rect(x, y, w, h, 0)
  gfx.line(x + half, y, x + half, y + h)

  gfx.setfont(1, "Segoe UI", font_sz, string.byte("b"))
  local tw1, th1 = gfx.measurestr("ES")
  gfx.set(lang == "es" and 1 or 0.70, lang == "es" and 1 or 0.74, lang == "es" and 1 or 0.80, 1)
  gfx.x, gfx.y = x + (half - tw1) * 0.5, y + (h - th1) * 0.5
  gfx.drawstr("ES")

  local tw2, th2 = gfx.measurestr("EN")
  gfx.set(lang == "en" and 1 or 0.70, lang == "en" and 1 or 0.74, lang == "en" and 1 or 0.80, 1)
  gfx.x, gfx.y = x + half + (half - tw2) * 0.5, y + (h - th2) * 0.5
  gfx.drawstr("EN")

  if clicked then
    if over_es then
      set_language("es")
    elseif over_en then
      set_language("en")
    end
  end
end

-- Calcula las coordenadas de las etiquetas de las 3 líneas para dibujo y detección de clic
local function get_line_badge_rect(key, gx, gy, gw, gh, f_lbl)
  gfx.setfont(1, "Segoe UI", f_lbl, string.byte("b"))
  local y_line = math.floor(y_from_db(params[key], gy, gh) + 0.5)
  local lbl
  if key == "peak_ceil" then
    lbl = string.format(T("lbl_peak"), format_num(params.peak_ceil, 0.5))
  elseif key == "target_db" then
    lbl = string.format(T("lbl_target"), format_num(params.target_db, 0.5))
  else
    lbl = string.format(T("lbl_thresh"), format_num(params.thresh_db, 1))
  end

  local tw, th = gfx.measurestr(lbl)
  local bw = tw + 10
  local bh = th + 4
  local bx, by

  if key == "peak_ceil" then
    bx = gx + gw - bw - 4
    by = (y_line < gy + bh + 4) and (y_line + 4) or (y_line - bh - 2)
  elseif key == "target_db" then
    bx = gx + 4
    by = clamp(y_line - bh - 2, gy + 2, gy + gh - bh - 2)
  else
    bx = gx + gw - bw - 4
    by = clamp(y_line - bh - 2, gy + 2, gy + gh - bh - 2)
  end

  return y_line, lbl, bx, by, bw, bh
end

-- Dibuja un tirador sutil sobre la línea activa o bajo el cursor
local function draw_line_grip(cx, cy, r_col, g_col, b_col, sc, is_dragging)
  local gw = math.floor((is_dragging and 28 or 22) * sc)
  local gh = math.floor((is_dragging and 10 or 8) * sc)
  local x = cx - gw * 0.5
  local y = cy - gh * 0.5

  gfx.set(0.08, 0.09, 0.11, 0.95)
  gfx.rect(x, y, gw, gh, 1)
  gfx.set(r_col, g_col, b_col, 1)
  gfx.rect(x, y, gw, gh, 0)

  local pad_x = math.max(3, math.floor(5 * sc))
  local y1 = math.floor(cy - 1.5)
  local y2 = math.floor(cy + 1.5)
  gfx.line(x + pad_x, y1, x + gw - pad_x, y1)
  gfx.line(x + pad_x, y2, x + gw - pad_x, y2)
end

-- Clasifica claramente la acción sobre un bloque para el inspector del mouse
local function describe_block_action(b, g, pc)
  local res_peak = b.peak_db + g
  local has_peak = (pc == 2 or pc == 3)
  local has_sib  = (pc == 1 or pc == 3)

  if has_peak and has_sib then
    if g < -0.05 then
      return T("act_pk_sib_cut"), {1.00, 0.42, 0.36}
    else
      return T("act_pk_sib_cap"), {1.00, 0.65, 0.25}
    end
  elseif has_peak then
    if g < -0.05 then
      return string.format(T("act_pk_cut"), g, res_peak), {1.00, 0.38, 0.38}
    else
      return string.format(T("act_pk_cap"), res_peak), {1.00, 0.60, 0.30}
    end
  elseif has_sib then
    return string.format(T("act_sib_cap"), g), {1.00, 0.78, 0.25}
  elseif b.rms_db < params.thresh_db and math.abs(g) < 0.05 then
    return T("act_silence"), {0.72, 0.62, 0.92}
  elseif g > 0.05 then
    return string.format(T("act_boost"), g), {0.35, 0.92, 0.62}
  elseif g < -0.05 then
    return string.format(T("act_cut"), g), {0.38, 0.84, 1.00}
  else
    return T("act_none"), {0.78, 0.82, 0.86}
  end
end

-- Encuentra el bloque más cercano a un instante dado (para el inspector de puntos cian)
local function find_block_at_time(t)
  local blocks = cache.blocks
  if not blocks or #blocks == 0 then return nil end
  local span = math.max(0.001, cache.t_end - cache.t_start)
  local norm = clamp((t - cache.t_start) / span, 0.0, 1.0)
  local idx = clamp(math.floor(norm * #blocks) + 1, 1, #blocks)
  return blocks[idx]
end

local function format_time_pos(t)
  if t < 0 then t = 0 end
  if t >= 60.0 then
    local mins = math.floor(t / 60.0)
    local secs = t - mins * 60.0
    return string.format("%d:%05.2f", mins, secs)
  else
    return string.format("%.2fs", t)
  end
end

local function seek_reaper_to_x(mx, gx, gw)
  if not cache.blocks or #cache.blocks == 0 then return nil end
  local span = math.max(0.001, cache.t_end - cache.t_start)
  local norm = clamp((mx - gx) / gw, 0.0, 1.0)
  local t_seek = cache.t_start + norm * span
  r.SetEditCurPos(t_seek, true, true)
  return t_seek
end

local function draw_visor(gx, gy, gw, gh, sc, mouse_down, mouse_held, right_down)
  gw = math.max(40, math.floor(gw))
  gh = math.max(60, math.floor(gh))

  local f_axis = math.max(10, math.floor(11 * sc))
  local f_lbl  = math.max(10, math.floor(11.5 * sc))
  local hit_tol = math.max(7, math.floor(9 * sc))
  local show_fader = show_fader_curve or confirm_mode
  local fader_range = math.max(6.0, params.max_gain)

  local cap = gfx.mouse_cap
  local ctrl_held  = (cap & 4) == 4
  local shift_held = (cap & 8) == 8
  local alt_held   = (cap & 16) == 16

  local blocks  = cache.blocks
  local gains   = cache.gains
  local prot    = cache.prot
  local env_pts = cache.env_pts

  -- 0A. Interacción directa con los puntos cian en modo vista previa ("Aplicar...")
  local hover_pt = nil
  local inside_visor = point_in_rect(gfx.mouse_x, gfx.mouse_y, gx - 4, gy - 4, gw + 8, gh + 8)

  if confirm_mode and env_pts and #env_pts > 0 and not active_slider and not active_line and not scrubbing_cursor then
    local pt_hit_r = math.max(9, math.floor(11.5 * sc))

    if active_pt and env_pts[active_pt] then
      hover_pt = active_pt
    elseif not painting_fader and inside_visor then
      local best_idx = nil
      local best_d2 = pt_hit_r * pt_hit_r
      for i, pt in ipairs(env_pts) do
        local px = gx + pt.norm_x * gw
        local py = y_from_gain(pt.gain_db, gy, gh, fader_range)
        local dx = gfx.mouse_x - px
        local dy = gfx.mouse_y - py
        local d2 = dx * dx + dy * dy
        if d2 <= best_d2 then
          best_d2 = d2
          best_idx = i
        end
      end
      hover_pt = best_idx
    end

    -- Clic izquierdo en modo confirmación
    if mouse_down and inside_visor then
      local now = r.time_precise()
      local is_dbl = (now - last_click_time <= 0.34)
        and (math.abs(gfx.mouse_x - last_click_x) <= 9)
        and (math.abs(gfx.mouse_y - last_click_y) <= 9)
      last_click_time, last_click_x, last_click_y = now, gfx.mouse_x, gfx.mouse_y

      if ctrl_held then
        -- Dibujo a mano alzada sobre la curva cian
        push_pt_undo()
        painting_fader = true
        local cur_x = clamp(gfx.mouse_x, gx, gx + gw)
        local raw_g = gain_from_y(gfx.mouse_y, gy, gh, fader_range)
        local cur_g = clamp(math.floor(raw_g * 10 + 0.5) / 10, -fader_range, fader_range)
        paint_last_x, paint_last_g = cur_x, cur_g

        local brush_r = math.max(5, math.floor(6 * sc))
        local changed = false
        for _, pt in ipairs(env_pts) do
          local px = gx + pt.norm_x * gw
          if math.abs(px - cur_x) <= brush_r then
            pt.gain_db = cur_g
            pt.edited = true
            changed = true
          end
        end
        if changed then sync_gains_from_env_pts(true) end
      elseif hover_pt then
        if alt_held then
          if delete_env_point(hover_pt) then
            hover_pt = nil
          end
        else
          push_pt_undo()
          active_pt = hover_pt
          pt_drag_start_x = gfx.mouse_x
          pt_drag_unlock_x = false
        end
      elseif is_dbl then
        local on_line_badge = false
        for _, key in ipairs(line_order) do
          local _, _, bx, by, bw, bh = get_line_badge_rect(key, gx, gy, gw, gh, f_lbl)
          if point_in_rect(gfx.mouse_x, gfx.mouse_y, bx, by, bw, bh) then
            on_line_badge = true
            break
          end
        end
        if not on_line_badge then
          -- Doble clic en el visor añade un nuevo punto cian
          local span = math.max(0.001, cache.t_end - cache.t_start)
          local t_click = cache.t_start + clamp((gfx.mouse_x - gx) / gw, 0.0, 1.0) * span
          local raw_g = gain_from_y(gfx.mouse_y, gy, gh, fader_range)
          local g_click = clamp(math.floor(raw_g * 10 + 0.5) / 10, -fader_range, fader_range)
          local new_idx = insert_env_point(t_click, g_click)
          if new_idx then
            active_pt = new_idx
            hover_pt = new_idx
            pt_drag_start_x = gfx.mouse_x
            pt_drag_unlock_x = false
            last_click_time = 0
          end
        end
      end
    end

    -- Clic derecho sobre un punto cian lo elimina
    if right_down and hover_pt and not active_pt and not painting_fader then
      if delete_env_point(hover_pt) then
        hover_pt = nil
      end
    end

    -- Arrastrando un punto cian
    if active_pt and mouse_held and env_pts[active_pt] then
      local pt = env_pts[active_pt]
      local g_step = shift_held and 0.05 or 0.1
      local raw_g = gain_from_y(gfx.mouse_y, gy, gh, fader_range)
      local new_g = clamp(math.floor((raw_g / g_step) + 0.5) * g_step, -fader_range, fader_range)
      local changed = false

      if math.abs(new_g - pt.gain_db) > 1e-4 then
        pt.gain_db = new_g
        changed = true
      end

      -- Movimiento horizontal (con pequeña zona muerta para facilitar ajustes verticales; Shift bloquea X)
      if not shift_held then
        if not pt_drag_unlock_x and math.abs(gfx.mouse_x - pt_drag_start_x) >= 6 then
          pt_drag_unlock_x = true
        end
        if pt_drag_unlock_x then
          local t_start, t_end = cache.t_start, cache.t_end
          local span = math.max(0.001, t_end - t_start)
          local raw_t = t_start + clamp((gfx.mouse_x - gx) / gw, 0.0, 1.0) * span
          local min_t = (active_pt > 1) and (env_pts[active_pt - 1].time + 0.005) or (t_start + 0.005)
          local max_t = (active_pt < #env_pts) and (env_pts[active_pt + 1].time - 0.005) or (t_end - 0.005)
          if min_t <= max_t then
            local new_t = clamp(raw_t, min_t, max_t)
            if math.abs(new_t - pt.time) > 1e-4 then
              pt.time = new_t
              pt.norm_x = clamp((new_t - t_start) / span, 0.0, 1.0)
              changed = true
            end
          end
        end
      end

      if changed then
        pt.edited = true
        sync_gains_from_env_pts(true)
      end
    end

    -- Pintando/moldeando curva a mano alzada (Ctrl + Arrastrar)
    if painting_fader and mouse_held then
      local cur_x = clamp(gfx.mouse_x, gx, gx + gw)
      local raw_g = gain_from_y(gfx.mouse_y, gy, gh, fader_range)
      local cur_g = clamp(math.floor(raw_g * 10 + 0.5) / 10, -fader_range, fader_range)
      local x_min = math.min(paint_last_x, cur_x)
      local x_max = math.max(paint_last_x, cur_x)
      local pad_brush = math.max(4, math.floor(5 * sc))
      local dx = cur_x - paint_last_x
      local changed = false

      for _, pt in ipairs(env_pts) do
        local px = gx + pt.norm_x * gw
        if px >= x_min - pad_brush and px <= x_max + pad_brush then
          local target_g
          if math.abs(dx) > 0.5 then
            local frac = clamp((px - paint_last_x) / dx, 0.0, 1.0)
            target_g = paint_last_g + (cur_g - paint_last_g) * frac
          else
            target_g = cur_g
          end
          target_g = clamp(math.floor(target_g * 10 + 0.5) / 10, -fader_range, fader_range)
          if math.abs(target_g - pt.gain_db) > 1e-4 then
            pt.gain_db = target_g
            pt.edited = true
            changed = true
          end
        end
      end

      paint_last_x, paint_last_g = cur_x, cur_g
      if changed then
        sync_gains_from_env_pts(true)
      end
    end

    -- Rueda del mouse sobre un punto cian para ajuste paso a paso
    if hover_pt and not active_pt and not painting_fader and gfx.mouse_wheel ~= 0 and env_pts[hover_pt] then
      local pt = env_pts[hover_pt]
      local w_step = shift_held and 0.1 or 0.5
      local dir = (gfx.mouse_wheel > 0) and 1 or -1
      local next_g = clamp(math.floor(((pt.gain_db + dir * w_step) / w_step) + 0.5) * w_step, -fader_range, fader_range)
      if math.abs(next_g - pt.gain_db) > 1e-4 then
        push_pt_undo()
        pt.gain_db = next_g
        pt.edited = true
        sync_gains_from_env_pts(true)
      end
      gfx.mouse_wheel = 0
    end
  end

  -- 0B. Interacción de arrastre, rueda y doble clic en etiqueta sobre las líneas de umbral
  local hover_line = nil
  local hover_badge = nil
  local block_lines = (active_slider ~= nil) or (active_pt ~= nil) or painting_fader or scrubbing_cursor
    or (confirm_mode and (hover_pt ~= nil or ctrl_held))

  if not block_lines then
    if active_line then
      hover_line = active_line
    elseif point_in_rect(gfx.mouse_x, gfx.mouse_y, gx, gy - 4, gw, gh + 8) then
      local best_key = nil
      local best_dist = hit_tol + 1

      for _, key in ipairs(line_order) do
        local _, _, bx, by, bw, bh = get_line_badge_rect(key, gx, gy, gw, gh, f_lbl)
        if point_in_rect(gfx.mouse_x, gfx.mouse_y, bx, by, bw, bh) then
          best_key = key
          hover_badge = key
          break
        end
      end

      if not best_key then
        for _, key in ipairs(line_order) do
          local yl = y_from_db(params[key], gy, gh)
          local d = math.abs(gfx.mouse_y - yl)
          if d <= hit_tol and d < best_dist then
            best_dist = d
            best_key = key
          end
        end
      end
      hover_line = best_key
    end

    if mouse_down and hover_line and not active_line then
      if hover_badge then
        local now = r.time_precise()
        if last_badge_click_key == hover_badge and (now - last_badge_click_time) <= 0.35 then
          last_badge_click_key = nil
          last_badge_click_time = 0
          prompt_param_value(get_slider_by_key(hover_badge))
        else
          last_badge_click_key = hover_badge
          last_badge_click_time = now
          active_line = hover_line
        end
      else
        active_line = hover_line
      end
    end

    if active_line and mouse_held then
      local def = line_defs[active_line]
      local raw_db = db_from_y(gfx.mouse_y, gy, gh)
      local stepped = math.floor((raw_db / def.step) + 0.5) * def.step
      local clamped = clamp(stepped, def.min, def.max)
      if clamped ~= params[active_line] then
        params[active_line] = clamped
        recompute_preview()
      end
    elseif hover_line and not active_line and gfx.mouse_wheel ~= 0 then
      local def = line_defs[hover_line]
      local dir = (gfx.mouse_wheel > 0) and 1 or -1
      local next_v = clamp(params[hover_line] + dir * def.step, def.min, def.max)
      next_v = math.floor((next_v / def.step) + 0.5) * def.step
      if next_v ~= params[hover_line] then
        params[hover_line] = next_v
        recompute_preview()
      end
    end
  end

  -- 0C. Clic / arrastre en zona libre de la onda para saltar en REAPER (y doble clic para reproducir)
  local can_seek = (not active_slider) and (not active_line) and (not hover_line)
    and (not active_pt) and (not hover_pt) and (not painting_fader)
    and (not (confirm_mode and ctrl_held))

  if can_seek and blocks and #blocks > 0 and mouse_down and point_in_rect(gfx.mouse_x, gfx.mouse_y, gx, gy, gw, gh) then
    local now = r.time_precise()
    local is_dbl_nav = (not confirm_mode)
      and (now - last_nav_click_time <= 0.34)
      and (math.abs(gfx.mouse_x - last_nav_click_x) <= 9)
      and (math.abs(gfx.mouse_y - last_nav_click_y) <= 9)
    last_nav_click_time, last_nav_click_x, last_nav_click_y = now, gfx.mouse_x, gfx.mouse_y

    seek_reaper_to_x(gfx.mouse_x, gx, gw)
    scrubbing_cursor = true
    scrub_last_x = gfx.mouse_x

    if is_dbl_nav then
      if (r.GetPlayState() & 1) == 0 then
        r.OnPlayButton()
      end
      last_nav_click_time = 0
    end
  elseif scrubbing_cursor and mouse_held then
    if math.abs(gfx.mouse_x - scrub_last_x) >= 1 then
      seek_reaper_to_x(gfx.mouse_x, gx, gw)
      scrub_last_x = gfx.mouse_x
    end
  end

  -- Fondo del visor
  gfx.set(0.08, 0.09, 0.11, 1)
  gfx.rect(gx, gy, gw, gh, 1)

  -- Cuadrícula y eje izquierdo (dBFS)
  local grid_dbs = {0, -12, -24, -36, -48, -60}
  gfx.setfont(1, "Segoe UI", f_axis)
  for _, db in ipairs(grid_dbs) do
    local y = math.floor(y_from_db(db, gy, gh) + 0.5)
    gfx.set(1, 1, 1, 0.07)
    gfx.line(gx, y, gx + gw, y)

    local lbl = string.format("%d", db)
    local tw, th = gfx.measurestr(lbl)
    gfx.set(0.55, 0.58, 0.64, 1)
    gfx.x = gx - tw - math.floor(6 * sc)
    gfx.y = y - th * 0.5
    gfx.drawstr(lbl)
  end

  -- Eje derecho en cian (Escala del Fader +/- dB)
  if show_fader then
    local f_ticks = { fader_range, fader_range * 0.5, 0, -fader_range * 0.5, -fader_range }
    gfx.setfont(1, "Segoe UI", f_axis)
    for _, gv in ipairs(f_ticks) do
      local y = math.floor(y_from_gain(gv, gy, gh, fader_range) + 0.5)
      local lbl
      if math.abs(gv) < 0.01 then
        lbl = "0dB"
      elseif math.abs(gv - math.floor(gv + 0.5)) < 0.05 then
        lbl = string.format("%+d", math.floor(gv + 0.5))
      else
        lbl = string.format("%+.1f", gv)
      end
      local _, th = gfx.measurestr(lbl)
      gfx.set(0.32, 0.85, 1.0, (math.abs(gv) < 0.01) and 0.95 or 0.72)
      gfx.x = gx + gw + math.floor(5 * sc)
      gfx.y = y - th * 0.5
      gfx.drawstr(lbl)
    end
  end

  -- Refrescar referencias por si cambiaron al editar
  gains   = cache.gains
  env_pts = cache.env_pts

  if blocks and #blocks > 0 and gains and prot then
    local n = #blocks
    local base_y = gy + gh
    local dot_r = clamp(2.5 * sc, 2.0, 4.5)
    local bar_dim = confirm_mode and 0.58 or 1.0

    -- 1. Barras de Pico, RMS y bloques protegidos
    if n <= gw then
      local bw = gw / n
      local draw_w = math.max(1, math.floor(bw - 0.5))
      for i = 1, n do
        local b = blocks[i]
        local p_code = prot[i]
        local x = gx + (i - 1) * bw
        local y_peak = y_from_db(b.peak_db, gy, gh)
        local y_rms  = y_from_db(b.rms_db,  gy, gh)

        if p_code == 2 or p_code == 3 then
          gfx.set(0.92, 0.30, 0.30, 0.85 * bar_dim)
        elseif p_code == 1 then
          gfx.set(0.95, 0.68, 0.16, 0.82 * bar_dim)
        else
          gfx.set(0.28, 0.35, 0.45, 0.72 * bar_dim)
        end
        if base_y - y_peak > 0.5 then
          gfx.rect(x, y_peak, draw_w, base_y - y_peak, 1)
        end

        if p_code == 0 then
          gfx.set(0.20, 0.50, 0.78, 0.78 * bar_dim)
        elseif p_code == 1 then
          gfx.set(0.82, 0.55, 0.12, 0.65 * bar_dim)
        else
          gfx.set(0.76, 0.22, 0.24, 0.65 * bar_dim)
        end
        if base_y - y_rms > 0.5 then
          gfx.rect(x, y_rms, draw_w, base_y - y_rms, 1)
        end

        if p_code > 0 and b.peak_db > DB_MIN then
          local cx = x + draw_w * 0.5
          local cy = clamp(y_peak, gy + dot_r + 1, base_y - dot_r - 1)
          if p_code == 1 then
            gfx.set(1.0, 0.82, 0.25, bar_dim)
          else
            gfx.set(1.0, 0.38, 0.38, bar_dim)
          end
          gfx.circle(cx, cy, dot_r, 1, 1)
          if p_code == 3 then
            gfx.set(1.0, 0.82, 0.25, bar_dim)
            gfx.circle(cx, cy, dot_r * 0.5, 1, 1)
          end
        end
      end
    else
      for px = 0, gw - 1 do
        local i1 = math.floor(px * n / gw) + 1
        local i2 = math.max(i1, math.floor((px + 1) * n / gw))
        local max_pk, max_rms, best_prot = -120.0, -120.0, 0
        for i = i1, math.min(i2, n) do
          local b = blocks[i]
          if b.peak_db > max_pk then max_pk = b.peak_db end
          if b.rms_db > max_rms then max_rms = b.rms_db end
          local pc = prot[i]
          if pc > best_prot then best_prot = pc end
        end

        local x = gx + px
        local y_peak = y_from_db(max_pk, gy, gh)
        local y_rms  = y_from_db(max_rms, gy, gh)

        if best_prot == 2 or best_prot == 3 then
          gfx.set(0.92, 0.30, 0.30, 0.90 * bar_dim)
        elseif best_prot == 1 then
          gfx.set(0.95, 0.68, 0.16, 0.88 * bar_dim)
        else
          gfx.set(0.28, 0.35, 0.45, 0.72 * bar_dim)
        end
        if base_y - y_peak > 0.5 then
          gfx.line(x, y_peak, x, base_y)
        end

        if best_prot == 0 and base_y - y_rms > 0.5 then
          gfx.set(0.20, 0.50, 0.78, 0.78 * bar_dim)
          gfx.line(x, y_rms, x, base_y)
        end
      end
    end

    -- 2. Curva verde del RMS resultante (se actualiza en tiempo real al mover puntos cian)
    gfx.set(0.32, 0.95, 0.55, confirm_mode and 0.62 or 0.92)
    local prev_x, prev_y = nil, nil
    local step = math.max(1, math.floor(n / gw))
    for i = 1, n, step do
      local b = blocks[i]
      local cx = gx + ((i - 0.5) / n) * gw
      local res_rms = b.rms_db + gains[i]
      local cy = y_from_db(res_rms, gy, gh)
      if prev_x then
        gfx.line(prev_x, prev_y, cx, cy, 1)
        if sc >= 1.15 then
          gfx.line(prev_x, prev_y + 1, cx, cy + 1, 1)
        end
      end
      prev_x, prev_y = cx, cy
    end

    -- 2B. Curva y puntos exactos del Fader de Volumen (editables en confirm_mode)
    if show_fader and env_pts and #env_pts > 0 then
      local y_zero = math.floor(y_from_gain(0.0, gy, gh, fader_range) + 0.5)

      gfx.set(0.28, 0.85, 1.0, confirm_mode and 0.48 or 0.28)
      draw_dashed_hline(gx, y_zero, gx + gw, math.max(3, math.floor(4 * sc)), math.max(3, math.floor(4 * sc)))

      local fill_alpha = confirm_mode and 0.20 or 0.11
      for i = 1, #env_pts - 1 do
        local p1, p2 = env_pts[i], env_pts[i + 1]
        local x1 = gx + p1.norm_x * gw
        local x2 = gx + p2.norm_x * gw
        local y1 = y_from_gain(p1.gain_db, gy, gh, fader_range)
        local y2 = y_from_gain(p2.gain_db, gy, gh, fader_range)
        local steps = math.max(1, math.floor(math.abs(x2 - x1)))
        for s = 0, steps do
          local frac = s / steps
          local sx = x1 + (x2 - x1) * frac
          local sy = y1 + (y2 - y1) * frac
          if sy < y_zero then
            gfx.set(0.22, 0.88, 1.0, fill_alpha)
            gfx.line(sx, sy, sx, y_zero)
          elseif sy > y_zero then
            gfx.set(0.30, 0.62, 1.0, fill_alpha * 1.15)
            gfx.line(sx, y_zero, sx, sy)
          end
        end
      end

      local line_alpha = confirm_mode and 1.0 or 0.90
      gfx.set(0.28, 0.90, 1.0, line_alpha)
      local fx_prev, fy_prev = nil, nil
      for _, pt in ipairs(env_pts) do
        local fx = gx + pt.norm_x * gw
        local fy = y_from_gain(pt.gain_db, gy, gh, fader_range)
        if fx_prev then
          gfx.line(fx_prev, fy_prev, fx, fy, 1)
          gfx.line(fx_prev, fy_prev + 1, fx, fy + 1, 1)
          if confirm_mode then
            gfx.line(fx_prev, fy_prev - 1, fx, fy - 1, 1)
          end
        end
        fx_prev, fy_prev = fx, fy
      end

      local pt_count = #env_pts
      local node_r = confirm_mode and clamp(3.8 * sc, 3.0, 5.2) or clamp(2.4 * sc, 1.8, 3.5)
      if pt_count > gw * 0.45 and not confirm_mode then
        node_r = math.max(1.5, node_r * 0.65)
      end
      local draw_step = (not confirm_mode and pt_count > gw * 0.65) and math.ceil(pt_count / (gw * 0.55)) or 1

      for i = 1, pt_count do
        local pt = env_pts[i]
        local is_special = (i == hover_pt) or (i == active_pt) or pt.edited
        if is_special or ((i - 1) % draw_step == 0) then
          local fx = gx + pt.norm_x * gw
          local fy = y_from_gain(pt.gain_db, gy, gh, fader_range)
          local r_draw = pt.edited and (node_r + 0.7) or node_r

          gfx.set(0.05, 0.10, 0.14, 0.95)
          gfx.circle(fx, fy, r_draw + 1.0, 1, 1)
          if pt.edited then
            gfx.set(1.00, 0.88, 0.32, 1.0)
          else
            gfx.set(0.45, 0.95, 1.0, 1.0)
          end
          gfx.circle(fx, fy, r_draw, 1, 1)
        end
      end

      -- Resaltado de punto bajo cursor o en arrastre
      local sel_idx = active_pt or hover_pt
      if confirm_mode and sel_idx and env_pts[sel_idx] then
        local pt = env_pts[sel_idx]
        local fx = gx + pt.norm_x * gw
        local fy = y_from_gain(pt.gain_db, gy, gh, fader_range)
        local hi_r = node_r + (active_pt and 2.6 or 1.8)

        if active_pt then
          gfx.set(1.0, 0.92, 0.45, 0.28)
          gfx.line(fx, gy, fx, gy + gh)
          gfx.line(gx, fy, gx + gw, fy)
        end

        gfx.set(0.04, 0.08, 0.12, 0.95)
        gfx.circle(fx, fy, hi_r + 1.6, 1, 1)
        gfx.set(1.0, 1.0, 1.0, 0.98)
        gfx.circle(fx, fy, hi_r + 0.6, 0, 1)
        if pt.edited or active_pt then
          gfx.set(1.00, 0.90, 0.35, 1.0)
        else
          gfx.set(0.55, 0.98, 1.00, 1.0)
        end
        gfx.circle(fx, fy, hi_r - 0.6, 1, 1)
      end

      -- Indicador visual de pincel durante Ctrl+Arrastra
      if confirm_mode and painting_fader then
        local cx = clamp(gfx.mouse_x, gx, gx + gw)
        local cy = clamp(gfx.mouse_y, gy, gy + gh)
        gfx.set(1.0, 0.88, 0.35, 0.35)
        gfx.line(cx, gy, cx, gy + gh)
        gfx.line(gx, cy, gx + gw, cy)
        gfx.set(1.0, 0.90, 0.35, 0.95)
        gfx.circle(cx, cy, math.max(5, math.floor(6 * sc)), 0, 1)
      end
    end
  else
    gfx.setfont(1, "Segoe UI", math.max(12, math.floor(13 * sc)))
    gfx.set(0.55, 0.58, 0.65, 1)
    local msg = T("empty_visor")
    local tw, th = gfx.measurestr(msg)
    gfx.x = gx + (gw - tw) * 0.5
    gfx.y = gy + (gh - th) * 0.5
    gfx.drawstr(msg)
  end

  -- 3. Líneas horizontales interactivas
  local dash_l = math.max(4, math.floor(6 * sc))
  local gap_l  = math.max(3, math.floor(4 * sc))

  local function draw_threshold_line(key, col_line, col_txt, is_solid, dash_mult)
    local y_l, lbl, bx, by, bw, bh = get_line_badge_rect(key, gx, gy, gw, gh, f_lbl)
    local is_hov = (hover_line == key)
    local is_act = (active_line == key)
    local alpha = (is_hov or is_act) and 1.0 or (confirm_mode and 0.45 or 0.90)

    gfx.set(col_line[1], col_line[2], col_line[3], alpha)
    if is_solid or is_act then
      gfx.line(gx, y_l, gx + gw, y_l)
      gfx.line(gx, y_l + 1, gx + gw, y_l + 1)
      if is_act then
        gfx.line(gx, y_l - 1, gx + gw, y_l - 1)
      end
    else
      local d = math.floor(dash_l * (dash_mult or 1.0))
      draw_dashed_hline(gx, y_l, gx + gw, d, gap_l)
      if is_hov then
        draw_dashed_hline(gx, y_l + 1, gx + gw, d, gap_l)
      end
    end

    gfx.set(0.08, 0.09, 0.11, (is_hov or is_act) and 0.95 or (confirm_mode and 0.68 or 0.82))
    gfx.rect(bx, by, bw, bh, 1)
    if is_hov or is_act then
      gfx.set(col_line[1], col_line[2], col_line[3], is_act and 1.0 or 0.75)
      gfx.rect(bx, by, bw, bh, 0)
    end

    gfx.setfont(1, "Segoe UI", f_lbl, string.byte("b"))
    gfx.set(col_txt[1], col_txt[2], col_txt[3], (is_hov or is_act) and 1.0 or (confirm_mode and 0.65 or 1.0))
    gfx.x, gfx.y = bx + 5, by + 1
    gfx.drawstr(lbl)

    if is_hov or is_act then
      local grip_x = clamp(gfx.mouse_x, gx + 26, gx + gw - 26)
      if point_in_rect(grip_x, y_l, bx - 16, by - 8, bw + 32, bh + 16) then
        grip_x = gx + gw * 0.5
      end
      draw_line_grip(grip_x, y_l, col_txt[1], col_txt[2], col_txt[3], sc, is_act)
    end
  end

  local styles = {
    thresh_db = { col = {0.72, 0.52, 0.95}, txt = {0.82, 0.68, 1.00}, solid = false, mult = 1.0 },
    target_db = { col = {0.30, 0.90, 0.62}, txt = {0.42, 0.98, 0.72}, solid = false, mult = 1.4 },
    peak_ceil = { col = {1.00, 0.34, 0.34}, txt = {1.00, 0.48, 0.48}, solid = true,  mult = 1.0 }
  }
  local draw_order = { "thresh_db", "target_db", "peak_ceil" }
  for _, key in ipairs(draw_order) do
    if key ~= active_line then
      local st = styles[key]
      draw_threshold_line(key, st.col, st.txt, st.solid, st.mult)
    end
  end
  if active_line then
    local st = styles[active_line]
    draw_threshold_line(active_line, st.col, st.txt, st.solid, st.mult)
  end

  -- Etiqueta superior en modo confirmación / edición de puntos cian
  if confirm_mode and env_pts then
    gfx.setfont(1, "Segoe UI", f_lbl, string.byte("b"))
    local badge = string.format(T("prev_badge"), #env_pts)
    if gfx.measurestr(badge) > (gw - 24) then
      badge = string.format(T("prev_badge_s"), #env_pts)
    end
    local bw, bh = gfx.measurestr(badge)
    local bx = gx + (gw - bw - 16) * 0.5
    local by = gy + math.floor(6 * sc)
    gfx.set(0.06, 0.16, 0.22, 0.94)
    gfx.rect(bx, by, bw + 16, bh + 6, 1)
    if manual_edited then
      gfx.set(1.00, 0.88, 0.34, 0.95)
    else
      gfx.set(0.30, 0.88, 1.0, 0.95)
    end
    gfx.rect(bx, by, bw + 16, bh + 6, 0)
    gfx.x, gfx.y = bx + 8, by + 3
    gfx.drawstr(badge)
  end

  -- 4. Inspector inteligente (prioridad: pintando curva -> punto cian -> bloque de audio)
  local top_safe = confirm_mode and (gy + math.floor(30 * sc)) or (gy + math.floor(6 * sc))

  if confirm_mode and painting_fader then
    local raw_g = gain_from_y(gfx.mouse_y, gy, gh, fader_range)
    local cur_g = clamp(math.floor(raw_g * 10 + 0.5) / 10, -fader_range, fader_range)
    local hdr = string.format(T("pt_paint_hdr"), cur_g)
    gfx.setfont(1, "Segoe UI", f_lbl, string.byte("b"))
    local w1, h1 = gfx.measurestr(hdr)
    local pad_x, pad_y = math.floor(9 * sc), math.floor(5 * sc)
    local box_w, box_h = w1 + pad_x * 2 + 4, h1 + pad_y * 2
    local ix = clamp(gfx.mouse_x + 14, gx + 6, gx + gw - box_w - 6)
    local iy = (gfx.mouse_y < top_safe + box_h + 14) and (gy + gh - box_h - math.floor(6 * sc)) or top_safe

    gfx.set(0.05, 0.06, 0.08, 0.95)
    gfx.rect(ix, iy, box_w, box_h, 1)
    gfx.set(1.00, 0.88, 0.34, 0.95)
    gfx.rect(ix, iy, 3, box_h, 1)
    gfx.set(1, 1, 1, 0.14)
    gfx.rect(ix, iy, box_w, box_h, 0)
    gfx.set(1.00, 0.90, 0.40, 1)
    gfx.x, gfx.y = ix + pad_x + 2, iy + pad_y
    gfx.drawstr(hdr)

  elseif confirm_mode and (active_pt or hover_pt) and env_pts and env_pts[active_pt or hover_pt] then
    local idx = active_pt or hover_pt
    local pt = env_pts[idx]
    local b = find_block_at_time(pt.time)
    local rel_t = pt.time - cache.t_start
    local rms_orig = b and b.rms_db or -60.0
    local rms_res  = rms_orig + pt.gain_db
    local pk_res   = (b and b.peak_db or -60.0) + pt.gain_db
    local over_pk  = (b and b.peak_db > -90.0 and pk_res > params.peak_ceil + 0.05)

    local hdr
    if active_pt then
      hdr = string.format(T("pt_drag_hdr"), idx, #env_pts)
    else
      local tag = pt.edited and T("pt_edited_tag") or ""
      hdr = string.format(T("pt_hover_hdr"), idx, #env_pts, tag)
    end
    local det = string.format(T("pt_detail"), rel_t, pt.gain_db, rms_orig, rms_res, pk_res)
    if over_pk then det = det .. T("pt_peak_warn") end

    local hdr_col = over_pk and {1.00, 0.42, 0.38} or ((pt.edited or active_pt) and {1.00, 0.88, 0.34} or {0.35, 0.92, 1.00})

    gfx.setfont(1, "Segoe UI", f_lbl, string.byte("b"))
    local w1, h1 = gfx.measurestr(hdr)
    gfx.setfont(1, "Segoe UI", f_axis)
    local w2, h2 = gfx.measurestr(det)
    local pad_x, pad_y = math.floor(9 * sc), math.floor(5 * sc)
    local box_w = math.max(w1, w2) + pad_x * 2 + 4
    local box_h = h1 + h2 + pad_y * 2 + 2

    local px = gx + pt.norm_x * gw
    local py = y_from_gain(pt.gain_db, gy, gh, fader_range)
    local ix = clamp(px + 14, gx + 6, gx + gw - box_w - 6)
    local iy = top_safe
    if py < iy + box_h + 18 and (gy + gh - box_h - 6) > (iy + box_h) then
      iy = gy + gh - box_h - math.floor(6 * sc)
    end

    gfx.set(0.05, 0.06, 0.08, 0.95)
    gfx.rect(ix, iy, box_w, box_h, 1)
    gfx.set(hdr_col[1], hdr_col[2], hdr_col[3], 0.95)
    gfx.rect(ix, iy, 3, box_h, 1)
    gfx.set(1, 1, 1, 0.14)
    gfx.rect(ix, iy, box_w, box_h, 0)

    gfx.setfont(1, "Segoe UI", f_lbl, string.byte("b"))
    gfx.set(hdr_col[1], hdr_col[2], hdr_col[3], 1)
    gfx.x, gfx.y = ix + pad_x + 2, iy + pad_y
    gfx.drawstr(hdr)

    gfx.setfont(1, "Segoe UI", f_axis)
    gfx.set(0.88, 0.91, 0.95, 1)
    gfx.x, gfx.y = ix + pad_x + 2, iy + pad_y + h1 + 2
    gfx.drawstr(det)

  elseif not active_line and not active_slider and blocks and #blocks > 0
     and point_in_rect(gfx.mouse_x, gfx.mouse_y, gx, gy, gw, gh) then
    local idx = clamp(math.floor(((gfx.mouse_x - gx) / gw) * #blocks) + 1, 1, #blocks)
    local b = blocks[idx]
    local g = gains[idx]
    local pc = prot[idx]

    gfx.set(1, 1, 1, 0.28)
    gfx.line(gfx.mouse_x, gy, gfx.mouse_x, gy + gh)

    if show_fader then
      local fy_cur = y_from_gain(g, gy, gh, fader_range)
      gfx.set(1, 1, 1, 0.9)
      gfx.circle(gfx.mouse_x, fy_cur, clamp(3.5 * sc, 2.5, 4.5), 0, 1)
    end

    local action_txt, action_col = describe_block_action(b, g, pc)
    local res_peak = b.peak_db + g
    local t_hover = cache.t_start + clamp((gfx.mouse_x - gx) / gw, 0.0, 1.0) * math.max(0.001, cache.t_end - cache.t_start)
    local detail_txt = string.format(T("insp_detail"),
      format_time_pos(t_hover), b.rms_db, b.rms_db + g, b.peak_db, res_peak, g)

    gfx.setfont(1, "Segoe UI", f_lbl, string.byte("b"))
    local w1, h1 = gfx.measurestr(action_txt)
    gfx.setfont(1, "Segoe UI", f_axis)
    local w2, h2 = gfx.measurestr(detail_txt)

    local pad_x = math.floor(9 * sc)
    local pad_y = math.floor(5 * sc)
    local box_w = math.max(w1, w2) + pad_x * 2 + 4
    local box_h = h1 + h2 + pad_y * 2 + 2

    local ix = clamp(gfx.mouse_x + 12, gx + 6, gx + gw - box_w - 6)
    local iy = top_safe
    if gfx.mouse_y < iy + box_h + 14 and (gy + gh - box_h - 6) > (iy + box_h) then
      iy = gy + gh - box_h - math.floor(6 * sc)
    end

    gfx.set(0.05, 0.06, 0.08, 0.94)
    gfx.rect(ix, iy, box_w, box_h, 1)
    gfx.set(action_col[1], action_col[2], action_col[3], 0.95)
    gfx.rect(ix, iy, 3, box_h, 1)
    gfx.set(1, 1, 1, 0.14)
    gfx.rect(ix, iy, box_w, box_h, 0)

    gfx.setfont(1, "Segoe UI", f_lbl, string.byte("b"))
    gfx.set(action_col[1], action_col[2], action_col[3], 1)
    gfx.x, gfx.y = ix + pad_x + 2, iy + pad_y
    gfx.drawstr(action_txt)

    gfx.setfont(1, "Segoe UI", f_axis)
    gfx.set(0.88, 0.91, 0.95, 1)
    gfx.x, gfx.y = ix + pad_x + 2, iy + pad_y + h1 + 2
    gfx.drawstr(detail_txt)
  end

  -- 5. Cursor de edición y cabezal de reproducción (Playhead) de REAPER
  if blocks and #blocks > 0 then
    local span = cache.t_end - cache.t_start
    if span > 0.001 then
      local cur_pos = r.GetCursorPosition()
      if cur_pos >= cache.t_start and cur_pos <= cache.t_end then
        local cx = math.floor(gx + ((cur_pos - cache.t_start) / span) * gw + 0.5)
        gfx.set(1.0, 0.94, 0.72, 0.78)
        gfx.line(cx, gy, cx, gy + gh)
        local tri = math.max(4, math.floor(5 * sc))
        gfx.triangle(cx - tri, gy, cx + tri, gy, cx, gy + tri + 1)
      end

      if (r.GetPlayState() & 1) == 1 then
        local play_pos = r.GetPlayPosition()
        if play_pos >= cache.t_start and play_pos <= cache.t_end then
          local px = math.floor(gx + ((play_pos - cache.t_start) / span) * gw + 0.5)
          gfx.set(0.32, 1.0, 0.56, 0.95)
          gfx.line(px, gy, px, gy + gh)
          gfx.line(px + 1, gy, px + 1, gy + gh)
        end
      end
    end
  end

  -- Marco exterior
  if confirm_mode then
    if manual_edited then
      gfx.set(1.00, 0.88, 0.34, 0.95)
    else
      gfx.set(0.30, 0.88, 1.0, 0.95)
    end
    gfx.rect(gx, gy, gw, gh, 0)
    gfx.rect(gx + 1, gy + 1, gw - 2, gh - 2, 0)
  else
    gfx.set(0.28, 0.31, 0.37, 1)
    gfx.rect(gx, gy, gw, gh, 0)
  end
end

local function draw_legend(x, y, max_w, sc)
  local f_sz = math.max(10, math.floor(11.5 * sc))
  local box  = math.max(8, math.floor(9 * sc))
  gfx.setfont(1, "Segoe UI", f_sz)
  local pt_n = cache.env_pts and #cache.env_pts or 0
  local items = {
    { col = {0.20, 0.50, 0.78}, text = T("leg_rms") },
    { col = {0.92, 0.30, 0.30}, text = string.format(T("leg_peaks"), cache.peak_count) },
    { col = {0.95, 0.68, 0.16}, text = string.format(T("leg_sib"), cache.sib_count) },
    { col = {0.32, 0.95, 0.55}, text = T("leg_res_rms") },
    { col = {0.28, 0.90, 1.00}, text = string.format(T("leg_fader"), pt_n) }
  }
  if manual_edited and manual_edit_count > 0 then
    items[#items + 1] = { col = {1.00, 0.88, 0.32}, text = string.format(T("leg_edited"), manual_edit_count) }
  end

  local cx, cy = x, y
  local _, th = gfx.measurestr("Ag")
  local gap_x = math.floor(15 * sc)
  local line_step = th + math.floor(4 * sc)

  for _, it in ipairs(items) do
    local tw = gfx.measurestr(it.text)
    local item_w = box + math.floor(5 * sc) + tw + gap_x
    if cx > x and (cx + item_w - gap_x) > (x + max_w) then
      cx = x
      cy = cy + line_step
    end
    local box_y = cy + (th - box) * 0.5
    gfx.set(it.col[1], it.col[2], it.col[3], 1)
    gfx.rect(cx, box_y, box, box, 1)
    gfx.set(0.78, 0.82, 0.87, 1)
    gfx.x, gfx.y = cx + box + math.floor(5 * sc), cy
    gfx.drawstr(it.text)
    cx = cx + item_w
  end
end

local function draw_slider(idx, s, sx, sy, sw, sc, mouse_down, mouse_held)
  local val = params[s.key]
  if point_in_rect(gfx.mouse_x,gfx.mouse_y,sx,sy,sw,40*sc) then
    local hints={strength={"Intensidad del nivelado automatico.","Strength of automatic leveling."},window_ms={"Ventana corta: mas detalle; larga: mas suavidad.","Short window: more detail; long: smoother."},target_db={"Objetivo RMS; no es LUFS.","RMS target, not LUFS."},thresh_db={"Evita subir silencios y ruido de fondo.","Avoids boosting silence and noise."},max_gain={"Limita la correccion positiva y negativa.","Limits positive and negative correction."},peak_ceil={"Proteccion estimada de picos; no es un limitador.","Estimated peak protection, not a limiter."},sibilance={"Reduce el aumento de energia de alta frecuencia.","Reduces boosts in high-frequency energy."}}
    local h=hints[s.key];if h then ui.hint=h[lang=="es" and 1 or 2] end
  end
  local norm = (val - s.min) / (s.max - s.min)
  local f_sz = math.max(11, math.floor(13.5 * sc))

  gfx.setfont(1, "Segoe UI", f_sz)
  local val_str = format_num(val, s.step) .. s.unit
  local tw, th = gfx.measurestr(val_str)

  local lbl_over = point_in_rect(gfx.mouse_x, gfx.mouse_y, sx - 2, sy - 2, sw + 4, th + 4)
  local can_edit_lbl = (not active_slider) and (not active_line) and (not active_pt)
    and (not painting_fader) and (not scrubbing_cursor)

  if lbl_over and can_edit_lbl then
    gfx.set(0.24, 0.34, 0.46, 0.45)
    gfx.rect(sx + sw - tw - 4, sy - 1, tw + 8, th + 2, 1)
  end

  if mouse_down and lbl_over and can_edit_lbl then
    local now = r.time_precise()
    if last_lbl_click_key == s.key and (now - last_lbl_click_time) <= 0.35 then
      last_lbl_click_key = nil
      last_lbl_click_time = 0
      prompt_param_value(s)
      val = params[s.key]
      norm = (val - s.min) / (s.max - s.min)
      val_str = format_num(val, s.step) .. s.unit
      tw, th = gfx.measurestr(val_str)
    else
      last_lbl_click_key = s.key
      last_lbl_click_time = now
    end
  end

  gfx.set(0.82, 0.85, 0.89, 1)
  gfx.x, gfx.y = sx, sy
  gfx.drawstr(T(s.label_key))

  gfx.set(lbl_over and 0.65 or 0.45, lbl_over and 0.88 or 0.78, 1.0, 1)
  gfx.x, gfx.y = sx + sw - tw, sy
  gfx.drawstr(val_str)

  local by = sy + th + math.floor(3 * sc)
  local bh = math.max(11, math.floor(14 * sc))
  local track_h = math.max(6, math.floor(8 * sc))
  local track_y = by + (bh - track_h) * 0.5
  local handle_w = math.max(7, math.floor(8 * sc))

  if mouse_down and not active_line and not active_pt and not painting_fader
     and point_in_rect(gfx.mouse_x, gfx.mouse_y, sx - 4, by - 4, sw + 8, bh + 8) then
    active_slider = idx
  end

  if active_slider == idx and mouse_held then
    local new_norm = clamp((gfx.mouse_x - sx) / sw, 0, 1)
    local raw = s.min + new_norm * (s.max - s.min)
    local stepped = math.floor((raw / s.step) + 0.5) * s.step
    local clamped = clamp(stepped, s.min, s.max)
    if clamped ~= params[s.key] then
      params[s.key] = clamped
      selected_preset = 0
      if s.key == "window_ms" then
        need_window_reanalyze = true
      else
        recompute_preview()
      end
    end
    norm = (params[s.key] - s.min) / (s.max - s.min)
  end

  gfx.set(0.22, 0.24, 0.28, 1)
  gfx.rect(sx, track_y, sw, track_h, 1)

  if s.key == "peak_ceil" then
    gfx.set(0.92, 0.34, 0.34, 1)
  elseif s.key == "sibilance" then
    gfx.set(0.92, 0.65, 0.18, 1)
  elseif s.key == "target_db" then
    gfx.set(0.26, 0.78, 0.52, 1)
  elseif s.key == "thresh_db" then
    gfx.set(0.65, 0.48, 0.88, 1)
  else
    gfx.set(0.32, 0.74, 0.53, 1)
  end
  gfx.rect(sx, track_y, sw * norm, track_h, 1)

  gfx.set(0.92, 0.95, 0.98, 1)
  gfx.rect(sx + sw * norm - handle_w * 0.5, by, handle_w, bh, 1)
end

-- Detecta cambios en pista o selección de tiempo para actualizar el visor automáticamente
local function check_auto_refresh()
  local tr = r.GetSelectedTrack(0, 0)
  local ts, te = r.GetSet_LoopTimeRange(false, false, 0, 0, false)

  local project=r.EnumProjects(-1,"")
  if project~=ui.project or tr ~= last_seen_track or math.abs(ts - last_seen_start) > 0.001 or math.abs(te - last_seen_end) > 0.001 then
    ui.project=project
    last_seen_track = tr
    last_seen_start = ts
    last_seen_end = te
    cancel_live_preview()
    pending_analyze_at = r.time_precise() + 0.22
  end

  if pending_analyze_at and not active_slider and not active_line and not active_pt and not painting_fader
     and r.time_precise() >= pending_analyze_at then
    pending_analyze_at = nil
    if tr and (te - ts >= 0.05) then
      if (te - ts) <= 120.0 then
        refresh_analysis(false)
      else
        cache.blocks=nil;recompute_preview(true);set_status("st_long_region", false)
      end
    else
      cache.blocks=nil;recompute_preview(true);set_status(tr and "st_err_range" or "st_err_track",false)
    end
  end
end

local function loop()
  if pending_manual_reopen_at and r.time_precise() >= pending_manual_reopen_at then
    pending_manual_reopen_at = nil
    launch_manual_script()
  end

  local ext_lang = r.GetExtState(EXT_SECTION, "lang")
  if (ext_lang == "es" or ext_lang == "en") and ext_lang ~= lang then
    lang = ext_lang
  end

  local char = gfx.getchar()
  if char < 0 then
    cancel_live_preview()
    save_window_state()
    return
  end
  if char == 27 then -- Esc
    if confirm_mode then
      cancel_live_preview()
      if manual_edited then recompute_preview() end
      set_status("st_cancelled", false)
    else
      save_window_state()
      return
    end
  elseif char == 13 and confirm_mode then -- Enter confirma
    apply_normalization()
  elseif char == 26 and confirm_mode then -- Ctrl+Z deshace último cambio manual de puntos cian
    undo_last_pt_edit()
  elseif char == 32 then -- Espacio: Play / Stop en REAPER
    r.Main_OnCommand(40044, 0)
  end

  local w, h = gfx.w, gfx.h
  if w >= 420 and h >= 380 then
    local d, wx, wy = gfx.dock(-1, 0, 0, 0, 0)
    last_win.dock, last_win.x, last_win.y, last_win.w, last_win.h = d, wx, wy, w, h
  end

  local cap = gfx.mouse_cap
  local mouse_down = (cap & 1 == 1) and (last_cap & 1 == 0)
  local mouse_held = (cap & 1 == 1)
  local right_down = (cap & 2 == 2) and (last_cap & 2 == 0)

  if not mouse_held then
    if active_slider and need_window_reanalyze then
      need_window_reanalyze = false
      refresh_analysis(false, true)
    end
    active_slider = nil
    active_line = nil
    active_pt = nil
    pt_drag_unlock_x = false
    painting_fader = false
    scrubbing_cursor = false
  end

  check_auto_refresh()

  ui.hint=nil
  local sc=clamp(math.min(w/850,h/650),0.54,1.65)
  local pad=math.floor(16*sc);local gap_v=math.floor(8*sc)
  local f_btn=math.max(10,math.floor(13*sc));local f_top_btn=math.max(10,math.floor(11.5*sc))
  local btn_clicked=mouse_down and not active_slider and not active_line and not active_pt and not painting_fader and not scrubbing_cursor
  local content_w=w-pad*2;local compact_hdr=w<650
  local top_h=math.floor(27*sc);local top_y=math.floor(9*sc)
  local act_h=math.floor(36*sc);local status_h=math.floor(30*sc)
  local act_y=h-status_h-act_h-gap_v*2
  local row_h=math.floor(43*sc);local tab_h=math.floor(27*sc);local preset_h=math.floor(29*sc)
  local cols=w>=500 and 2 or 1
  local ids=ui.page==1 and {1,3,5,2} or ui.page==2 and {4,6,7} or {1,2,3,4,5,6,7}
  local rows=math.ceil(#ids/cols)
  local extra_h=ui.page==2 and row_h or 0
  local control_h=rows*row_h+extra_h+row_h
  local sliders_y=act_y-gap_v-control_h
  local tab_y=sliders_y-tab_h-gap_v
  local legend_h=math.floor(40*sc)
  local visor_y=top_y+top_h+preset_h+gap_v*3
  local visor_h=tab_y-visor_y-legend_h-gap_v
  gfx.set(.075,.125,.105,1);gfx.rect(0,0,w,h,1)
  if visor_h<55 or w<420 then
    if ui.page~=1 then ui.page=1 end
    gfx.setfont(1,"Segoe UI",14);gfx.set(.77,.95,.84,1);gfx.x,gfx.y=12,14;gfx.drawstr(lang=="es" and "Amplia la ventana para editar." or "Enlarge the window to edit.")
    if live_preview_dirty and live_preview then write_live_preview_points() end
    last_cap=cap;gfx.update();r.defer(loop);return
  end
  gfx.set(.65,.91,.76,1);gfx.setfont(1,"Segoe UI",math.max(12,math.floor(18*sc)),string.byte("b"));gfx.x,gfx.y=pad,top_y;gfx.drawstr("B A L A N C E")
  local bw = gfx.measurestr("B A L A N C E")
  local lang_w=math.floor(60*sc);local man_w=math.floor(72*sc);local fdr_w=math.floor(94*sc)
  local lang_x=w-pad-lang_w;local man_x=lang_x-gap_v-man_w;local fdr_x=man_x-gap_v-fdr_w
  gfx.set(.65,.91,.76,0.85);gfx.setfont(1,"Segoe UI",math.max(10,math.floor(12*sc)))
  local brand_x = pad + bw + math.floor(10*sc)
  if brand_x + gfx.measurestr("| ParanoidAudio") < fdr_x - gap_v then
    gfx.x, gfx.y = brand_x, top_y + math.floor(5*sc)
    gfx.drawstr("| ParanoidAudio")
  end
  local lang_w=math.floor(60*sc);local man_w=math.floor(72*sc);local fdr_w=math.floor(94*sc)
  local lang_x=w-pad-lang_w;local man_x=lang_x-gap_v-man_w;local fdr_x=man_x-gap_v-fdr_w
  if draw_button(fdr_x,top_y,fdr_w,top_h,T(show_fader_curve and "fader_on_s" or "fader_off_s"),{.15,.30,.25},{.2,.40,.32},btn_clicked,f_top_btn) then show_fader_curve=not show_fader_curve end
  if draw_button(man_x,top_y,man_w,top_h,T("manual_btn"),{.16,.28,.23},{.23,.38,.30},btn_clicked,f_top_btn) then open_manual_window() end
  draw_lang_toggle(lang_x,top_y,lang_w,top_h,btn_clicked,f_top_btn)
  local py=top_y+top_h+gap_v;local nav=math.floor(32*sc);local infoW=math.floor(content_w*.30)
  local preset_title=selected_preset>0 and (presets[selected_preset][lang] or presets[selected_preset].es) or T("preset_custom")
  if draw_button(pad,py,nav,preset_h,"<",{.16,.28,.23},{.23,.38,.30},btn_clicked,f_btn) then apply_preset((selected_preset-2)%#presets+1) end
  if draw_button(pad+nav+4,py,content_w-infoW-nav*2-12,preset_h,T("preset_label")..": "..preset_title.."  v",{.15,.30,.25},{.20,.40,.32},btn_clicked,f_btn) then gfx.x,gfx.y=pad+nav,py+preset_h;show_preset_menu() end
  if draw_button(w-pad-infoW-nav-4,py,nav,preset_h,">",{.16,.28,.23},{.23,.38,.30},btn_clicked,f_btn) then apply_preset(selected_preset%#presets+1) end
  gfx.setfont(1,"Segoe UI",f_top_btn);gfx.set(.68,.89,.77,1);gfx.x,gfx.y=w-pad-infoW+4,py+6;gfx.drawstr(confirm_mode and (lang=="es" and "ESCUCHA TEMPORAL" or "LIVE PREVIEW") or (lang=="es" and "ANALISIS / EDICION" or "ANALYSIS / EDIT"))
  local gx=pad+math.floor(34*sc);local gw=w-gx-pad-((show_fader_curve or confirm_mode) and math.floor(36*sc) or 0)
  draw_visor(gx,visor_y,gw,visor_h,sc,mouse_down,mouse_held,right_down)
  draw_legend(gx,visor_y+visor_h+math.floor(5*sc),w-gx-pad,sc)
  local tabW=(content_w-gap_v*2)/3
  local tabs=lang=="es" and {"NIVELACION","PROTECCION","TODOS"} or {"LEVELING","PROTECTION","ALL"}
  for i,n in ipairs(tabs) do if draw_button(pad+(i-1)*(tabW+gap_v),tab_y,tabW,tab_h,n,ui.page==i and {.20,.42,.31} or {.14,.24,.20},{.25,.46,.35},btn_clicked,f_btn) then ui.page=i end end
  local colW=(content_w-(cols-1)*gap_v*2)/cols
  for j,idx in ipairs(ids) do local ci=(j-1)%cols;local ri=math.floor((j-1)/cols);draw_slider(idx,sliders[idx],pad+ci*(colW+gap_v*2),sliders_y+ri*row_h,colW,sc,mouse_down,mouse_held) end
  local yy=sliders_y+rows*row_h
  if ui.page==2 then
    local modes=lang=="es" and {"Ambos","Solo reducir","Solo subir*"} or {"Both","Cut only","Lift only*"}
    local half=(content_w-gap_v)/2
    if draw_button(pad,yy,half,math.floor(28*sc),(lang=="es" and "Direccion: " or "Direction: ")..modes[ui.direction+1],{.15,.30,.25},{.20,.40,.32},btn_clicked,f_btn) then ui.direction=(ui.direction+1)%3;selected_preset=0;recompute_preview() end
    if draw_button(pad+half+gap_v,yy,half,math.floor(28*sc),(lang=="es" and "Suavizado: " or "Smoothing: ")..ui.smoothing.."%",{.15,.30,.25},{.20,.40,.32},btn_clicked,f_btn) then
      gfx.x,gfx.y=pad+half+gap_v,yy+math.floor(28*sc);local choice=gfx.showmenu("0%|25%|50% (original)|75%|100%")
      if choice>0 then ui.smoothing=(choice-1)*25;selected_preset=0;recompute_preview() end
    end
    yy=yy+row_h
  end
  local half=(content_w-gap_v)/2
  if draw_button(pad,yy,half,math.floor(29*sc),T(params.use_prefx and "dest_pre_2c" or "dest_post_2c"),{.15,.26,.21},{.22,.37,.30},btn_clicked,f_btn) then
    local was=live_preview~=nil;if was then cancel_live_preview() end;params.use_prefx=not params.use_prefx;if was and cache.env_pts then enter_confirm_preview() end
  end
  if draw_button(pad+half+gap_v,yy,half,math.floor(29*sc),lang=="es" and "Restaurar curva auto" or "Reset auto curve",{.26,.27,.16},{.34,.36,.21},btn_clicked,f_btn) then recompute_preview(true);set_status("st_reset_auto","preview") end
  local two_cols=cols==2
  -- Botones de acción (Normales vs Modo Confirmación y Edición Manual)
  local btn_gap = math.floor(10 * sc)

  if confirm_mode then
    local pt_n = cache.env_pts and #cache.env_pts or 0
    if manual_edited then
      local c_w   = (content_w - btn_gap * 2) * 0.24
      local rst_w = (content_w - btn_gap * 2) * 0.28
      local ok_w  = content_w - btn_gap * 2 - c_w - rst_w

      if draw_button(pad, act_y, c_w, act_h, T("cancel_short"),
         {0.34, 0.22, 0.24}, {0.46, 0.26, 0.28}, btn_clicked, f_btn) then
        cancel_live_preview()
        recompute_preview()
        set_status("st_cancelled", false)
      end

      if draw_button(pad + c_w + btn_gap, act_y, rst_w, act_h, T("reset_auto"),
         {0.34, 0.29, 0.17}, {0.46, 0.39, 0.22}, btn_clicked, f_btn, {1.00, 0.86, 0.34, 0.75}) then
        recompute_preview(true)
        set_status("st_reset_auto", "preview")
      end

      if draw_button(pad + c_w + rst_w + btn_gap * 2, act_y, ok_w, act_h,
         string.format(T("confirm_write"), pt_n),
         {0.14, 0.56, 0.42}, {0.18, 0.68, 0.50}, btn_clicked, f_btn, {0.35, 0.95, 0.72, 0.9}) then
        apply_normalization()
      end
    else
      local c_btn_w = (content_w - btn_gap) * 0.42
      local ok_btn_w = content_w - btn_gap - c_btn_w

      if draw_button(pad, act_y, c_btn_w, act_h, T("cancel_prev"),
         {0.34, 0.22, 0.24}, {0.46, 0.26, 0.28}, btn_clicked, f_btn) then
        cancel_live_preview()
        set_status("st_cancelled", false)
      end

      if draw_button(pad + c_btn_w + btn_gap, act_y, ok_btn_w, act_h,
         string.format(T("confirm_write"), pt_n),
         {0.14, 0.56, 0.42}, {0.18, 0.68, 0.50}, btn_clicked, f_btn, {0.35, 0.95, 0.72, 0.9}) then
        apply_normalization()
      end
    end
  else
    local btn_w = (content_w - btn_gap * 2) / 3
    if draw_button(pad, act_y, btn_w, act_h, T("analyze"), {0.25, 0.28, 0.34}, {0.32, 0.36, 0.44}, btn_clicked, f_btn) then
      refresh_analysis(true)
    end
    if draw_button(pad + btn_w + btn_gap, act_y, btn_w, act_h, T("auto_rms"), {0.22, 0.34, 0.46}, {0.28, 0.43, 0.58}, btn_clicked, f_btn) then
      auto_detect_target()
    end
    if draw_button(pad + (btn_w + btn_gap) * 2, act_y, btn_w, act_h, T("apply"), {0.18, 0.54, 0.36}, {0.22, 0.64, 0.43}, btn_clicked, f_btn) then
      enter_confirm_preview()
    end
  end

  -- Barra de estado
  local status_y = act_y + act_h + gap_v
  gfx.setfont(1, "Segoe UI", math.max(11, math.floor(12.5 * sc)))
  gfx.set(status_col[1], status_col[2], status_col[3], 1)
  gfx.x, gfx.y = pad, status_y
  local msg=ui.lastError~="" and ui.lastError or get_status_text()
  local limit=w-2*pad;local first,rest="",""
  for word in msg:gmatch("%S+") do
    local candidate=first=="" and word or first.." "..word
    if rest=="" and gfx.measurestr(candidate)<=limit then first=candidate else rest=rest=="" and word or rest.." "..word end
  end
  gfx.drawstr(first)
  if rest~="" then gfx.x,gfx.y=pad,status_y+math.floor(14*sc);while #rest>1 and gfx.measurestr(rest)>limit do rest=rest:sub(1,-2) end;gfx.drawstr(rest) elseif ui.hint and ui.lastError=="" then gfx.x,gfx.y=pad,status_y+math.floor(14*sc);gfx.set(.65,.83,.72,1);gfx.drawstr(ui.hint) end

  if live_preview and live_preview_dirty and not write_live_preview_points() then set_status("st_err_env","err") end
  gfx.mouse_wheel = 0
  last_cap = cap
  gfx.update()
  r.defer(loop)
end

load_window_state()
if last_win.x and last_win.y then
  gfx.init(T("title"), last_win.w, last_win.h, last_win.dock, last_win.x, last_win.y)
else
  gfx.init(T("title"), last_win.w, last_win.h, last_win.dock)
end
r.atexit(function()
  cancel_live_preview()
  save_window_state()
end)

refresh_analysis(false)
ui.project=r.EnumProjects(-1,"");last_seen_track=r.GetSelectedTrack(0,0);last_seen_start,last_seen_end=r.GetSet_LoopTimeRange(false,false,0,0,false)
loop()