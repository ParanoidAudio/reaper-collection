-- @description PULSE | Auto-Nivelador de Regiones Master (LUFS Dry Run + Visor Interactivo + Preview A/B + ES/EN + Manual)
-- @version 1.1
-- Creado por Julio Guzman
-- Requisitos: REAPER 6.30+ (sin SWS ni ReaImGui).
-- Mide regiones mediante Dry Run Render nativo (sin exportar archivos).
-- Nunca modifica la pista Master hasta que confirmas; Vista Previa A/B totalmente reversible.

local r = reaper

local EXT_SECTION = "PulseMasterLeveler"
local MANUAL_VERSION = "1.1"
local DEFAULT_ACTION_ID = "42441"

local lang = r.GetExtState(EXT_SECTION, "lang")
if lang ~= "es" and lang ~= "en" then lang = "es" end

local action_id = r.GetExtState(EXT_SECTION, "action_id")
if not action_id or action_id == "" then action_id = DEFAULT_ACTION_ID end

-- === DICCIONARIO BILINGÜE (ES / EN) ===
local I18N = {
  es = {
    subtitle         = "MASTER REGION LEVELER  |  v1.1 | ParanoidAudio",
    badge_orig       = "A | ORIGINAL",
    badge_prev       = "B | PREVIEW",
    badge_edit       = "B | EDITADO",
    badge_scan       = "MIDIENDO...",
    curve_on         = "Curva: ON",
    curve_off        = "Curva: OFF",
    manual_btn       = "? Manual",
    preset_lbl       = "Preset",
    preset_custom    = "Personalizado",
    tab_1            = "1  NIVELACIÓN",
    tab_2            = "2  REGIONES",
    tab_3            = "3  AVANZADO",
    btn_analyze      = "Analizar",
    btn_rescan       = "Actualizar regiones",
    btn_auto_lufs    = "Auto LUFS",
    btn_reset_auto   = "Restaurar auto",
    btn_preview      = "Vista previa A/B",
    btn_ab_to_a      = "A / B  (Ver Orig)",
    btn_ab_to_b      = "A / B  (Ver Prev)",
    btn_listen       = "Escuchar",
    btn_cancel       = "Cancelar",
    btn_cancel_scan  = "Cancelar escaneo",
    btn_apply        = "Aplicar",
    btn_confirm      = "Confirmar (%d reg)",
    btn_prev_reg     = "Anterior",
    btn_next_reg     = "Siguiente",
    btn_all          = "Todas",
    btn_none         = "Ninguna",
    btn_reg_tgt      = "Obj. región",
    btn_reg_rst      = "Reset región",
    btn_report_con   = "Informe en consola",
    btn_report_txt   = "Guardar informe .txt",
    btn_action_id    = "ID Dry Run: %s",
    dest_pre         = "Destino: Volume (Pre-FX)",
    dest_post        = "Destino: Volume (Post-FX)",
    dir_0            = "Dirección: Ambos",
    dir_1            = "Dirección: Solo bajar",
    dir_2            = "Dirección: Solo subir",
    shape_0          = "Curva: Lineal",
    shape_2          = "Curva: Suave (S)",
    shape_1          = "Curva: Cuadrada",
    rmode_1          = "Rampa: Dentro de región",
    rmode_2          = "Rampa: Centrada en borde",
    rmode_3          = "Rampa: Fuera de región",
    prot_on          = "Prot. pico: ON",
    prot_off         = "Prot. pico: OFF",
    anchor_on        = "Anclar 0 dB: ON",
    anchor_off       = "Anclar 0 dB: OFF",
    autoplay_on      = "Auto-escucha: ON",
    autoplay_off     = "Auto-escucha: OFF",
    sl_target        = "Objetivo global (LUFS / RMS)",
    sl_strength      = "Intensidad",
    sl_max_gain      = "Límite de cambio (+/-)",
    sl_ramp          = "Rampa de transición",
    sl_peak_ceil     = "Techo de picos (dBTP / Peak)",
    sl_silence       = "Umbral de silencio",
    sl_gap           = "Separación para ancla 0 dB",
    lbl_target       = "Obj. %s",
    lbl_peak         = "Techo %s dB",
    lbl_silence      = "Silencio %s",
    leg_meas         = "Medido",
    leg_res          = "Resultante",
    leg_peak_lim     = "Limit. pico (%d)",
    leg_curve        = "Envolvente (dB)",
    leg_edited       = "Editadas (%d)",
    leg_overlap      = "Solapadas (%d)",
    empty_no_reg     = "No hay regiones en el proyecto. Crea regiones (Intro, Verso, Coro...) y pulsa Actualizar.",
    empty_unscanned  = "Pulsa 'Analizar' para medir LUFS / Picos en %d regiones (sin exportar archivos).",
    hdr_col_name     = "#  Región / Tiempo",
    hdr_col_meas     = "Medido",
    hdr_col_tgt      = "Objetivo",
    hdr_col_gain     = "Ajuste",
    hdr_col_pk       = "Pico post",
    st_init          = "Listo: %d regiones detectadas. Pulsa Analizar para medir con Dry Run Render.",
    st_no_regions    = "Crea regiones en el proyecto y pulsa Actualizar regiones.",
    st_regions_upd   = "Lista actualizada: %d regiones (%d activas).",
    st_regions_chg   = "Las regiones del proyecto cambiaron: pulsa Analizar o Actualizar regiones.",
    st_scanning      = "Midiendo %d/%d: %s ...",
    st_scan_done     = "Análisis completo: %d regiones (%s) | Ajuste %+.1f a %+.1f dB%s",
    st_scan_cancel   = "Escaneo cancelado. Envolvente Master intacta.",
    st_scan_err      = "Error en escaneo: %s",
    st_no_stats      = "Dry Run Render (%s) no devolvió LUFS ni RMS. Revisa Preferencias > Rendering.",
    st_auto_lufs     = "Objetivo auto (ponderado por duración): %.1f %s",
    st_preset        = "Preset '%s' cargado. Ajustes manuales en dorado conservados.",
    st_reset_auto    = "Todos los ajustes manuales restaurados al cálculo automático.",
    st_reg_reset     = "Región '%s' restaurada al cálculo automático.",
    st_reg_tgt_set   = "Objetivo individual para '%s': %.1f (deja vacío para usar global/nombre).",
    st_reg_tgt_clr   = "Objetivo manual borrado en '%s'.",
    st_prev_a        = "A | Original (envolvente previa sin cambios). Pulsa A/B para escuchar ajuste.",
    st_prev_b        = "B | Vista previa activa (%d regiones, %d bloques). Escucha y confirma o cancela.",
    st_prev_edit     = "B | Editado manualmente (%d reg modificadas). Ctrl+Z deshace | Confirmar aplica.",
    st_cancelled     = "Vista previa cancelada. Envolvente Master restaurada al estado original.",
    st_applied       = "Confirmado: %d regiones niveladas (%s). Ctrl+Z en REAPER deshace.",
    st_undo_local    = "Último cambio manual deshecho (Ctrl+Z).",
    st_err_rec       = "Detén la grabación antes de medir o aplicar.",
    st_err_auto      = "Pon la pista Master en Read o Trim/Read (y desactiva el override global).",
    st_err_ai        = "La envolvente Master contiene Automation Items; consolídalos antes.",
    st_err_ext       = "La envolvente Master cambió fuera del script. Cancela para restaurar o revisar.",
    st_err_env       = "No se pudo activar la envolvente de volumen del Master.",
    st_err_need_scan = "Primero pulsa Analizar para medir las regiones.",
    st_err_no_active = "Activa al menos una región válida antes de continuar.",
    st_err_val       = "Valor no válido. Introduce un número (acepta punto o coma).",
    st_report_ok     = "Informe enviado a la consola de REAPER.",
    st_report_saved  = "Informe guardado: %s",
    st_report_err    = "No se pudo guardar el informe: %s",
    st_err_manual    = "Abriendo manual integrado (no se pudo crear ventana externa).",
    st_overlap_warn  = " | ! %d solapadas",
    st_window_small  = "Amplía la ventana para mostrar los controles.",
    st_metric_note   = "Métrica: %s  |  Ajuste: %+.1f a %+.1f dB  |  Limit. pico: %d  |  Editadas: %d",
    st_metric_unscan = "Sin medición aún  |  Etiquetas [valor] en el nombre de región se respetan automáticamente.",
    tag_bypass       = "OMITIDA",
    tag_silent       = "SILENCIO",
    tag_unscan       = "SIN MEDIR",
    tag_overlap      = "SOLAPADA",
    tag_manual       = "MANUAL",
    tag_peak_lim     = "PICO LIM.",
    tag_max_lim      = "LÍM. ±MÁX",
    tag_auto         = "AUTO",
    src_global       = "Global",
    src_name         = "[Nombre]",
    src_ui           = "Manual",
    insp_hdr         = "#%d %s  [%.2fs – %.2fs | %.1fs]  —  %s",
    insp_body_un     = "Sin medir todavía. Pulsa Analizar para obtener LUFS / Picos.",
    insp_body        = "Medido: %.1f %s -> %.1f  |  Obj: %.1f (%s)  |  Ajuste: %+.2f dB",
    insp_peak        = "Pico %s: %.1f -> %.1f dB%s",
    insp_hint_drag   = "Arrastra el punto para ajustar | Shift: fino 0.05 | Clic der.: reset auto | Doble clic: Play",
    hint_target      = "Nivel de sonoridad objetivo global (se ignora si la región tiene [valor] u objetivo manual).",
    hint_strength    = "0% sin cambios; 100% iguala exactamente al objetivo dentro de los límites.",
    hint_max_gain    = "Límite máximo de subida o bajada en dB por región.",
    hint_ramp        = "Duración de la transición entre secciones o hacia 0 dB.",
    hint_peak_ceil   = "Evita subir una región si el True Peak (o Peak) estimado cruza este techo.",
    hint_silence     = "Regiones por debajo de este nivel se consideran silencio (0.0 dB).",
    hint_gap         = "Si dos regiones están separadas más que este tiempo, vuelve a 0 dB entre ellas.",
    hint_dest        = "Pre-FX actúa antes de limitadores/compresores del Master; Post-FX mueve el fader Master.",
    hint_dir         = "Ambos corrige hacia arriba y abajo; Solo bajar nunca amplifica; Solo subir nunca atenúa.",
    hint_shape       = "Forma de la transición de envolvente en REAPER (Suave = Slow start/end).",
    hint_rmode       = "Centrada en el borde: mitad fuera y mitad dentro de cada límite de región.",
    hint_anchor      = "Inserta anclas en 0 dB fuera de los bloques activos y en huecos mayores que la separación.",
    hint_action_id   = "ID de acción REAPER para Dry Run Render en selección temporal (por defecto 42441).",
    dlg_ext_title    = "PULSE | Cambio externo detectado",
    dlg_ext_msg      = "La envolvente Master cambió mientras la vista previa estaba activa.\n¿Restaurar la copia original? Esto puede revertir cambios externos en esa envolvente.",
    dlg_val_cap      = "Valor (%g a %g%s):",
    dlg_reg_tgt_t    = "Objetivo individual para región",
    dlg_reg_tgt_c    = "Objetivo -48 a 0 (vacío = global/nombre):",
    dlg_act_t        = "ID de acción Dry Run Render",
    dlg_act_c        = "Action ID (defecto 42441):",
    dlg_rep_t        = "Guardar informe de sonoridad (.txt)",
    footer_man       = "Rueda: scroll  •  Esc: volver",
    back_btn         = "Volver",
    up_btn           = "Subir",
    down_btn         = "Bajar",
    man_title        = "MANUAL RÁPIDO  |  PULSE Master Region Leveler v1.1 | ParanoidAudio",
    dlg_ovr_title    = "PULSE | Automatización existente",
    dlg_ovr_msg      = "La envolvente Master seleccionada ya contiene puntos dentro del rango de regiones activas.\nLa vista previa los sustituirá temporalmente (se restauran al Cancelar). ¿Continuar?",
    st_need_rescan_m = "Cambiaste el destino (Pre/Post-FX): conviene re-analizar si ya había automatización en esa envolvente.",
    undo_commit      = "PULSE: Auto-nivelar regiones Master (%s)",
    undo_cancel_sfx  = " (cancelado)"
  },
  en = {
    subtitle         = "MASTER REGION LEVELER  |  v1.1 | ParanoidAudio",
    badge_orig       = "A | ORIGINAL",
    badge_prev       = "B | PREVIEW",
    badge_edit       = "B | EDITED",
    badge_scan       = "MEASURING...",
    curve_on         = "Curve: ON",
    curve_off        = "Curve: OFF",
    manual_btn       = "? Manual",
    preset_lbl       = "Preset",
    preset_custom    = "Custom",
    tab_1            = "1  LEVELING",
    tab_2            = "2  REGIONS",
    tab_3            = "3  ADVANCED",
    btn_analyze      = "Analyze",
    btn_rescan       = "Refresh regions",
    btn_auto_lufs    = "Auto LUFS",
    btn_reset_auto   = "Reset auto",
    btn_preview      = "A/B Preview",
    btn_ab_to_a      = "A / B  (Hear Orig)",
    btn_ab_to_b      = "A / B  (Hear Prev)",
    btn_listen       = "Listen",
    btn_cancel       = "Cancel",
    btn_cancel_scan  = "Cancel scan",
    btn_apply        = "Apply",
    btn_confirm      = "Confirm (%d reg)",
    btn_prev_reg     = "Prev",
    btn_next_reg     = "Next",
    btn_all          = "All",
    btn_none         = "None",
    btn_reg_tgt      = "Reg target",
    btn_reg_rst      = "Reset reg",
    btn_report_con   = "Console report",
    btn_report_txt   = "Save .txt report",
    btn_action_id    = "Dry Run ID: %s",
    dest_pre         = "Target: Volume (Pre-FX)",
    dest_post        = "Target: Volume (Post-FX)",
    dir_0            = "Direction: Both",
    dir_1            = "Direction: Cut only",
    dir_2            = "Direction: Lift only",
    shape_0          = "Shape: Linear",
    shape_2          = "Shape: Smooth (S)",
    shape_1          = "Shape: Square",
    rmode_1          = "Ramp: Inside region",
    rmode_2          = "Ramp: Centered on edge",
    rmode_3          = "Ramp: Outside region",
    prot_on          = "Peak prot.: ON",
    prot_off         = "Peak prot.: OFF",
    anchor_on        = "0 dB anchor: ON",
    anchor_off       = "0 dB anchor: OFF",
    autoplay_on      = "Auto-listen: ON",
    autoplay_off     = "Auto-listen: OFF",
    sl_target        = "Global Target (LUFS / RMS)",
    sl_strength      = "Strength",
    sl_max_gain      = "Max Change (+/-)",
    sl_ramp          = "Transition Ramp",
    sl_peak_ceil     = "Peak Ceiling (dBTP / Peak)",
    sl_silence       = "Silence Threshold",
    sl_gap           = "Min gap for 0 dB anchor",
    lbl_target       = "Tgt %s",
    lbl_peak         = "Ceil %s dB",
    lbl_silence      = "Silence %s",
    leg_meas         = "Measured",
    leg_res          = "Resulting",
    leg_peak_lim     = "Peak lim. (%d)",
    leg_curve        = "Envelope (dB)",
    leg_edited       = "Edited (%d)",
    leg_overlap      = "Overlap (%d)",
    empty_no_reg     = "No regions found. Create project regions (Intro, Verse, Chorus...) and click Refresh.",
    empty_unscanned  = "Click 'Analyze' to measure LUFS / Peaks across %d regions (no files exported).",
    hdr_col_name     = "#  Region / Time",
    hdr_col_meas     = "Measured",
    hdr_col_tgt      = "Target",
    hdr_col_gain     = "Gain",
    hdr_col_pk       = "Post peak",
    st_init          = "Ready: %d regions detected. Click Analyze to run Dry Run measurement.",
    st_no_regions    = "Create project regions and click Refresh regions.",
    st_regions_upd   = "List refreshed: %d regions (%d enabled).",
    st_regions_chg   = "Project regions changed: click Analyze or Refresh regions.",
    st_scanning      = "Measuring %d/%d: %s ...",
    st_scan_done     = "Scan complete: %d regions (%s) | Gain %+.1f to %+.1f dB%s",
    st_scan_cancel   = "Scan cancelled. Master envelope untouched.",
    st_scan_err      = "Scan error: %s",
    st_no_stats      = "Dry Run Render (%s) returned no LUFS or RMS. Check Preferences > Rendering.",
    st_auto_lufs     = "Auto target (duration-weighted): %.1f %s",
    st_preset        = "Preset '%s' loaded. Gold manual overrides preserved.",
    st_reset_auto    = "All manual overrides restored to automatic calculation.",
    st_reg_reset     = "Region '%s' restored to automatic calculation.",
    st_reg_tgt_set   = "Custom target for '%s': %.1f (empty reverts to global/name).",
    st_reg_tgt_clr   = "Manual target cleared for '%s'.",
    st_prev_a        = "A | Original (prior envelope untouched). Click A/B to audition leveling.",
    st_prev_b        = "B | Preview active (%d regions, %d clusters). Listen then confirm or cancel.",
    st_prev_edit     = "B | Manually edited (%d modified). Ctrl+Z undo | Confirm commits.",
    st_cancelled     = "Preview cancelled. Master envelope restored to original state.",
    st_applied       = "Committed: %d regions leveled (%s). Ctrl+Z in REAPER undoes.",
    st_undo_local    = "Last manual edit undone (Ctrl+Z).",
    st_err_rec       = "Stop recording before measuring or applying.",
    st_err_auto      = "Set Master track to Read or Trim/Read (and clear global override).",
    st_err_ai        = "Master envelope contains Automation Items; consolidate them first.",
    st_err_ext       = "Master envelope changed externally. Cancel to restore or inspect.",
    st_err_env       = "Could not activate the Master volume envelope.",
    st_err_need_scan = "Click Analyze first to measure project regions.",
    st_err_no_active = "Enable at least one valid region first.",
    st_err_val       = "Invalid number (dot or comma accepted).",
    st_report_ok     = "Report printed to REAPER console.",
    st_report_saved  = "Report saved: %s",
    st_report_err    = "Could not save report: %s",
    st_err_manual    = "Opened built-in manual (external window could not be written).",
    st_overlap_warn  = " | ! %d overlapping",
    st_window_small  = "Enlarge the window to display controls.",
    st_metric_note   = "Metric: %s  |  Gain: %+.1f to %+.1f dB  |  Peak lim.: %d  |  Edited: %d",
    st_metric_unscan = "Not measured yet  |  [value] tags inside region names are parsed automatically.",
    tag_bypass       = "BYPASSED",
    tag_silent       = "SILENT",
    tag_unscan       = "UNSCANNED",
    tag_overlap      = "OVERLAP",
    tag_manual       = "MANUAL",
    tag_peak_lim     = "PEAK LIM.",
    tag_max_lim      = "MAX ±LIM",
    tag_auto         = "AUTO",
    src_global       = "Global",
    src_name         = "[Name]",
    src_ui           = "Manual",
    insp_hdr         = "#%d %s  [%.2fs – %.2fs | %.1fs]  —  %s",
    insp_body_un     = "Not measured yet. Click Analyze to measure LUFS / Peaks.",
    insp_body        = "Measured: %.1f %s -> %.1f  |  Tgt: %.1f (%s)  |  Gain: %+.2f dB",
    insp_peak        = "Peak %s: %.1f -> %.1f dB%s",
    insp_hint_drag   = "Drag node to adjust | Shift: fine 0.05 | Right-click: reset auto | Dbl-click: Play",
    hint_target      = "Global target loudness (overridden by [value] tag or per-region target).",
    hint_strength    = "0% no change; 100% matches target exactly within gain/peak limits.",
    hint_max_gain    = "Maximum boost or cut allowed per region (dB).",
    hint_ramp        = "Transition ramp duration between regions or returning to 0 dB.",
    hint_peak_ceil   = "Caps upward gain if projected True Peak (or Peak) exceeds this ceiling.",
    hint_silence     = "Regions quieter than this level are treated as silence (0.0 dB).",
    hint_gap         = "Gaps wider than this duration return to 0 dB anchor points.",
    hint_dest        = "Pre-FX acts before Master FX/limiters; Post-FX rides the main Master fader.",
    hint_dir         = "Both boosts & cuts; Cut only never boosts; Lift only never cuts.",
    hint_shape       = "REAPER envelope transition shape (Smooth = Slow start/end).",
    hint_rmode       = "Centered on boundary: half outside and half inside each region edge.",
    hint_anchor      = "Adds 0 dB anchor points outside active clusters and across wide gaps.",
    hint_action_id   = "REAPER Action ID for Dry Run Render on time selection (default 42441).",
    dlg_ext_title    = "PULSE | External change detected",
    dlg_ext_msg      = "The Master envelope changed while preview was active.\nRestore original snapshot? This can revert external edits on that envelope.",
    dlg_val_cap      = "Value (%g to %g%s):",
    dlg_reg_tgt_t    = "Per-region custom target",
    dlg_reg_tgt_c    = "Target -48 to 0 (empty = global/name):",
    dlg_act_t        = "Dry Run Render Action ID",
    dlg_act_c        = "Action ID (default 42441):",
    dlg_rep_t        = "Save loudness report (.txt)",
    footer_man       = "Wheel: scroll  •  Esc: back",
    back_btn         = "Back",
    up_btn           = "Up",
    down_btn         = "Down",
    man_title        = "QUICK MANUAL  |  PULSE Master Region Leveler v1.1 | ParanoidAudio",
    dlg_ovr_title    = "PULSE | Existing automation",
    dlg_ovr_msg      = "The target Master envelope already has points inside the active region ranges.\nPreview temporarily replaces them (restored on Cancel). Continue?",
    st_need_rescan_m = "Target (Pre/Post-FX) changed: consider re-analyzing if that envelope has automation.",
    undo_commit      = "PULSE: Auto-level Master regions (%s)",
    undo_cancel_sfx  = " (cancelled)"
  }
}

local function T(key)
  local tbl = I18N[lang] or I18N.es
  return tbl[key] or I18N.es[key] or key
end

-- === PARÁMETROS Y PRESETS ===
local params = {
  target_db     = -14.0,
  strength      = 70,
  max_gain      = 4.0,
  ramp_sec      = 0.5,
  peak_ceil     = -1.0,
  silence_db    = -65.0,
  gap_sec       = 0.05,
  use_prefx     = true,
  protect_peaks = true,
  direction     = 0,     -- 0: ambos, 1: solo bajar, 2: solo subir
  env_shape     = 2,     -- 0: lineal, 2: suave (slow start/end), 1: cuadrada
  ramp_mode     = 2,     -- 1: dentro, 2: centrada en borde, 3: fuera
  anchor_edges  = true,
  show_curve    = true,
  auto_play     = false
}

local presets = {
  { es="Streaming / Pop-Rock",          en="Streaming / Pop-Rock",          target_db=-14.0, strength=70,  max_gain=4.0,  ramp_sec=0.5, use_prefx=true,  peak_ceil=-1.0, direction=0, env_shape=2 },
  { es="Mastering balanceado",          en="Balanced mastering",            target_db=-14.0, strength=50,  max_gain=3.0,  ramp_sec=0.8, use_prefx=true,  peak_ceil=-1.0, direction=0, env_shape=2 },
  { es="Álbum / Dinámica natural",      en="Album / Natural dynamics",      target_db=-16.0, strength=35,  max_gain=2.5,  ramp_sec=1.2, use_prefx=true,  peak_ceil=-1.0, direction=0, env_shape=2 },
  { es="Rock / Indie / Shoegaze",       en="Rock / Indie / Shoegaze",       target_db=-13.0, strength=55,  max_gain=3.5,  ramp_sec=0.7, use_prefx=true,  peak_ceil=-1.0, direction=0, env_shape=2 },
  { es="Acústico / Balada / Folk",      en="Acoustic / Ballad / Folk",      target_db=-16.5, strength=45,  max_gain=3.5,  ramp_sec=1.5, use_prefx=true,  peak_ceil=-1.5, direction=0, env_shape=2 },
  { es="Electrónica / Club",            en="Electronic / Club",             target_db=-11.0, strength=75,  max_gain=4.0,  ramp_sec=0.4, use_prefx=true,  peak_ceil=-0.5, direction=0, env_shape=0 },
  { es="Podcast / Voz Master",          en="Podcast / Voice Master",        target_db=-16.0, strength=85,  max_gain=6.0,  ramp_sec=0.4, use_prefx=false, peak_ceil=-1.0, direction=0, env_shape=2 },
  { es="YouTube / Video",               en="YouTube / Video",               target_db=-14.0, strength=80,  max_gain=5.0,  ramp_sec=0.5, use_prefx=true,  peak_ceil=-1.0, direction=0, env_shape=2 },
  { es="Broadcast / EBU R128",          en="Broadcast / EBU R128",          target_db=-23.0, strength=80,  max_gain=8.0,  ramp_sec=1.0, use_prefx=false, peak_ceil=-1.0, direction=0, env_shape=2 },
  { es="Solo bajar excesos (Cut Only)", en="Cut excesses only",             target_db=-14.0, strength=85,  max_gain=6.0,  ramp_sec=0.5, use_prefx=true,  peak_ceil=-1.0, direction=1, env_shape=2 },
  { es="Solo subir suaves (Lift Only)", en="Lift quiet sections only",      target_db=-16.0, strength=60,  max_gain=4.0,  ramp_sec=0.8, use_prefx=true,  peak_ceil=-1.0, direction=2, env_shape=2 },
  { es="Igualar exacto (Ref A/B)",      en="Exact match (A/B Ref)",         target_db=-14.0, strength=100, max_gain=10.0, ramp_sec=0.3, use_prefx=true,  peak_ceil=-1.0, direction=0, env_shape=0 }
}

local selected_preset = tonumber(r.GetExtState(EXT_SECTION, "last_preset")) or 1
if selected_preset < 0 or selected_preset > #presets then selected_preset = 1 end

-- === PALETA DE COLORES (Ámbar / Pizarra de Mastering) ===
local C = {
  bg       = {0.075, 0.075, 0.088},
  visor_bg = {0.058, 0.060, 0.072},
  panel    = {0.125, 0.122, 0.148},
  panel_hi = {0.175, 0.170, 0.210},
  line     = {0.250, 0.245, 0.295},
  text     = {0.945, 0.935, 0.965},
  muted    = {0.660, 0.650, 0.715},
  accent   = {0.960, 0.720, 0.300},
  accent_d = {0.340, 0.255, 0.120},
  cyan     = {0.300, 0.880, 0.980},
  edited   = {1.000, 0.880, 0.340},
  green    = {0.240, 0.680, 0.480},
  green_hi = {0.310, 0.790, 0.560},
  red      = {0.780, 0.290, 0.340},
  red_hi   = {0.900, 0.360, 0.400},
  purple   = {0.690, 0.510, 0.920},
  bar_meas = {0.230, 0.460, 0.680},
  bar_off  = {0.200, 0.200, 0.235},
  bar_res  = {0.300, 0.920, 0.560}
}

-- === ESTADO GENERAL ===
local proj = r.EnumProjects(-1, "")
local regions = {}         -- lista de regiones del proyecto
local clusters = {}        -- grupos contiguos y puntos exactos a escribir
local region_sig = ""      -- firma de regiones para detectar cambios externos
local chosen = 0           -- región seleccionada (1..#regions)
local scroll = 0           -- scroll de tabla de regiones
local ui = {
  page = 1,
  hint = nil,
  manual_overlay = false,
  manual_scroll = 0,
  last_region_poll = 0,
  regions_stale = false,
  replace_approved = false,
  pending_manual_reopen = nil,
  last_error = ""
}
local status_text = ""
local status_col = C.muted
local undo_stack = {}

-- Estado de escaneo no bloqueante (Dry Run Render por región)
local scan = nil
-- Estado de vista previa reversible A/B (SIN dejar Undo_BeginBlock abierto)
local preview_tx = nil
local preview_dirty = false
local preview_last_write = 0

-- Interacción UI
local active_slider = nil
local active_line = nil
local active_node = nil
local node_drag_moved = false
local node_pushed_undo = false
local drag_g_range = nil
local last_cap = 0
local last_lbl_click_t, last_lbl_click_k = 0, nil
local last_badge_click_t, last_badge_click_k = 0, nil
local last_reg_click_t, last_reg_click_i = 0, 0
local last_win = { dock = 0, x = nil, y = nil, w = 980, h = 720 }
local last_win_save_t, last_win_str = 0, nil

-- === UTILIDADES GENERALES ===
local floor, ceil, abs, max, min = math.floor, math.ceil, math.abs, math.max, math.min

local function clamp(v, a, b)
  if v < a then return a end
  if v > b then return b end
  return v
end

local function set_status(key, col, ...)
  local fmt = T(key)
  local args = {...}
  if #args > 0 then
    local ok, s = pcall(string.format, fmt, table.unpack(args))
    status_text = ok and s or fmt
  else
    status_text = fmt
  end
  status_col = col or C.muted
end

local function same_project()
  return r.EnumProjects(-1, "") == proj
end

local function format_num(val, step)
  local rounded = floor(val * 100 + 0.5) / 100
  if abs(rounded) < 1e-4 then rounded = 0 end
  if step and step < 0.25 then
    return string.format("%.1f", rounded)
  elseif abs(rounded - floor(rounded + 0.5)) < 1e-4 then
    return (step and step < 1) and string.format("%.1f", rounded) or string.format("%d", floor(rounded + 0.5))
  elseif abs(rounded * 10 - floor(rounded * 10 + 0.5)) < 1e-3 then
    return string.format("%.1f", rounded)
  else
    return string.format("%.2f", rounded)
  end
end

local function canonical_chunk(s)
  if not s then return nil end
  local out = s:gsub("\r", "")
  out = out:gsub("\n%s*SEL%s+[^\n]*", "")
  out = out:gsub("\n%s*LANEHEIGHT%s+[^\n]*", "")
  return out
end

local function db_to_env_val(env, db_val)
  local linear = 10 ^ (db_val / 20.0)
  local mode = r.GetEnvelopeScalingMode(env)
  return r.ScaleToEnvelopeMode(mode, linear)
end

local function get_master_track()
  if not same_project() then return nil end
  local m = r.GetMasterTrack(proj)
  if m and r.ValidatePtr2(proj, m, "MediaTrack*") then return m end
  return nil
end

local function get_master_vol_env_existing(master, use_prefx)
  if not master then return nil end
  local chunk_name = use_prefx and "<VOLENV" or "<VOLENV2"
  return r.GetTrackEnvelopeByChunkName(master, chunk_name)
end

local function activate_env_chunk(chunk)
  if not chunk then return nil, false end
  local changed = false
  local out_lines = {}
  local has_trailing_nl = (chunk:sub(-1) == "\n")
  for line in (has_trailing_nl and chunk or (chunk .. "\n")):gmatch("(.-)\n") do
    local cr = ""
    if line:sub(-1) == "\r" then
      cr = "\r"
      line = line:sub(1, -2)
    end
    if line == "ACT 0" or line:match("^ACT%s+0%s") then
      line = line:gsub("^(ACT%s+)0", "%11")
      changed = true
    elseif line == "VIS 0" or line:match("^VIS%s+0%s") then
      line = line:gsub("^(VIS%s+)0", "%11")
      changed = true
    end
    out_lines[#out_lines + 1] = line .. cr
  end
  local result = table.concat(out_lines, "\n")
  if has_trailing_nl then result = result .. "\n" end
  return result, changed
end

local function remove_env_block(track_chunk, env_tag)
  if not track_chunk or not env_tag then return track_chunk, false end
  local out_lines = {}
  local skipping = false
  local depth = 0
  local removed = false
  local has_trailing_nl = (track_chunk:sub(-1) == "\n")
  for line in (has_trailing_nl and track_chunk or (track_chunk .. "\n")):gmatch("(.-)\n") do
    local stripped = line:match("^%s*(.-)%s*$")
    if not skipping then
      local tag = stripped:match("^(<[%w_]+)")
      if tag == env_tag then
        local rest = stripped:sub(#tag + 1)
        if rest == "" or rest:sub(1, 1):match("%s") then
          skipping = true
          depth = 1
          removed = true
        else
          out_lines[#out_lines + 1] = line
        end
      else
        out_lines[#out_lines + 1] = line
      end
    else
      if stripped:sub(1, 1) == "<" then
        depth = depth + 1
      elseif stripped == ">" then
        depth = depth - 1
        if depth == 0 then
          skipping = false
        end
      end
    end
  end
  local result = table.concat(out_lines, "\n")
  if has_trailing_nl then result = result .. "\n" end
  return result, removed
end

local function ensure_master_vol_env(master, use_prefx)
  local existing = get_master_vol_env_existing(master, use_prefx)
  if existing then
    local ok, chunk = r.GetEnvelopeStateChunk(existing, "", false)
    if ok and chunk then
      local updated, changed = activate_env_chunk(chunk)
      if changed then
        r.SetEnvelopeStateChunk(existing, updated, false)
      end
    end
    return existing
  end

  local vis = r.GetMasterTrackVisibility()
  if (vis & 1) == 0 then
    r.SetMasterTrackVisibility(vis | 1)
  end

  local master_was_sel = r.IsTrackSelected(master)
  local sel_tracks = {}
  for i = 0, r.CountSelectedTracks(proj) - 1 do
    sel_tracks[#sel_tracks + 1] = r.GetSelectedTrack(proj, i)
  end

  r.SetOnlyTrackSelected(master)
  r.Main_OnCommand(use_prefx and 40408 or 40406, 0)
  r.Main_OnCommand(40297, 0)
  if master_was_sel and r.ValidatePtr2(proj, master, "MediaTrack*") then
    r.SetTrackSelected(master, true)
  end
  for _, tr in ipairs(sel_tracks) do
    if r.ValidatePtr2(proj, tr, "MediaTrack*") then
      r.SetTrackSelected(tr, true)
    end
  end

  local env = get_master_vol_env_existing(master, use_prefx)
  if env then
    local ok, chunk = r.GetEnvelopeStateChunk(env, "", false)
    if ok and chunk then
      local updated, changed = activate_env_chunk(chunk)
      if changed then
        r.SetEnvelopeStateChunk(env, updated, false)
      end
    end
  end
  return env
end

local function check_master_guards(master, use_prefx, check_ai)
  if not same_project() then return false, "st_err_ext" end
  if not master or not r.ValidatePtr2(proj, master, "MediaTrack*") then return false, "st_err_env" end
  if (r.GetPlayStateEx(proj) & 4) ~= 0 then return false, "st_err_rec" end
  local am = r.GetMediaTrackInfo_Value(master, "I_AUTOMODE")
  local g_ovr = r.GetGlobalAutomationOverride and r.GetGlobalAutomationOverride() or -1
  if am >= 2 or g_ovr >= 2 then return false, "st_err_auto" end
  if check_ai then
    local env = get_master_vol_env_existing(master, use_prefx)
    if env and r.CountAutomationItems(env) > 0 then return false, "st_err_ai" end
  end
  return true, nil
end

-- === PARSEO DE REGIONES Y [OBJETIVO] EN NOMBRE ===
local function parse_custom_target(region_name)
  if not region_name then return nil end
  local raw = region_name:match("%[%s*([%+%-]?%d+[%.%,]?%d*)%s*[lLuUfFsSdDbB]*%s*%]")
  if not raw then return nil end
  local num = tonumber((raw:gsub(",", ".")))
  if num and num >= -48 and num <= 0 then return num end
  return nil
end

local function read_project_regions()
  local list = {}
  local sig_parts = {}
  if not same_project() then return list, "" end
  local _, num_markers, num_regions = r.CountProjectMarkers(proj)
  local total = num_markers + num_regions
  for i = 0, total - 1 do
    local retval, isrgn, pos, rgnend, name, idx = r.EnumProjectMarkers3(proj, i)
    if retval > 0 and isrgn and rgnend > pos then
      local clean_name = (name and name ~= "") and name or ("Region " .. idx)
      list[#list + 1] = {
        idx = idx,
        name = clean_name,
        start = pos,
        finish = rgnend,
        dur = rgnend - pos,
        on = true,
        name_target = parse_custom_target(clean_name),
        ui_target = nil,
        measured = nil,
        metric = nil,
        lufs_i = nil,
        rms_i = nil,
        lra = nil,
        peak = nil,
        true_peak = nil,
        silent = false,
        overlap = false,
        manual_gain = nil,
        gain_db = 0.0,
        auto_gain = 0.0,
        target_used = params.target_db,
        target_src = "global",
        peak_limited = false,
        max_limited = false,
        res_loud = nil,
        res_peak = nil
      }
    end
  end
  table.sort(list, function(a, b)
    if abs(a.start - b.start) > 1e-6 then return a.start < b.start end
    return a.finish < b.finish
  end)
  for i, rg in ipairs(list) do
    sig_parts[i] = string.format("%d:%.3f:%.3f:%s", rg.idx, rg.start, rg.finish, rg.name)
  end
  return list, table.concat(sig_parts, "|")
end

local function detect_overlaps()
  for _, rg in ipairs(regions) do rg.overlap = false end
  local active = {}
  for i, rg in ipairs(regions) do
    if rg.on then active[#active + 1] = i end
  end
  for k = 2, #active do
    local prev = regions[active[k - 1]]
    local cur  = regions[active[k]]
    if cur.start < prev.finish - 0.005 then
      prev.overlap = true
      cur.overlap = true
    end
  end
end

-- === CÁLCULO DE GANANCIAS Y CLUSTERS DE ENVOLVENTE ===
local function get_region_target(rg)
  if rg.ui_target ~= nil then return rg.ui_target, "ui" end
  if rg.name_target ~= nil then return rg.name_target, "name" end
  return params.target_db, "global"
end

local function ref_peak_of(rg)
  if rg.true_peak ~= nil then return rg.true_peak, "TP" end
  if rg.peak ~= nil then return rg.peak, "PK" end
  return nil, nil
end

local function append_pt(pts, t, db_val)
  t = max(0.0, t)
  local prev = pts[#pts]
  if prev then
    if t < prev.t + 0.001 then
      t = prev.t + 0.001
    end
    if abs(t - prev.t) < 0.0015 and abs(db_val - prev.db) < 0.001 then
      return
    end
  end
  pts[#pts + 1] = { t = t, db = db_val }
end

local function recompute_gains()
  detect_overlaps()
  local factor = params.strength / 100.0
  local min_g, max_g = 0.0, 0.0
  local has_measured = false
  local peak_lim_cnt, edited_cnt, overlap_cnt, active_cnt = 0, 0, 0, 0
  local active_regs = {}

  for _, rg in ipairs(regions) do
    local tgt, src = get_region_target(rg)
    rg.target_used = tgt
    rg.target_src = src
    rg.peak_limited = false
    rg.max_limited = false
    rg.silent = false
    if rg.overlap then overlap_cnt = overlap_cnt + 1 end

    if rg.measured == nil then
      rg.auto_gain = 0.0
      rg.gain_db = rg.manual_gain or 0.0
      rg.res_loud = nil
      rg.res_peak = nil
      if rg.manual_gain ~= nil then edited_cnt = edited_cnt + 1 end
    else
      has_measured = true
      if rg.measured <= params.silence_db then
        rg.silent = true
        rg.auto_gain = 0.0
      else
        local raw = (tgt - rg.measured) * factor
        if params.direction == 1 then raw = min(0.0, raw)
        elseif params.direction == 2 then raw = max(0.0, raw) end
        local clamped_g = clamp(raw, -params.max_gain, params.max_gain)
        if abs(clamped_g - raw) > 0.02 then rg.max_limited = true end
        local rp = ref_peak_of(rg)
        if params.protect_peaks and rp and clamped_g > 0.0 then
          local cap_g = max(0.0, params.peak_ceil - rp)
          if clamped_g > cap_g + 0.001 then
            clamped_g = cap_g
            rg.peak_limited = true
          end
        end
        rg.auto_gain = clamped_g
      end

      if rg.manual_gain ~= nil then
        rg.gain_db = rg.manual_gain
        edited_cnt = edited_cnt + 1
        local rp = ref_peak_of(rg)
        if rp and (rp + rg.gain_db > params.peak_ceil + 0.05) then
          rg.peak_limited = true
        end
      else
        rg.gain_db = rg.auto_gain
      end

      rg.res_loud = rg.measured + rg.gain_db
      local rp = ref_peak_of(rg)
      rg.res_peak = rp and (rp + rg.gain_db) or nil
      if rg.on and rg.peak_limited then peak_lim_cnt = peak_lim_cnt + 1 end
    end

    if rg.on then
      active_cnt = active_cnt + 1
      active_regs[#active_regs + 1] = rg
      if active_cnt == 1 then
        min_g, max_g = rg.gain_db, rg.gain_db
      else
        if rg.gain_db < min_g then min_g = rg.gain_db end
        if rg.gain_db > max_g then max_g = rg.gain_db end
      end
    end
  end

  -- Construir clusters contiguos de regiones activas (respetando huecos y regiones omitidas)
  clusters = {}
  local ramp = max(0.0, params.ramp_sec)
  local gap_lim = params.gap_sec
  local mode = params.ramp_mode

  local i = 1
  while i <= #active_regs do
    local grp = { active_regs[i] }
    local j = i + 1
    while j <= #active_regs do
      local prev = grp[#grp]
      local cur = active_regs[j]
      local gap = cur.start - prev.finish
      if gap <= gap_lim + 1e-4 then
        grp[#grp + 1] = cur
        j = j + 1
      else
        break
      end
    end

    local pts = {}
    local c_t0, c_t1
    local first_r, last_r = grp[1], grp[#grp]
    local prev_cluster = clusters[#clusters]
    local left_bound = prev_cluster and (prev_cluster.t1 + 0.005) or 0.0
    local next_first = active_regs[j]
    local grp_max_end = grp[1].finish
    for _, rg_g in ipairs(grp) do
      if rg_g.finish > grp_max_end then grp_max_end = rg_g.finish end
    end
    local right_bound = next_first and ((grp_max_end + next_first.start) * 0.5 - 0.005) or math.huge

    -- Resolver regiones anidadas sin desplazar puntos fuera de sus límites temporales
    local max_end_so_far = -math.huge
    local cluster_regs = {}
    for _, rg in ipairs(grp) do
      if rg.finish > max_end_so_far + 0.004 then
        cluster_regs[#cluster_regs + 1] = rg
        max_end_so_far = rg.finish
      end
    end

    for k, rg in ipairs(cluster_regs) do
      local dur = max(0.01, rg.finish - rg.start)
      local g = rg.gain_db
      local is_first = (k == 1)
      local is_last = (k == #cluster_regs)
      local prev_r = (not is_first) and cluster_regs[k - 1] or nil
      local next_r = (not is_last) and cluster_regs[k + 1] or nil

      if mode == 2 then
        -- Centrada en el borde
        local hr_in = min(ramp * 0.5, dur * 0.25)
        local hr_out = min(ramp * 0.5, dur * 0.25)
        if prev_r and rg.start < prev_r.finish then
          local ov = prev_r.finish - rg.start
          hr_in = min(hr_in, max(0.002, (dur - ov) * 0.25))
        end
        if is_first then
          local anchor = max(left_bound, rg.start - hr_in)
          if params.anchor_edges then
            append_pt(pts, anchor, 0.0)
          end
          c_t0 = anchor
        end
        local p1 = rg.start + hr_in
        local p2 = rg.finish - hr_out
        local prev_t = pts[#pts] and pts[#pts].t or nil
        if prev_r and prev_t and p1 <= prev_t + 0.002 then
          p1 = prev_t + 0.002
        end
        if p1 <= p2 then
          append_pt(pts, p1, g)
          append_pt(pts, p2, g)
        elseif p1 < rg.finish - 0.001 then
          local mid = min(rg.finish - 0.001, p1)
          append_pt(pts, mid, g)
          p2 = mid
        else
          p2 = prev_t or rg.finish
        end
        if is_last then
          local anchor = min(right_bound, rg.finish + hr_out)
          if anchor < p2 + 0.001 then anchor = p2 + 0.001 end
          if params.anchor_edges then
            append_pt(pts, anchor, 0.0)
          end
          c_t1 = anchor
        end
      elseif mode == 1 then
        -- Dentro de la región
        local ri = min(ramp, dur * 0.45)
        if is_first then
          if params.anchor_edges then
            append_pt(pts, max(left_bound, rg.start), 0.0)
          end
          c_t0 = max(left_bound, rg.start)
        end
        local p1 = rg.start + ri
        local p2 = rg.finish - ri
        local prev_t = pts[#pts] and pts[#pts].t or nil
        if prev_t and p1 <= prev_t + 0.002 then p1 = prev_t + 0.002 end
        if p1 < p2 then
          append_pt(pts, p1, g)
          append_pt(pts, p2, g)
        elseif p1 < rg.finish - 0.001 then
          append_pt(pts, p1, g)
          p2 = p1
        else
          p2 = prev_t or rg.finish
        end
        if is_last then
          local a_end = max(p2 + 0.001, rg.finish)
          if params.anchor_edges then
            append_pt(pts, a_end, 0.0)
          end
          c_t1 = a_end
        end
      else
        -- Fuera de la región (meseta completa dentro de [start, finish])
        local left_gap = prev_r and max(0.0, rg.start - prev_r.finish) or max(0.0, rg.start - left_bound)
        local right_gap = next_r and max(0.0, next_r.start - rg.finish) or max(0.0, right_bound - rg.finish)
        if is_first then
          local ri = min(ramp, left_gap)
          local anchor = max(left_bound, rg.start - max(0.002, ri))
          if params.anchor_edges then
            append_pt(pts, anchor, 0.0)
          end
          c_t0 = anchor
        end
        local p1 = rg.start
        local p2 = rg.finish
        local prev_t = pts[#pts] and pts[#pts].t or nil
        if prev_t and p1 <= prev_t + 0.002 then p1 = prev_t + 0.002 end
        if p1 <= p2 then
          append_pt(pts, p1, g)
          append_pt(pts, p2, g)
        else
          p2 = prev_t or rg.finish
        end
        if is_last then
          local ro = min(ramp, right_gap)
          local anchor = min(right_bound, max(p2 + 0.002, rg.finish + ro))
          if params.anchor_edges then
            append_pt(pts, anchor, 0.0)
          end
          c_t1 = anchor
        end
      end
    end

    if #pts > 0 then
      clusters[#clusters + 1] = {
        t0 = max(0.0, c_t0 or pts[1].t),
        t1 = max((c_t0 or pts[1].t) + 0.002, c_t1 or pts[#pts].t),
        pts = pts,
        regs = grp
      }
    end
    i = j
  end

  if preview_tx and preview_tx.active then
    preview_dirty = true
  end

  return {
    has_measured = has_measured,
    min_g = min_g,
    max_g = max_g,
    peak_lim_cnt = peak_lim_cnt,
    edited_cnt = edited_cnt,
    overlap_cnt = overlap_cnt,
    active_cnt = active_cnt
  }
end

local cached_stats = {
  has_measured = false,
  min_g = 0, max_g = 0,
  peak_lim_cnt = 0, edited_cnt = 0, overlap_cnt = 0, active_cnt = 0
}

local function refresh_calc()
  cached_stats = recompute_gains()
end

-- === HISTORIAL LOCAL DE DESHACER (Ctrl+Z) ===
local function clone_overrides()
  local snap = {}
  for i, rg in ipairs(regions) do
    snap[i] = {
      idx = rg.idx,
      on = rg.on,
      manual_gain = rg.manual_gain,
      ui_target = rg.ui_target
    }
  end
  return snap
end

local function push_undo()
  undo_stack[#undo_stack + 1] = clone_overrides()
  if #undo_stack > 35 then table.remove(undo_stack, 1) end
end

local function pop_undo()
  if #undo_stack == 0 then return false end
  local snap = table.remove(undo_stack)
  local by_idx = {}
  for _, rg in ipairs(regions) do
    by_idx[rg.idx] = rg
  end
  for _, s in ipairs(snap) do
    local rg = by_idx[s.idx]
    if rg then
      rg.on = s.on
      rg.manual_gain = s.manual_gain
      rg.ui_target = s.ui_target
    end
  end
  refresh_calc()
  set_status("st_undo_local", C.edited)
  return true
end

local function refresh_regions_list(preserve_data)
  local old_map = {}
  if preserve_data then
    for _, rg in ipairs(regions) do
      local key = rg.idx .. "|" .. string.format("%.2f:%.2f", rg.start, rg.finish)
      old_map[key] = rg
      old_map["id:" .. rg.idx] = old_map["id:" .. rg.idx] or rg
    end
  end

  local fresh, sig = read_project_regions()
  if preserve_data then
    for _, rg in ipairs(fresh) do
      local key = rg.idx .. "|" .. string.format("%.2f:%.2f", rg.start, rg.finish)
      local prev = old_map[key]
      if prev then
        rg.on = prev.on
        rg.ui_target = prev.ui_target
        rg.manual_gain = prev.manual_gain
        rg.measured = prev.measured
        rg.metric = prev.metric
        rg.lufs_i = prev.lufs_i
        rg.rms_i = prev.rms_i
        rg.lra = prev.lra
        rg.peak = prev.peak
        rg.true_peak = prev.true_peak
      else
        local by_id = old_map["id:" .. rg.idx]
        if by_id then
          rg.on = by_id.on
          rg.ui_target = by_id.ui_target
        end
      end
    end
  end

  regions = fresh
  region_sig = sig
  ui.regions_stale = false
  if #regions == 0 then
    chosen = 0
    scroll = 0
  else
    chosen = clamp(chosen > 0 and chosen or 1, 1, #regions)
  end
  refresh_calc()
end

-- === SNAPSHOT Y ESCRITURA SEGURA DE ENVOLVENTE ===
local function capture_master_snapshot(master, use_prefx)
  local env = get_master_vol_env_existing(master, use_prefx)
  local snap = {
    proj = proj,
    master = master,
    use_prefx = use_prefx,
    env_tag = use_prefx and "<VOLENV" or "<VOLENV2",
    had_env = (env ~= nil),
    env = env,
    orig_env_chunk = nil,
    created_empty_chunk = nil,
    expected_chunk = nil
  }
  if env then
    local ok, ch = r.GetEnvelopeStateChunk(env, "", false)
    if not ok then return nil end
    snap.orig_env_chunk = ch
  end
  return snap
end

local function read_snap_current(snap)
  if not snap or not same_project() then return nil end
  if not r.ValidatePtr2(proj, snap.master, "MediaTrack*") then return nil end
  local env = snap.env
  if not env or not r.ValidatePtr2(proj, env, "TrackEnvelope*") then
    env = get_master_vol_env_existing(snap.master, snap.use_prefx)
  end
  if not env then
    return snap.had_env and nil or ""
  end
  local ok, ch = r.GetEnvelopeStateChunk(env, "", false)
  return ok and ch or nil
end

local function restore_snapshot(snap, force)
  if not snap or not same_project() then return false end
  if not r.ValidatePtr2(proj, snap.master, "MediaTrack*") then return false end

  if not force and snap.expected_chunk then
    local cur = read_snap_current(snap)
    if cur == nil or canonical_chunk(cur) ~= canonical_chunk(snap.expected_chunk) then
      set_status("st_err_ext", C.red_hi)
      return false
    end
  end

  r.PreventUIRefresh(1)
  local ok = false
  if snap.had_env and snap.orig_env_chunk then
    local env = snap.env
    if not env or not r.ValidatePtr2(proj, env, "TrackEnvelope*") then
      env = get_master_vol_env_existing(snap.master, snap.use_prefx)
    end
    if env then
      ok = r.SetEnvelopeStateChunk(env, snap.orig_env_chunk, false)
    end
  else
    -- Elimina únicamente el bloque <VOLENV / <VOLENV2 creado en vista previa, preservando fader, mute y FX
    local cur_env = get_master_vol_env_existing(snap.master, snap.use_prefx)
    if not cur_env then
      ok = true
    else
      local gok, tr_ch = r.GetTrackStateChunk(snap.master, "", false)
      if gok and tr_ch then
        local cleaned, removed = remove_env_block(tr_ch, snap.env_tag)
        if removed then
          ok = r.SetTrackStateChunk(snap.master, cleaned, false)
        else
          ok = true
        end
      end
    end
    snap.env = nil
    snap.created_empty_chunk = nil
  end
  r.PreventUIRefresh(-1)
  r.UpdateArrange()
  return ok
end

local function write_clusters_to_env(env)
  local shape = params.env_shape
  for _, cl in ipairs(clusters) do
    local t0 = max(0.0, cl.t0 - 0.002)
    local t1 = cl.t1 + 0.002
    r.DeleteEnvelopePointRange(env, t0, t1)
    for _, pt in ipairs(cl.pts) do
      local val = db_to_env_val(env, pt.db)
      local ok = r.InsertEnvelopePoint(env, pt.t, val, shape, 0, false, true)
      if not ok then return false end
    end
  end
  r.Envelope_SortPoints(env)
  return true
end

local function has_existing_points_in_clusters(env)
  if not env or r.CountEnvelopePoints(env) == 0 then return false end
  local cnt = r.CountEnvelopePoints(env)
  for p = 0, cnt - 1 do
    local ok, t = r.GetEnvelopePoint(env, p)
    if ok then
      for _, cl in ipairs(clusters) do
        if t >= cl.t0 - 0.002 and t <= cl.t1 + 0.002 then
          return true
        end
      end
    end
  end
  return false
end

local function exit_preview(force_prompt)
  if not preview_tx then return true end
  local tx = preview_tx
  if tx.active then
    local ok = restore_snapshot(tx, false)
    if not ok and force_prompt then
      if r.MB(T("dlg_ext_msg"), T("dlg_ext_title"), 4) ~= 6 then
        return false
      end
      restore_snapshot(tx, true)
    elseif not ok then
      return false
    end
  end
  preview_tx = nil
  preview_dirty = false
  return true
end

local function apply_preview_points()
  if not preview_tx then return false end
  local tx = preview_tx
  local ok_g, err_k = check_master_guards(tx.master, tx.use_prefx, true)
  if not ok_g then
    set_status(err_k, C.red_hi)
    return false
  end

  if tx.active and tx.expected_chunk then
    local cur = read_snap_current(tx)
    if not cur or canonical_chunk(cur) ~= canonical_chunk(tx.expected_chunk) then
      set_status("st_err_ext", C.red_hi)
      preview_dirty = false
      return false
    end
  end

  -- Re-establece primero la copia original para que cambiar checkboxes/clusters nunca deje rastros
  r.PreventUIRefresh(1)
  local ok = pcall(function()
    local env
    if tx.had_env and tx.orig_env_chunk then
      env = get_master_vol_env_existing(tx.master, tx.use_prefx)
      assert(env, "env missing")
      assert(r.SetEnvelopeStateChunk(env, tx.orig_env_chunk, false), "restore failed")
      env = ensure_master_vol_env(tx.master, tx.use_prefx)
    else
      env = get_master_vol_env_existing(tx.master, tx.use_prefx)
      if env and tx.created_empty_chunk then
        assert(r.SetEnvelopeStateChunk(env, tx.created_empty_chunk, false), "reset env failed")
      else
        env = ensure_master_vol_env(tx.master, tx.use_prefx)
        assert(env, "create env failed")
        local cok, empty_ch = r.GetEnvelopeStateChunk(env, "", false)
        assert(cok and empty_ch, "read empty env failed")
        tx.created_empty_chunk = empty_ch
      end
    end
    assert(env, "create env failed")
    tx.env = env
    assert(write_clusters_to_env(env), "write failed")
  end)
  r.PreventUIRefresh(-1)
  r.UpdateArrange()

  if not ok then
    restore_snapshot(tx, true)
    tx.active = false
    tx.expected_chunk = nil
    preview_dirty = false
    set_status("st_err_env", C.red_hi)
    return false
  end

  tx.active = true
  tx.expected_chunk = read_snap_current(tx)
  preview_dirty = false
  preview_last_write = r.time_precise()
  if cached_stats.edited_cnt > 0 then
    set_status("st_prev_edit", C.edited, cached_stats.edited_cnt)
  else
    set_status("st_prev_b", C.cyan, cached_stats.active_cnt, #clusters)
  end
  return true
end

local function enter_preview()
  if scan then return false end
  if not cached_stats.has_measured then
    set_status("st_err_need_scan", C.red_hi)
    return false
  end
  if #clusters == 0 then
    set_status("st_err_no_active", C.red_hi)
    return false
  end
  local master = get_master_track()
  local ok_g, err_k = check_master_guards(master, params.use_prefx, true)
  if not ok_g then
    set_status(err_k, C.red_hi)
    return false
  end

  if not preview_tx then
    local existing = get_master_vol_env_existing(master, params.use_prefx)
    if existing and has_existing_points_in_clusters(existing) and not ui.replace_approved then
      if r.MB(T("dlg_ovr_msg"), T("dlg_ovr_title"), 4) ~= 6 then return false end
      ui.replace_approved = true
    end
    local snap = capture_master_snapshot(master, params.use_prefx)
    if not snap then
      set_status("st_err_env", C.red_hi)
      return false
    end
    preview_tx = snap
  end
  return apply_preview_points()
end

local function toggle_ab()
  if scan then return end
  if not preview_tx then
    enter_preview()
    return
  end
  if preview_tx.active then
    if restore_snapshot(preview_tx, false) then
      preview_tx.active = false
      preview_tx.expected_chunk = nil
      preview_dirty = false
      set_status("st_prev_a", C.accent)
    end
  else
    apply_preview_points()
  end
end

local function commit_changes()
  if scan then return end
  if not cached_stats.has_measured then
    set_status("st_err_need_scan", C.red_hi)
    return
  end
  if #clusters == 0 then
    set_status("st_err_no_active", C.red_hi)
    return
  end
  local master = get_master_track()
  local ok_g, err_k = check_master_guards(master, params.use_prefx, true)
  if not ok_g then
    set_status(err_k, C.red_hi)
    return
  end

  -- Restaurar el estado original antes del bloque de Undo para que Ctrl+Z sea exacto
  if preview_tx then
    if not exit_preview(true) then return end
  else
    local existing = get_master_vol_env_existing(master, params.use_prefx)
    if existing and has_existing_points_in_clusters(existing) and not ui.replace_approved then
      if r.MB(T("dlg_ovr_msg"), T("dlg_ovr_title"), 4) ~= 6 then return end
    end
  end

  r.Undo_BeginBlock2(proj)
  r.PreventUIRefresh(1)
  local ok = pcall(function()
    local env = ensure_master_vol_env(master, params.use_prefx)
    assert(env, "env missing")
    assert(write_clusters_to_env(env), "write failed")
  end)
  r.PreventUIRefresh(-1)
  r.UpdateArrange()
  local lbl = string.format(T("undo_commit"), params.use_prefx and "Pre-FX" or "Post-FX")
  r.Undo_EndBlock2(proj, ok and lbl or (lbl .. T("undo_cancel_sfx")), -1)

  if not ok then
    set_status("st_err_env", C.red_hi)
    return
  end
  ui.replace_approved = false
  set_status("st_applied", C.green_hi, cached_stats.active_cnt, params.use_prefx and "Pre-FX" or "Post-FX")
end

-- === ESCANEO NO BLOQUEANTE (Dry Run Render por región) ===
local function parse_stat(stats, key)
  if not stats or stats == "" then return nil end
  local s = ";" .. stats:gsub("[%s,]+", ";")
  local raw = s:match(";" .. key .. ":([%+%-]?[%w%.]+)")
  if not raw then return nil end
  local low = raw:lower()
  if low:find("nan") or low:find("inf") then return -120.0 end
  local val = tonumber(raw)
  if not val or val ~= val then return nil end
  return val
end

local function finish_scan(cancelled, err_msg)
  if not scan then return end
  local s = scan
  scan = nil
  if s.snap and s.flattened then
    restore_snapshot(s.snap, true)
  end
  if s.orig_ts_start and s.orig_ts_end and same_project() then
    r.GetSet_LoopTimeRange2(proj, true, false, s.orig_ts_start, s.orig_ts_end, false)
  end
  if err_msg then
    ui.last_error = err_msg
    set_status("st_scan_err", C.red_hi, err_msg)
    return
  end
  if cancelled then
    set_status("st_scan_cancel", C.accent)
    return
  end
  refresh_calc()
  local metric_lbl = "LUFS-I"
  for _, rg in ipairs(regions) do
    if rg.metric then metric_lbl = rg.metric; break end
  end
  local ov_txt = cached_stats.overlap_cnt > 0 and string.format(T("st_overlap_warn"), cached_stats.overlap_cnt) or ""
  set_status("st_scan_done", C.green_hi, s.measured_cnt, metric_lbl, cached_stats.min_g, cached_stats.max_g, ov_txt)
end

local function start_scan()
  if scan then return end
  if preview_tx then
    if not exit_preview(true) then return end
  end
  refresh_regions_list(true)
  if #regions == 0 then
    set_status("st_no_regions", C.accent)
    return
  end
  local master = get_master_track()
  local ok_g, err_k = check_master_guards(master, params.use_prefx, true)
  if not ok_g then
    set_status(err_k, C.red_hi)
    return
  end

  local targets = {}
  for i, rg in ipairs(regions) do
    if rg.on then targets[#targets + 1] = i end
  end
  if #targets == 0 then
    set_status("st_err_no_active", C.red_hi)
    return
  end

  local orig_ts_start, orig_ts_end = r.GetSet_LoopTimeRange2(proj, false, false, 0, 0, false)
  local existing_env = get_master_vol_env_existing(master, params.use_prefx)
  local snap = nil
  local flattened = false

  if existing_env and r.CountEnvelopePoints(existing_env) > 0 then
    snap = capture_master_snapshot(master, params.use_prefx)
    if not snap then
      set_status("st_err_env", C.red_hi)
      return
    end
    local pad_r = max(0.05, params.ramp_sec)
    local spans = {}
    for _, idx in ipairs(targets) do
      local rg = regions[idx]
      local s0 = max(0, rg.start - pad_r)
      local s1 = rg.finish + pad_r
      local prev = spans[#spans]
      if prev and s0 <= prev.t1 + 0.05 then
        if s1 > prev.t1 then prev.t1 = s1 end
      else
        spans[#spans + 1] = { t0 = s0, t1 = s1 }
      end
    end
    r.PreventUIRefresh(1)
    local zero_val = db_to_env_val(existing_env, 0.0)
    for _, sp in ipairs(spans) do
      r.DeleteEnvelopePointRange(existing_env, max(0, sp.t0 - 0.01), sp.t1 + 0.01)
      r.InsertEnvelopePoint(existing_env, sp.t0, zero_val, 0, 0, false, true)
      r.InsertEnvelopePoint(existing_env, sp.t1, zero_val, 0, 0, false, true)
    end
    r.Envelope_SortPoints(existing_env)
    r.PreventUIRefresh(-1)
    flattened = true
  end

  scan = {
    targets = targets,
    pos = 1,
    measured_cnt = 0,
    orig_ts_start = orig_ts_start,
    orig_ts_end = orig_ts_end,
    snap = snap,
    flattened = flattened,
    action_id = action_id
  }
  ui.last_error = ""
  local first_rg = regions[targets[1]]
  set_status("st_scanning", C.accent, 1, #targets, first_rg.name)
end

local function step_scan()
  if not scan then return end
  if not same_project() or (r.GetPlayStateEx(proj) & 4) ~= 0 then
    finish_scan(true, nil)
    return
  end
  local s = scan
  if s.pos > #s.targets then
    finish_scan(false, nil)
    return
  end
  local rg_idx = s.targets[s.pos]
  local rg = regions[rg_idx]
  if not rg then
    s.pos = s.pos + 1
    return
  end

  r.GetSet_LoopTimeRange2(proj, true, false, rg.start, rg.finish, false)
  local ok, stats = r.GetSetProjectInfo_String(proj, "RENDER_STATS", s.action_id, false)
  if not ok or not stats or stats == "" then
    finish_scan(false, string.format(T("st_no_stats"), s.action_id))
    return
  end

  local lufs = parse_stat(stats, "LUFSI")
  local rms  = parse_stat(stats, "RMSI")
  local lra  = parse_stat(stats, "LRA")
  local tp   = parse_stat(stats, "TRUEPEAK")
  local pk   = parse_stat(stats, "PEAK") or parse_stat(stats, "MAXPEAK")

  local val = lufs or rms
  if not val then
    finish_scan(false, string.format(T("st_no_stats"), s.action_id))
    return
  end

  rg.lufs_i = lufs
  rg.rms_i = rms
  rg.lra = lra
  rg.true_peak = tp
  rg.peak = pk
  rg.measured = val
  rg.metric = lufs and "LUFS" or "RMS"
  s.measured_cnt = s.measured_cnt + 1
  s.pos = s.pos + 1

  if s.pos <= #s.targets then
    local nxt = regions[s.targets[s.pos]]
    set_status("st_scanning", C.accent, s.pos, #s.targets, nxt and nxt.name or "")
  else
    finish_scan(false, nil)
  end
end

-- === UTILIDADES DE ACCIÓN ===
local function auto_detect_target()
  if not cached_stats.has_measured then
    set_status("st_err_need_scan", C.red_hi)
    return
  end
  local num, den = 0.0, 0.0
  local metric_lbl = "LUFS"
  for _, rg in ipairs(regions) do
    if rg.on and rg.measured and rg.measured > params.silence_db then
      local lin_w = 10 ^ (rg.measured / 10.0)
      num = num + lin_w * rg.dur
      den = den + rg.dur
      metric_lbl = rg.metric or metric_lbl
    end
  end
  if den <= 0 then
    set_status("st_err_no_active", C.red_hi)
    return
  end
  local avg = 10.0 * math.log(num / den, 10)
  params.target_db = clamp(floor(avg * 2 + 0.5) / 2, -30, -6)
  selected_preset = 0
  refresh_calc()
  set_status("st_auto_lufs", C.green_hi, params.target_db, metric_lbl)
end

local function reset_all_manual()
  local had_any = false
  for _, rg in ipairs(regions) do
    if rg.manual_gain ~= nil or rg.ui_target ~= nil then had_any = true end
  end
  if had_any then push_undo() end
  for _, rg in ipairs(regions) do
    rg.manual_gain = nil
    rg.ui_target = nil
  end
  refresh_calc()
  set_status("st_reset_auto", C.cyan)
end

local function apply_preset(idx, silent)
  local p = presets[idx]
  if not p then return end
  local switching_dest = (params.use_prefx ~= p.use_prefx)
  if not silent and switching_dest and preview_tx then
    if not exit_preview(true) then return end
  end
  params.target_db = p.target_db
  params.strength = p.strength
  params.max_gain = p.max_gain
  params.ramp_sec = p.ramp_sec
  params.use_prefx = p.use_prefx
  params.peak_ceil = p.peak_ceil
  params.direction = p.direction
  params.env_shape = p.env_shape
  selected_preset = idx
  if silent then return end
  r.SetExtState(EXT_SECTION, "last_preset", tostring(idx), true)
  refresh_calc()
  if switching_dest then
    set_status("st_need_rescan_m", C.accent)
    return
  end
  set_status("st_preset", C.accent, p[lang] or p.es)
end

local function listen_region(idx, toggle_play)
  local rg = regions[idx]
  if not rg or not same_project() then return end
  if toggle_play and (r.GetPlayStateEx(proj) & 1) == 1 then
    r.OnStopButtonEx(proj)
    return
  end
  r.SetEditCurPos2(proj, rg.start, true, true)
  r.OnPlayButtonEx(proj)
end

local function choose_region(idx, seek, maybe_play)
  if #regions == 0 then chosen = 0; return end
  chosen = clamp(idx, 1, #regions)
  if seek and same_project() then
    r.SetEditCurPos2(proj, regions[chosen].start, true, true)
    if maybe_play then
      if (r.GetPlayStateEx(proj) & 1) == 0 then
        r.OnPlayButtonEx(proj)
      end
    end
  end
end

local function build_report_text()
  local es = (lang == "es")
  local lines = {}
  lines[#lines + 1] = "=== PULSE | Master Region Leveler v1.1 ==="
  lines[#lines + 1] = string.format(
    es and "Objetivo: %.1f | Intensidad: %d%% | Max: +/-%.1f dB | Rampa: %.2fs | Dest: %s"
       or  "Target: %.1f | Strength: %d%% | Max: +/-%.1f dB | Ramp: %.2fs | Dest: %s",
    params.target_db, params.strength, params.max_gain, params.ramp_sec, params.use_prefx and "Pre-FX" or "Post-FX")
  lines[#lines + 1] = string.format(
    es and "Prot. picos: %s (techo %.1f dB) | Forma: %d | Modo rampa: %d"
       or  "Peak protect: %s (ceil %.1f dB) | Shape: %d | Ramp mode: %d",
    params.protect_peaks and "ON" or "OFF", params.peak_ceil, params.env_shape, params.ramp_mode)
  lines[#lines + 1] = "------------------------------------------------------------------------------------"
  for _, rg in ipairs(regions) do
    local rp, rpk = ref_peak_of(rg)
    local pk_txt = rp and string.format("%s %.1f -> %.1f", rpk, rp, rg.res_peak or rp) or "n/a"
    local meas_txt = rg.measured and string.format("%.2f %s", rg.measured, rg.metric or "") or (es and "sin medir" or "unscanned")
    local note = not rg.on and "BYPASS" or rg.overlap and (es and "SOLAPE" or "OVERLAP") or rg.silent and (es and "SILENCIO" or "SILENT") or rg.manual_gain and "MANUAL" or rg.peak_limited and "PEAK_LIM" or "OK"
    lines[#lines + 1] = string.format(
      es and "#%02d '%s' [%.2f-%.2fs] | %s | Obj %.1f (%s) | Gan %+.2f dB | %s | %s"
         or  "#%02d '%s' [%.2f-%.2fs] | %s | Tgt %.1f (%s) | Gain %+.2f dB | %s | %s",
      rg.idx, rg.name, rg.start, rg.finish, meas_txt, rg.target_used, rg.target_src, rg.gain_db, pk_txt, note)
  end
  return table.concat(lines, "\n") .. "\n"
end

local function export_report_console()
  r.ShowConsoleMsg("\n" .. build_report_text())
  set_status("st_report_ok", C.green_hi)
end

local function export_report_file()
  local folder = r.GetProjectPathEx(proj, "")
  if not folder or folder == "" then folder = r.GetResourcePath() end
  local sep = package.config:sub(1, 1)
  local path = folder .. sep .. "Pulse_Master_Report_" .. os.date("%Y%m%d_%H%M%S") .. ".txt"
  local f, err = io.open(path, "wb")
  if not f then
    set_status("st_report_err", C.red_hi, tostring(err))
    return
  end
  f:write(build_report_text())
  f:close()
  set_status("st_report_saved", C.green_hi, path)
end

-- === MANUAL INDEPENDIENTE REDIMENSIONABLE (CON FALLBACK INTEGRADO) ===
local MANUAL_SCRIPT_SOURCE = [===[
-- @description PULSE Master Region Leveler — Ventana de Manual (auto-generado)
-- @version 1.1

local r = reaper
local EXT_SECTION = "PulseMasterLeveler"
local MANUAL_VERSION = "1.1"

local lang = r.GetExtState(EXT_SECTION, "lang")
if lang ~= "es" and lang ~= "en" then lang = "es" end

local DEFAULT_ZOOM = 1.15
local font_zoom = tonumber(r.GetExtState(EXT_SECTION, "manual_zoom")) or DEFAULT_ZOOM
if font_zoom < 0.75 or font_zoom > 2.40 then font_zoom = DEFAULT_ZOOM end

local DATA = {
  es = {
    win_title = "Manual — PULSE Master Region Leveler",
    header = "Manual Rápido — Guía de Mastering por Regiones",
    header_short = "Manual — PULSE",
    close_btn = "Cerrar",
    footer = "Arrastra bordes para redimensionar  •  Ctrl+Rueda o A-/A+: zoom  •  Esc: cerrar",
    sections = {
      {
        title = "1. Flujo de trabajo seguro (sin exportar)",
        entries = {
          { col = {0.96, 0.72, 0.30}, head = "Analizar (Dry Run Render nativo)",
            desc = "Mide cada región activa con la acción 42441 sin crear archivos WAV. Si la envolvente ya tenía puntos, se guardan en memoria, se mide en limpio y se restauran al terminar. Puedes cancelar en cualquier momento." },
          { col = {0.30, 0.88, 0.98}, head = "Vista Previa A/B reversible",
            desc = "A/B alterna al instante entre la envolvente original (A) y la automatización calculada (B) sin abrir un bloque de Undo hasta que pulses Confirmar. Cancelar o cerrar restaura el estado original." },
          { col = {0.24, 0.68, 0.48}, head = "Pre-FX vs Post-FX",
            desc = "Pre-FX nivela antes de compresores/limitadores del Master (ideal para balancear secciones antes de la cadena). Post-FX automatiza el fader Master. Nota: Dry Run mide la salida Post-FX; si hay compresión fuerte en el Master, el cambio real puede diferir." }
        }
      },
      {
        title = "2. Visor gráfico interactivo",
        entries = {
          { col = {0.23, 0.46, 0.68}, head = "Barras azules y línea verde",
            desc = "Las barras muestran la sonoridad medida (LUFS-I o RMS-I según Preferencias). La línea verde superior indica el resultado estimado tras el ajuste." },
          { col = {1.00, 0.88, 0.34}, head = "Nodos cian / dorados editables",
            desc = "Arrastra cualquier nodo de región arriba/abajo para fijar un ajuste manual en dB (Shift: precisión fina 0.05 dB; rueda: ±0.5 dB). Los nodos editados pasan a dorado. Clic derecho (o Alt+Clic) devuelve la región al cálculo automático." },
          { col = {0.90, 0.36, 0.40}, head = "Líneas horizontales y protección de pico",
            desc = "Arrastra la línea verde punteada (Objetivo LUFS) o la roja (Techo de pico) directamente en el visor. Si True Peak (o Peak) proyectado rebasa el techo, la subida se frena y se marca en rojo." },
          { col = {0.96, 0.72, 0.30}, head = "Navegación y escucha",
            desc = "Clic en una barra para mover el cursor de REAPER al inicio de esa región. Doble clic para reproducir desde ahí. Espacio: Play/Stop en cualquier momento." }
        }
      },
      {
        title = "3. Objetivos por región y compatibilidad",
        entries = {
          { col = {0.69, 0.51, 0.92}, head = "Etiqueta [valor] en el nombre",
            desc = "Si una región se llama 'Estribillo [-12.5]', se usa -12.5 como objetivo automático. También puedes asignar un objetivo manual desde la pestaña 2 REGIONES sin renombrarla." },
          { col = {0.24, 0.68, 0.48}, head = "Casillas ON/OFF y solapamientos",
            desc = "Desactiva una región envolvente (ej. 'Canción completa') para que no interfiera ni se sobrescriba su automatización previa. Solo se reemplazan puntos dentro de los tramos activos." },
          { col = {0.30, 0.88, 0.98}, head = "Rampas y formas de envolvente",
            desc = "Centrada en el borde, Dentro o Fuera de la región. Elige entre Lineal, Suave (Slow start/end) o Cuadrada. Ajusta la separación mínima para decidir cuándo vuelve a 0 dB entre regiones." }
        }
      }
    }
  },
  en = {
    win_title = "Manual — PULSE Master Region Leveler",
    header = "Quick Manual — Region Mastering Guide",
    header_short = "Manual — PULSE",
    close_btn = "Close",
    footer = "Drag edges to resize  •  Ctrl+Wheel or A-/A+: zoom  •  Esc: close",
    sections = {
      {
        title = "1. Safe Workflow (Zero Export)",
        entries = {
          { col = {0.96, 0.72, 0.30}, head = "Analyze (Native Dry Run Render)",
            desc = "Measures every enabled region with action 42441 without writing WAV files. Existing envelope points are snapshotted, flattened only for measurement, and restored immediately. Cancel anytime." },
          { col = {0.30, 0.88, 0.98}, head = "Reversible A/B Preview",
            desc = "Toggle A/B instantly between the original envelope (A) and computed automation (B) without holding an open Undo block until you click Confirm. Cancel or closing restores the original snapshot." },
          { col = {0.24, 0.68, 0.48}, head = "Pre-FX vs Post-FX",
            desc = "Pre-FX levels before Master FX/limiters. Post-FX rides the main Master fader. Note: Dry Run measures Post-FX output; heavy Master compression means Pre-FX changes are non-linear." }
        }
      },
      {
        title = "2. Interactive Visor",
        entries = {
          { col = {0.23, 0.46, 0.68}, head = "Blue bars & green result marker",
            desc = "Bars show measured loudness (LUFS-I or RMS-I per Preferences). The green top bar previews the resulting level after gain." },
          { col = {1.00, 0.88, 0.34}, head = "Editable cyan / gold nodes",
            desc = "Drag any region node up/down to override its gain in dB (Shift: fine 0.05 dB; wheel: ±0.5 dB). Overridden nodes turn gold. Right-click (or Alt+Click) resets that region to auto." },
          { col = {0.90, 0.36, 0.40}, head = "Threshold lines & peak ceiling",
            desc = "Drag the dashed green line (Target LUFS) or red line (Peak Ceiling) directly in the visor. Boosts are capped when projected True Peak / Peak reaches the ceiling." },
          { col = {0.96, 0.72, 0.30}, head = "Navigation & playback",
            desc = "Click a region bar to jump REAPER's cursor there. Double-click to play from that spot. Space toggles Play/Stop anytime." }
        }
      },
      {
        title = "3. Per-Region Targets & Compatibility",
        entries = {
          { col = {0.69, 0.51, 0.92}, head = "[value] tags in region names",
            desc = "Naming a region 'Chorus [-12.5]' automatically sets its target to -12.5. You can also set a manual target in Tab 2 REGIONS without renaming." },
          { col = {0.24, 0.68, 0.48}, head = "ON/OFF checkboxes & overlaps",
            desc = "Uncheck spanning regions (e.g. 'Full Song') so they are skipped and their existing automation stays untouched." },
          { col = {0.30, 0.88, 0.98}, head = "Ramps & envelope shapes",
            desc = "Choose Centered on boundary, Inside, or Outside ramps, and Linear, Smooth (Slow start/end), or Square shapes. Tune the min gap to control 0 dB returns." }
        }
      }
    }
  }
}

local scroll_y, max_scroll, last_cap, last_hb = 0, 0, 0, 0
local last_win = { dock = 0, x = nil, y = nil, w = 740, h = 640 }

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
  local ui_sc = clamp(math.sqrt((w / 680) * (h / 620)), 0.80, 1.45)
  local txt_sc = clamp(ui_sc * font_zoom, 0.80, 2.50)
  local hdr_h, ftr_h, pad = math.floor(46 * ui_sc), math.floor(26 * ui_sc), math.floor(16 * ui_sc)
  local view_y, view_h = hdr_h + 10, math.max(60, h - hdr_h - ftr_h - 18)
  local content_w = math.max(180, w - pad * 2 - 14)

  gfx.set(0.075, 0.075, 0.088, 1); gfx.rect(0, 0, w, h, 1)
  local f_sec, f_hd, f_bd = math.floor(15 * txt_sc), math.floor(13.5 * txt_sc), math.floor(12.5 * txt_sc)
  local ls = math.max(3, math.floor(3.5 * txt_sc))
  local y_cur, total_h = view_y - scroll_y, 6
  for _, sec in ipairs(data.sections) do
    gfx.setfont(1, "Segoe UI", f_sec, string.byte("b"))
    local _, sh = gfx.measurestr("Ag")
    if y_cur + sh >= hdr_h and y_cur <= h - ftr_h then
      gfx.set(0.96, 0.72, 0.30, 1); gfx.x, gfx.y = pad, y_cur; gfx.drawstr(sec.title)
    end
    y_cur = y_cur + sh + 8; total_h = total_h + sh + 8
    for _, en in ipairs(sec.entries) do
      gfx.setfont(1, "Segoe UI", f_hd, string.byte("b"))
      local hl = wrap(en.head, content_w - 28); local _, hh = gfx.measurestr("Ag")
      gfx.setfont(1, "Segoe UI", f_bd)
      local bl = wrap(en.desc, content_w - 28); local _, bh = gfx.measurestr("Ag")
      local ch = 16 + #hl * (hh + ls) + 4 + #bl * (bh + ls) - ls
      if y_cur + ch >= hdr_h and y_cur <= h - ftr_h then
        gfx.set(0.125, 0.122, 0.148, 1); gfx.rect(pad, y_cur, content_w, ch, 1)
        gfx.set(en.col[1], en.col[2], en.col[3], 1); gfx.rect(pad, y_cur, 5, ch, 1)
        local cy = y_cur + 8
        gfx.setfont(1, "Segoe UI", f_hd, string.byte("b")); gfx.set(0.95, 0.94, 0.97, 1)
        for _, ln in ipairs(hl) do gfx.x, gfx.y = pad + 14, cy; gfx.drawstr(ln); cy = cy + hh + ls end
        cy = cy + 3
        gfx.setfont(1, "Segoe UI", f_bd); gfx.set(0.78, 0.77, 0.82, 1)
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
    gfx.set(0.96, 0.72, 0.30, 0.75); gfx.rect(w - pad - 6, ty, 6, th, 1)
  end

  gfx.set(0.11, 0.11, 0.135, 1); gfx.rect(0, 0, w, hdr_h, 1)
  gfx.set(0.25, 0.245, 0.295, 1); gfx.line(0, hdr_h, w, hdr_h)
  gfx.setfont(1, "Segoe UI", math.floor(15 * ui_sc), string.byte("b")); gfx.set(0.96, 0.72, 0.30, 1)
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
    gfx.set(0.95, 0.94, 0.97, 1); gfx.x, gfx.y = x + (bw - tw) * 0.5, by + (bh - th) * 0.5; gfx.drawstr(txt)
    return ov and click
  end
  if mbtn(bx_zm, 32, "A-", {0.22, 0.22, 0.27}) then font_zoom = clamp(font_zoom - 0.1, 0.75, 2.40); r.SetExtState(EXT_SECTION, "manual_zoom", string.format("%.2f", font_zoom), true) end
  if mbtn(bx_zp, 32, "A+", {0.22, 0.22, 0.27}) then font_zoom = clamp(font_zoom + 0.1, 0.75, 2.40); r.SetExtState(EXT_SECTION, "manual_zoom", string.format("%.2f", font_zoom), true) end
  if mbtn(bx_ln, 52, lang == "es" and "ES|en" or "es|EN", {0.28, 0.24, 0.18}) then
    lang = (lang == "es") and "en" or "es"; r.SetExtState(EXT_SECTION, "lang", lang, true)
  end
  if mbtn(bx_cl, 64, data.close_btn, {0.42, 0.20, 0.23}) then on_exit(); return end

  gfx.set(0.10, 0.10, 0.12, 1); gfx.rect(0, h - ftr_h, w, ftr_h, 1)
  gfx.setfont(1, "Segoe UI", 11); gfx.set(0.65, 0.64, 0.70, 1)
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
  local path = get_script_dir() .. "Pulse_Manual_v1_1.lua"
  local f = io.open(path, "wb")
  if not f then
    path = r.GetResourcePath() .. sep .. "Scripts" .. sep .. "Pulse_Manual_v1_1.lua"
    f = io.open(path, "wb")
  end
  if not f then
    ui.manual_overlay = true
    ui.manual_scroll = 0
    set_status("st_err_manual", C.accent)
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
    set_status("st_err_manual", C.accent)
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

-- === PRIMITIVAS GFX ===
local function set_col(c, a) gfx.set(c[1], c[2], c[3], a or 1) end
local function fill_rect(x, y, w, h, c, a) set_col(c, a); gfx.rect(x, y, w, h, 1) end
local function stroke_rect(x, y, w, h, c, a) set_col(c, a); gfx.rect(x, y, w, h, 0) end
local function hit(x, y, w, h)
  return gfx.mouse_x >= x and gfx.mouse_x <= x + w and gfx.mouse_y >= y and gfx.mouse_y <= y + h
end

local function draw_dashed_hline(x1, y, x2, dash, gap)
  local x = x1
  while x < x2 do
    gfx.line(x, y, min(x + dash, x2), y)
    x = x + dash + gap
  end
end

local function shorten(s, max_w)
  if not max_w or max_w <= 12 or gfx.measurestr(s) <= max_w then return s end
  local b = s
  while #b > 0 and gfx.measurestr(b .. "...") > max_w do
    local p = utf8.offset(b, -1)
    b = b:sub(1, (p or #b) - 1)
  end
  return b .. "..."
end

local function wrap_lines(s, max_w)
  local lines, cur = {}, ""
  for word in tostring(s):gmatch("%S+") do
    local test = cur == "" and word or (cur .. " " .. word)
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

local function draw_text(x, y, s, c, sz, bold, a)
  set_col(c or C.text, a)
  gfx.setfont(1, "Segoe UI", max(9, floor(sz or 13)), bold and string.byte("b") or 0)
  gfx.x, gfx.y = x, y
  gfx.drawstr(tostring(s))
end

local function draw_btn(x, y, w, h, label, bg, hover_bg, click, enabled, font_sz, border_c, hint_key)
  if enabled == nil then enabled = true end
  local over = enabled and hit(x, y, w, h)
  if hint_key and hit(x, y, w, h) then ui.hint = T(hint_key) end
  local col = enabled and (over and (hover_bg or C.panel_hi) or (bg or C.panel)) or C.panel
  fill_rect(x, y, w, h, col, enabled and 1 or 0.45)
  stroke_rect(x, y, w, h, border_c or (over and C.accent or C.line), enabled and (over and 0.9 or 0.65) or 0.35)
  local fs = max(9, floor(font_sz or 12.5))
  gfx.setfont(1, "Segoe UI", fs, string.byte("b"))
  local tw, th = gfx.measurestr(label)
  while tw > w - 8 and fs > 9 do
    fs = fs - 1
    gfx.setfont(1, "Segoe UI", fs, string.byte("b"))
    tw, th = gfx.measurestr(label)
  end
  set_col(enabled and C.text or C.muted, enabled and 1 or 0.6)
  gfx.x, gfx.y = x + (w - tw) * 0.5, y + (h - th) * 0.5
  gfx.drawstr(label)
  return over and click
end

local function draw_lang_toggle(x, y, w, h, click, fs)
  local half = w * 0.5
  local o_es = hit(x, y, half, h)
  local o_en = hit(x + half, y, half, h)
  fill_rect(x, y, half, h, lang == "es" and C.accent_d or (o_es and C.panel_hi or C.panel))
  fill_rect(x + half, y, half, h, lang == "en" and C.accent_d or (o_en and C.panel_hi or C.panel))
  stroke_rect(x, y, w, h, C.line, 0.9)
  set_col(C.line); gfx.line(x + half, y, x + half, y + h)
  gfx.setfont(1, "Segoe UI", max(9, floor(fs or 11.5)), string.byte("b"))
  local tw1, th1 = gfx.measurestr("ES")
  set_col(lang == "es" and C.accent or C.muted)
  gfx.x, gfx.y = x + (half - tw1) * 0.5, y + (h - th1) * 0.5; gfx.drawstr("ES")
  local tw2, th2 = gfx.measurestr("EN")
  set_col(lang == "en" and C.accent or C.muted)
  gfx.x, gfx.y = x + half + (half - tw2) * 0.5, y + (h - th2) * 0.5; gfx.drawstr("EN")
  if click then
    if o_es and lang ~= "es" then lang = "es"; r.SetExtState(EXT_SECTION, "lang", lang, true)
    elseif o_en and lang ~= "en" then lang = "en"; r.SetExtState(EXT_SECTION, "lang", lang, true) end
  end
end

-- === CONTROLES NUMÉRICOS (SLIDERS + DOBLE CLIC EXACTO) ===
local slider_defs = {
  target_db  = { label="sl_target",    min=-30.0, max=-6.0,  step=0.5, unit=" dB",   col=C.green_hi, hint="hint_target" },
  strength   = { label="sl_strength",  min=0,     max=100,   step=1,   unit="%",     col=C.accent,   hint="hint_strength" },
  max_gain   = { label="sl_max_gain",  min=0.5,   max=18.0,  step=0.5, unit=" dB",   col=C.cyan,     hint="hint_max_gain" },
  ramp_sec   = { label="sl_ramp",      min=0.0,   max=5.0,   step=0.1, unit=" s",    col=C.accent,   hint="hint_ramp" },
  peak_ceil  = { label="sl_peak_ceil", min=-6.0,  max=0.0,   step=0.1, unit=" dB",   col=C.red_hi,   hint="hint_peak_ceil" },
  silence_db = { label="sl_silence",   min=-75,   max=-30,   step=1,   unit=" dB",   col=C.purple,   hint="hint_silence" },
  gap_sec    = { label="sl_gap",       min=0.02,  max=3.0,   step=0.02,unit=" s",    col=C.cyan,     hint="hint_gap" }
}

local function prompt_param(key)
  local def = slider_defs[key]
  if not def then return end
  local cur_s = format_num(params[key], def.step)
  local ok, ret = r.GetUserInputs(T(def.label), 1, string.format(T("dlg_val_cap"), def.min, def.max, def.unit), cur_s)
  active_slider, active_line = nil, nil
  if not ok or not ret then return end
  local cleaned = ret:gsub(",", "."):match("([%+%-]?%d*%.?%d+)")
  local num = tonumber(cleaned)
  if not num then set_status("st_err_val", C.red_hi); return end
  params[key] = clamp(floor(num * 100 + 0.5) / 100, def.min, def.max)
  selected_preset = 0
  refresh_calc()
end

local function prompt_region_target(idx)
  local rg = regions[idx]
  if not rg then return end
  local def = rg.ui_target and format_num(rg.ui_target, 0.5) or (rg.name_target and format_num(rg.name_target, 0.5) or "")
  local ok, ret = r.GetUserInputs(T("dlg_reg_tgt_t") .. ": " .. rg.name, 1, T("dlg_reg_tgt_c"), def)
  if not ok then return end
  push_undo()
  local trimmed = (ret or ""):match("^%s*(.-)%s*$")
  if trimmed == "" then
    rg.ui_target = nil
    refresh_calc()
    set_status("st_reg_tgt_clr", C.cyan, rg.name)
    return
  end
  local num = tonumber((trimmed:gsub(",", "."):match("([%+%-]?%d*%.?%d+)") or ""))
  if not num or num < -48 or num > 0 then
    table.remove(undo_stack)
    set_status("st_err_val", C.red_hi)
    return
  end
  rg.ui_target = clamp(floor(num * 10 + 0.5) / 10, -48, 0)
  rg.manual_gain = nil
  refresh_calc()
  set_status("st_reg_tgt_set", C.edited, rg.name, rg.ui_target)
end

local function prompt_action_id()
  local ok, ret = r.GetUserInputs(T("dlg_act_t"), 1, T("dlg_act_c"), action_id)
  if not ok or not ret then return end
  local trimmed = ret:match("^%s*(.-)%s*$")
  if trimmed ~= "" then
    action_id = trimmed
    r.SetExtState(EXT_SECTION, "action_id", action_id, true)
  end
end

local function draw_slider(key, x, y, w, sc, click, held, enabled)
  if enabled == nil then enabled = true end
  local def = slider_defs[key]
  local val = params[key]
  local f_sz = max(10, floor(12.5 * sc))
  gfx.setfont(1, "Segoe UI", f_sz)
  local val_str = format_num(val, def.step) .. def.unit
  local tw, th = gfx.measurestr(val_str)

  if hit(x, y, w, floor(38 * sc)) then ui.hint = T(def.hint) end

  local lbl_over = enabled and hit(x + w - tw - 8, y - 2, tw + 10, th + 4)
  if lbl_over then fill_rect(x + w - tw - 6, y - 1, tw + 8, th + 2, C.panel_hi) end
  if click and lbl_over then
    local now = r.time_precise()
    if last_lbl_click_k == key and (now - last_lbl_click_t) <= 0.35 then
      last_lbl_click_k, last_lbl_click_t = nil, 0
      prompt_param(key)
      return
    else
      last_lbl_click_k, last_lbl_click_t = key, now
    end
  end

  draw_text(x, y, T(def.label), enabled and C.text or C.muted, f_sz, false)
  draw_text(x + w - tw, y, val_str, enabled and def.col or C.muted, f_sz, true)

  local sy = y + th + floor(7 * sc)
  local tr_h = max(5, floor(6 * sc))
  local f = clamp((val - def.min) / max(1e-9, def.max - def.min), 0, 1)
  fill_rect(x, sy, w, tr_h, C.line)
  fill_rect(x, sy, w * f, tr_h, enabled and def.col or C.muted, enabled and 0.9 or 0.4)
  local hw = max(7, floor(8 * sc))
  local hh = max(12, floor(14 * sc))
  fill_rect(x + w * f - hw * 0.5, sy - (hh - tr_h) * 0.5, hw, hh, enabled and C.text or C.muted)

  if enabled and click and not active_line and not active_node and hit(x - 4, sy - 7, w + 8, hh + 10) then
    active_slider = key
  end
  if enabled and held and active_slider == key then
    local frac = clamp((gfx.mouse_x - x) / max(1, w), 0, 1)
    local raw = def.min + frac * (def.max - def.min)
    local stepped = floor((raw / def.step) + 0.5) * def.step
    local nv = clamp(floor(stepped * 100 + 0.5) / 100, def.min, def.max)
    if abs(nv - val) > 1e-6 then
      params[key] = nv
      selected_preset = 0
      refresh_calc()
    end
  end
end

-- === VISOR GRÁFICO INTERACTIVO ===
local DB_MIN, DB_MAX = -48.0, 0.0
local function y_from_db(db, gy, gh)
  local norm = clamp((db - DB_MIN) / (DB_MAX - DB_MIN), 0, 1)
  return gy + gh * (1 - norm)
end
local function db_from_y(py, gy, gh)
  local norm = 1 - clamp((py - gy) / max(1, gh), 0, 1)
  return DB_MIN + norm * (DB_MAX - DB_MIN)
end
local function y_from_gain(g, gy, gh, range)
  local norm = clamp((g + range) / (2 * range), 0, 1)
  return gy + gh * (1 - norm)
end
local function gain_from_y(py, gy, gh, range)
  local norm = 1 - clamp((py - gy) / max(1, gh), 0, 1)
  return -range + norm * (2 * range)
end

local function draw_visor(gx, gy, gw, gh, sc, click, held, right_click)
  gw, gh = max(80, floor(gw)), max(70, floor(gh))
  local f_ax = max(9, floor(10.5 * sc))
  local f_lb = max(10, floor(11 * sc))
  local cap = gfx.mouse_cap
  local shift_held = (cap & 8) == 8
  local alt_held   = (cap & 16) == 16
  local busy = (scan ~= nil)

  fill_rect(gx, gy, gw, gh, C.visor_bg)

  -- Rango temporal del proyecto
  local t_min, t_max = 0.0, 10.0
  if #regions > 0 then
    t_min = regions[1].start
    t_max = regions[1].finish
    for _, rg in ipairs(regions) do
      if rg.start < t_min then t_min = rg.start end
      if rg.finish > t_max then t_max = rg.finish end
    end
    local pad_t = max(1.0, (t_max - t_min) * 0.04)
    t_min = max(0.0, t_min - pad_t)
    t_max = t_max + pad_t
  end
  local span = max(0.1, t_max - t_min)
  local function x_from_t(t) return gx + ((t - t_min) / span) * gw end

  -- Rango del eje derecho (ganancia dB), bloqueado durante el arrastre de nodo para evitar saltos de escala
  local g_range
  if active_node and drag_g_range then
    g_range = drag_g_range
  else
    g_range = max(4.0, params.max_gain)
    for _, rg in ipairs(regions) do
      if abs(rg.gain_db) > g_range then g_range = ceil(abs(rg.gain_db) + 1) end
    end
  end

  -- Cuadrícula y eje izquierdo (dBFS / LUFS)
  gfx.setfont(1, "Segoe UI", f_ax)
  for _, db in ipairs({0, -6, -12, -18, -24, -30, -36, -42, -48}) do
    local yy = floor(y_from_db(db, gy, gh) + 0.5)
    set_col(C.text, db == 0 and 0.14 or 0.07)
    gfx.line(gx, yy, gx + gw, yy)
    local lbl = tostring(db)
    local tw, th = gfx.measurestr(lbl)
    draw_text(gx - tw - 6, yy - th * 0.5, lbl, C.muted, f_ax, false)
  end

  -- Eje derecho cian (ganancia envolvente +/- dB)
  if params.show_curve then
    for _, gv in ipairs({g_range, g_range * 0.5, 0, -g_range * 0.5, -g_range}) do
      local yy = floor(y_from_gain(gv, gy, gh, g_range) + 0.5)
      local lbl = abs(gv) < 0.05 and "0 dB" or string.format("%+.1f", gv)
      lbl = lbl:gsub("%.0$", "")
      local _, th = gfx.measurestr(lbl)
      draw_text(gx + gw + 5, yy - th * 0.5, lbl, C.cyan, f_ax, abs(gv) < 0.05, abs(gv) < 0.05 and 0.95 or 0.72)
    end
  end

  -- === INTERACCIÓN: 1) NODOS CIAN/DORADOS POR REGIÓN ===
  local hover_node, hover_reg = nil, nil
  local inside = hit(gx - 4, gy - 4, gw + 8, gh + 8)
  local node_r = max(5, floor(5.5 * sc))
  local hit_r = node_r + 6

  if not busy and #regions > 0 and not active_slider and not active_line then
    if active_node and regions[active_node] then
      hover_node = active_node
    elseif inside and params.show_curve then
      local best_d2 = hit_r * hit_r
      for i, rg in ipairs(regions) do
        if rg.on and rg.measured then
          local cx = x_from_t((rg.start + rg.finish) * 0.5)
          local cy = y_from_gain(rg.gain_db, gy, gh, g_range)
          local dx, dy = gfx.mouse_x - cx, gfx.mouse_y - cy
          local d2 = dx * dx + dy * dy
          if d2 <= best_d2 then best_d2 = d2; hover_node = i end
        end
      end
    end
    if inside then
      for i, rg in ipairs(regions) do
        local x1, x2 = x_from_t(rg.start), x_from_t(rg.finish)
        if gfx.mouse_x >= x1 and gfx.mouse_x <= x2 then
          hover_reg = i
          if not rg.overlap then break end
        end
      end
    end
  end

  if hover_node and click then
    if alt_held then
      push_undo()
      regions[hover_node].manual_gain = nil
      refresh_calc()
      set_status("st_reg_reset", C.cyan, regions[hover_node].name)
    else
      push_undo()
      node_pushed_undo = true
      drag_g_range = g_range
      active_node = hover_node
      node_drag_moved = false
      chosen = hover_node
    end
    click = false
  end
  if hover_node and right_click and not active_node then
    push_undo()
    regions[hover_node].manual_gain = nil
    refresh_calc()
    set_status("st_reg_reset", C.cyan, regions[hover_node].name)
    right_click = false
  end
  if active_node and held and regions[active_node] then
    local rg = regions[active_node]
    local step = shift_held and 0.05 or 0.1
    local raw_g = gain_from_y(gfx.mouse_y, gy, gh, g_range)
    local ng = clamp(floor(raw_g / step + 0.5) * step, -18, 18)
    if rg.manual_gain == nil or abs(ng - rg.manual_gain) > 1e-4 then
      rg.manual_gain = ng
      node_drag_moved = true
      refresh_calc()
    end
  end
  if hover_node and not active_node and gfx.mouse_wheel ~= 0 then
    local rg = regions[hover_node]
    local step = shift_held and 0.1 or 0.5
    local dir = gfx.mouse_wheel > 0 and 1 or -1
    push_undo()
    rg.manual_gain = clamp(floor((rg.gain_db + dir * step) / step + 0.5) * step, -18, 18)
    refresh_calc()
    gfx.mouse_wheel = 0
  end

  -- === INTERACCIÓN: 2) LÍNEAS HORIZONTALES (Objetivo LUFS, Techo pico) ===
  local line_defs_v = {
    { key="target_db", min=-30.0, max=-6.0, step=0.5, col=C.green_hi, solid=false, lbl_fn=function() return string.format(T("lbl_target"), format_num(params.target_db, 0.5)) end, side="left" },
    { key="peak_ceil", min=-6.0,  max=0.0,  step=0.1, col=C.red_hi,   solid=true,  lbl_fn=function() return string.format(T("lbl_peak"),   format_num(params.peak_ceil, 0.1)) end, side="right" }
  }
  local function badge_rect_for(ld)
    gfx.setfont(1, "Segoe UI", f_lb, string.byte("b"))
    local yl = floor(y_from_db(params[ld.key], gy, gh) + 0.5)
    local lbl = ld.lbl_fn()
    local tw, th = gfx.measurestr(lbl)
    local bw, bh = tw + 10, th + 4
    local bx = ld.side == "left" and (gx + 4) or (gx + gw - bw - 4)
    local by = (yl < gy + bh + 4) and (yl + 4) or (yl - bh - 2)
    return yl, lbl, bx, by, bw, bh
  end

  local hover_line = nil
  if not busy and not active_slider and not active_node and not hover_node then
    if active_line then
      hover_line = active_line
    elseif inside then
      for _, ld in ipairs(line_defs_v) do
        local yl, _, bx, by, bw, bh = badge_rect_for(ld)
        if hit(bx, by, bw, bh) then hover_line = ld.key; break end
        if abs(gfx.mouse_y - yl) <= 7 then hover_line = ld.key; break end
      end
    end
  end

  if hover_line and click then
    for _, ld in ipairs(line_defs_v) do
      if ld.key == hover_line then
        local _, _, bx, by, bw, bh = badge_rect_for(ld)
        if hit(bx, by, bw, bh) then
          local now = r.time_precise()
          if last_badge_click_k == hover_line and (now - last_badge_click_t) <= 0.35 then
            last_badge_click_k, last_badge_click_t = nil, 0
            prompt_param(hover_line)
            return
          else
            last_badge_click_k, last_badge_click_t = hover_line, now
          end
        end
      end
    end
    active_line = hover_line
    click = false
  end
  if active_line and held then
    for _, ld in ipairs(line_defs_v) do
      if ld.key == active_line then
        local raw = db_from_y(gfx.mouse_y, gy, gh)
        local nv = clamp(floor(raw / ld.step + 0.5) * ld.step, ld.min, ld.max)
        if abs(nv - params[ld.key]) > 1e-5 then
          params[ld.key] = nv
          selected_preset = 0
          refresh_calc()
        end
      end
    end
  end
  if hover_line and not active_line and gfx.mouse_wheel ~= 0 then
    for _, ld in ipairs(line_defs_v) do
      if ld.key == hover_line then
        local dir = gfx.mouse_wheel > 0 and 1 or -1
        local nv = clamp(floor((params[ld.key] + dir * ld.step) / ld.step + 0.5) * ld.step, ld.min, ld.max)
        if abs(nv - params[ld.key]) > 1e-5 then
          params[ld.key] = nv
          selected_preset = 0
          refresh_calc()
        end
      end
    end
    gfx.mouse_wheel = 0
  end

  -- === DIBUJO: BARRAS DE REGIONES ===
  if #regions == 0 then
    draw_text(gx + 16, gy + gh * 0.5 - 8, T("empty_no_reg"), C.muted, 13, false)
  else
    local base_y = gy + gh
    for i, rg in ipairs(regions) do
      local x1 = x_from_t(rg.start)
      local x2 = max(x1 + 4, x_from_t(rg.finish))
      local rw = x2 - x1
      local is_sel = (i == chosen)

      -- Fondo tenue por región
      fill_rect(x1, gy, rw, gh, is_sel and C.accent or C.panel, is_sel and 0.10 or 0.25)

      if rg.measured ~= nil then
        local ym = y_from_db(rg.measured, gy, gh)
        local yr = y_from_db(rg.res_loud or rg.measured, gy, gh)
        local bar_c = not rg.on and C.bar_off or (rg.silent and C.bar_off or (rg.peak_limited and C.red or C.bar_meas))
        local alpha = not rg.on and 0.45 or (preview_tx and preview_tx.active and 0.65 or 0.85)
        fill_rect(x1 + 1, ym, max(2, rw - 2), base_y - ym, bar_c, alpha)

        -- Marca de resultado proyectado (línea verde brillante)
        if rg.on and not rg.silent then
          set_col(C.bar_res, 0.95)
          gfx.line(x1 + 1, yr, x2 - 1, yr)
          gfx.line(x1 + 1, yr + 1, x2 - 1, yr + 1)
        end

        -- Marca de Pico / True Peak original y proyectado
        local rp = ref_peak_of(rg)
        if rp and rg.on then
          local yp_orig = y_from_db(rp, gy, gh)
          local yp_res = y_from_db(rg.res_peak or rp, gy, gh)
          local over_ceil = params.protect_peaks and ((rg.res_peak or rp) > params.peak_ceil + 0.05)
          set_col(over_ceil and C.red_hi or C.muted, 0.7)
          gfx.line(x1 + 2, yp_orig, x2 - 2, yp_orig)
          if over_ceil or rg.peak_limited then
            set_col(C.red_hi, 0.95)
            gfx.circle(x1 + rw * 0.5, clamp(yp_res, gy + 4, base_y - 4), 3, 1, 1)
          end
        end
      else
        stroke_rect(x1 + 1, gy + 26, max(2, rw - 2), gh - 28, C.line, 0.6)
      end

      -- Borde de selección o solapamiento
      if rg.overlap then
        stroke_rect(x1, gy, rw, gh, C.red_hi, 0.9)
      elseif is_sel then
        stroke_rect(x1, gy, rw, gh, C.accent, 0.85)
      end

      -- Etiqueta de nombre arriba
      if rw >= 26 then
        gfx.setfont(1, "Segoe UI", max(9, floor(10.5 * sc)), rg.on and string.byte("b") or 0)
        local lbl = shorten(rg.name, rw - 6)
        draw_text(x1 + 3, gy + 4, lbl, rg.on and (rg.overlap and C.red_hi or C.text) or C.muted, max(9, floor(10.5 * sc)), is_sel)
        if rg.name_target and rw >= 52 then
          draw_text(x1 + 3, gy + 17, string.format("[%.1f]", rg.name_target), C.accent, 9, false)
        end
      end
    end

    -- Aviso si aún no se escaneó
    if not cached_stats.has_measured and not busy then
      local msg = string.format(T("empty_unscanned"), #regions)
      gfx.setfont(1, "Segoe UI", max(11, floor(12.5 * sc)), string.byte("b"))
      local tw, th = gfx.measurestr(msg)
      local bx = gx + (gw - tw - 20) * 0.5
      local by = gy + (gh - th - 12) * 0.5
      fill_rect(bx, by, tw + 20, th + 12, C.bg, 0.88)
      stroke_rect(bx, by, tw + 20, th + 12, C.accent, 0.75)
      draw_text(bx + 10, by + 6, msg, C.accent, max(11, floor(12.5 * sc)), true)
    end

    -- === CURVA CIAN DE ENVOLVENTE Y NODOS EDITABLES ===
    if params.show_curve and cached_stats.has_measured then
      local y0 = floor(y_from_gain(0.0, gy, gh, g_range) + 0.5)
      set_col(C.cyan, 0.35)
      draw_dashed_hline(gx, y0, gx + gw, 4, 4)

      for _, cl in ipairs(clusters) do
        local pts = cl.pts
        for k = 1, #pts - 1 do
          local p1, p2 = pts[k], pts[k + 1]
          local x1, y1 = x_from_t(p1.t), y_from_gain(p1.db, gy, gh, g_range)
          local x2, y2 = x_from_t(p2.t), y_from_gain(p2.db, gy, gh, g_range)
          if params.env_shape == 1 then
            set_col(C.cyan, 0.95)
            gfx.line(x1, y1, x2, y1); gfx.line(x1, y1 + 1, x2, y1 + 1)
            gfx.line(x2, y1, x2, y2)
          elseif params.env_shape == 2 and abs(y2 - y1) > 1 then
            local steps = max(4, min(28, floor(abs(x2 - x1) / 3)))
            local px, py = x1, y1
            set_col(C.cyan, 0.95)
            for st = 1, steps do
              local u = st / steps
              local w = 0.5 - 0.5 * math.cos(math.pi * u)
              local sx = x1 + (x2 - x1) * u
              local sy = y1 + (y2 - y1) * w
              gfx.line(px, py, sx, sy); gfx.line(px, py + 1, sx, sy + 1)
              px, py = sx, sy
            end
          else
            set_col(C.cyan, 0.95)
            gfx.line(x1, y1, x2, y2); gfx.line(x1, y1 + 1, x2, y2 + 1)
          end
        end
      end

      -- Nodos centrales por región (arrastrables)
      for i, rg in ipairs(regions) do
        if rg.on and rg.measured then
          local cx = x_from_t((rg.start + rg.finish) * 0.5)
          local cy = y_from_gain(rg.gain_db, gy, gh, g_range)
          local is_hov = (hover_node == i or active_node == i)
          local is_ed = (rg.manual_gain ~= nil)
          local rad = is_hov and (node_r + 2) or node_r
          if active_node == i then
            set_col(C.edited, 0.30)
            gfx.line(gx, cy, gx + gw, cy)
            gfx.line(cx, gy, cx, gy + gh)
          end
          set_col(C.visor_bg, 1); gfx.circle(cx, cy, rad + 1.5, 1, 1)
          set_col(is_ed and C.edited or C.cyan, 1); gfx.circle(cx, cy, rad, 1, 1)
          if is_hov then
            set_col(C.text, 0.95); gfx.circle(cx, cy, rad + 1.5, 0, 1)
          end
        end
      end
    end

    -- Clic libre en región para seleccionar / navegar / doble clic reproducir
    if click and inside and hover_reg and not hover_node and not hover_line and not busy then
      local now = r.time_precise()
      local is_dbl = (last_reg_click_i == hover_reg and (now - last_reg_click_t) <= 0.34)
      last_reg_click_i, last_reg_click_t = hover_reg, now
      choose_region(hover_reg, true, is_dbl or params.auto_play)
      if is_dbl then last_reg_click_i = 0 end
    end
  end

  -- === LÍNEAS HORIZONTALES ===
  for _, ld in ipairs(line_defs_v) do
    local is_dim = (ld.key == "peak_ceil" and not params.protect_peaks)
    local is_hov = (hover_line == ld.key or active_line == ld.key)
    local yl, lbl, bx, by, bw, bh = badge_rect_for(ld)
    set_col(ld.col, is_hov and 1 or (is_dim and 0.25 or 0.80))
    if ld.solid then
      gfx.line(gx, yl, gx + gw, yl)
      if is_hov then gfx.line(gx, yl + 1, gx + gw, yl + 1) end
    else
      draw_dashed_hline(gx, yl, gx + gw, 6, 4)
      if is_hov then draw_dashed_hline(gx, yl + 1, gx + gw, 6, 4) end
    end
    fill_rect(bx, by, bw, bh, C.bg, is_hov and 0.96 or 0.84)
    if is_hov then stroke_rect(bx, by, bw, bh, ld.col, 0.95) end
    draw_text(bx + 5, by + 2, lbl, ld.col, f_lb, true, is_dim and 0.45 or 1)
  end

  -- === CURSOR DE EDICIÓN Y PLAYHEAD ===
  if same_project() and #regions > 0 then
    local cur_pos = r.GetCursorPositionEx(proj)
    if cur_pos >= t_min and cur_pos <= t_max then
      local cx = floor(x_from_t(cur_pos) + 0.5)
      set_col(C.edited, 0.72)
      gfx.line(cx, gy, cx, gy + gh)
      gfx.triangle(cx - 4, gy, cx + 4, gy, cx, gy + 6)
    end
    if (r.GetPlayStateEx(proj) & 1) == 1 then
      local pp = r.GetPlayPositionEx(proj)
      if pp >= t_min and pp <= t_max then
        local px = floor(x_from_t(pp) + 0.5)
        set_col(C.bar_res, 0.95)
        gfx.line(px, gy, px, gy + gh)
        gfx.line(px + 1, gy, px + 1, gy + gh)
      end
    end
  end

  -- === INSPECTOR FLOTANTE (Hover sobre región o nodo) ===
  local insp_idx = active_node or hover_node or hover_reg
  if insp_idx and regions[insp_idx] and not active_line and not active_slider and not busy then
    local rg = regions[insp_idx]
    local tag_k = not rg.on and "tag_bypass" or rg.overlap and "tag_overlap" or rg.measured == nil and "tag_unscan"
      or rg.silent and "tag_silent" or rg.manual_gain and "tag_manual" or rg.peak_limited and "tag_peak_lim"
      or rg.max_limited and "tag_max_lim" or "tag_auto"
    local hdr = string.format(T("insp_hdr"), rg.idx, rg.name, rg.start, rg.finish, rg.dur, T(tag_k))
    local l2
    if rg.measured == nil then
      l2 = T("insp_body_un")
    else
      local src_lbl = rg.target_src == "ui" and T("src_ui") or (rg.target_src == "name" and T("src_name") or T("src_global"))
      l2 = string.format(T("insp_body"), rg.measured, rg.metric or "LUFS", rg.res_loud or rg.measured, rg.target_used, src_lbl, rg.gain_db)
    end
    local rp, rpk = ref_peak_of(rg)
    local l3 = nil
    if rp then
      local warn = params.protect_peaks and ((rg.res_peak or rp) > params.peak_ceil + 0.05) and "  [! > CEIL]" or ""
      l3 = string.format(T("insp_peak"), rpk, rp, rg.res_peak or rp, warn)
    end
    gfx.setfont(1, "Segoe UI", f_lb, string.byte("b"))
    local w1, h1 = gfx.measurestr(hdr)
    gfx.setfont(1, "Segoe UI", f_ax)
    local w2, h2 = gfx.measurestr(l2)
    local w3, h3 = l3 and gfx.measurestr(l3) or 0, l3 and 15 or 0
    local bw = min(gw - 16, max(w1, w2, w3) + 22)
    local bh = h1 + h2 + h3 + 16
    local bx = clamp(gfx.mouse_x + 14, gx + 6, gx + gw - bw - 6)
    local by = (gfx.mouse_y < gy + gh * 0.5) and (gy + gh - bh - 6) or (gy + 32)
    local stripe = (rg.overlap or rg.peak_limited) and C.red_hi or (rg.manual_gain and C.edited or C.cyan)
    fill_rect(bx, by, bw, bh, C.bg, 0.94)
    fill_rect(bx, by, 3, bh, stripe, 1)
    stroke_rect(bx, by, bw, bh, C.line, 0.9)
    draw_text(bx + 10, by + 5, shorten(hdr, bw - 16), stripe, f_lb, true)
    draw_text(bx + 10, by + 7 + h1, shorten(l2, bw - 16), C.text, f_ax, false)
    if l3 then draw_text(bx + 10, by + 8 + h1 + h2, shorten(l3, bw - 16), C.muted, f_ax, false) end
    if hover_node then ui.hint = T("insp_hint_drag") end
  end

  -- Marco exterior
  local border_c = (preview_tx and preview_tx.active) and (cached_stats.edited_cnt > 0 and C.edited or C.cyan) or C.line
  stroke_rect(gx, gy, gw, gh, border_c, 0.95)
  if preview_tx and preview_tx.active then
    stroke_rect(gx + 1, gy + 1, gw - 2, gh - 2, border_c, 0.65)
  end
end

local function draw_legend(x, y, max_w, sc)
  local fs = max(9, floor(11 * sc))
  local box = max(8, floor(9 * sc))
  gfx.setfont(1, "Segoe UI", fs)
  local items = {
    { C.bar_meas, T("leg_meas") },
    { C.bar_res,  T("leg_res") },
    { C.red,      string.format(T("leg_peak_lim"), cached_stats.peak_lim_cnt) },
    { C.cyan,     T("leg_curve") }
  }
  if cached_stats.edited_cnt > 0 then
    items[#items + 1] = { C.edited, string.format(T("leg_edited"), cached_stats.edited_cnt) }
  end
  if cached_stats.overlap_cnt > 0 then
    items[#items + 1] = { C.red_hi, string.format(T("leg_overlap"), cached_stats.overlap_cnt) }
  end
  local cx, cy = x, y
  local _, th = gfx.measurestr("Ag")
  for _, it in ipairs(items) do
    local tw = gfx.measurestr(it[2])
    local iw = box + 5 + tw + floor(14 * sc)
    if cx > x and cx + iw > x + max_w then cx = x; cy = cy + th + 3 end
    fill_rect(cx, cy + (th - box) * 0.5, box, box, it[1])
    draw_text(cx + box + 5, cy, it[2], C.muted, fs, false)
    cx = cx + iw
  end
end

-- === MANUAL INTEGRADO (FALLBACK SI NO SE PUEDE CREAR ARCHIVO EXTERNO) ===
local function draw_manual_overlay(W, H, click)
  local lines_data = (lang == "es") and {
    {"1. Flujo seguro", "Analizar usa Dry Run Render (42441) sin exportar archivos. Si existían puntos, se respaldan y restauran automáticamente. A/B alterna sin abrir Undo; Confirmar escribe y permite Ctrl+Z."},
    {"2. Visor interactivo", "Barras azules: LUFS/RMS medido. Línea verde: resultado proyectado. Arrastra nodos cian para editar manualmente (pasan a dorado); clic derecho restaura. Arrastra líneas de Objetivo o Techo de pico."},
    {"3. Objetivos y compatibilidad", "Se respetan las etiquetas [valor] en el nombre de región (ej. 'Coro [-12.5]'). En la pestaña 2 REGIONES puedes activar/desactivar regiones y editar objetivos individuales."},
    {"4. Pre-FX / Post-FX y rampas", "Pre-FX actúa antes de limitadores/compresores del Master; Post-FX mueve el fader principal. Centrada coloca la transición mitad fuera y mitad dentro del borde; elige Dentro o Fuera en Avanzado."}
  } or {
    {"1. Safe workflow", "Analyze uses Dry Run Render (42441) with zero file exports. Existing points are snapshotted and restored safely. A/B previews without holding an open Undo block; Confirm commits cleanly."},
    {"2. Interactive visor", "Blue bars: measured LUFS/RMS. Green marker: projected result. Drag cyan nodes to override gain (turns gold); right-click resets. Drag Target or Peak Ceiling horizontal lines."},
    {"3. Targets & compatibility", "[value] tags inside region names are parsed automatically (e.g. 'Chorus [-12.5]'). Toggle regions ON/OFF and set manual targets in Tab 2 REGIONS."},
    {"4. Pre-FX / Post-FX & ramps", "Pre-FX runs before Master FX/limiters; Post-FX rides the main fader. Centered splits the ramp half outside and half inside the boundary; choose Inside or Outside in Advanced."}
  }
  fill_rect(0, 0, W, H, C.bg)
  draw_text(20, 14, T("man_title"), C.accent, 19, true)
  if draw_btn(W - 120, 12, 100, 30, T("back_btn"), C.panel, C.panel_hi, click, true, 12.5) then
    ui.manual_overlay = false
  end
  local y = 60 - ui.manual_scroll
  local total = 0
  for _, e in ipairs(lines_data) do
    gfx.setfont(1, "Segoe UI", 14)
    local ls = wrap_lines(e[2], W - 64)
    local hh = 44 + #ls * 21
    if y + hh >= 50 and y <= H - 45 then
      fill_rect(20, y, W - 40, hh, C.panel)
      fill_rect(20, y, 4, hh, C.accent)
      draw_text(34, y + 8, e[1], C.accent, 15, true)
      for i, l in ipairs(ls) do draw_text(34, y + 32 + (i - 1) * 21, l, C.text, 14, false) end
    end
    y = y + hh + 12; total = total + hh + 12
  end
  local max_s = max(0, total - (H - 110))
  if gfx.mouse_wheel ~= 0 then ui.manual_scroll = clamp(ui.manual_scroll - (gfx.mouse_wheel > 0 and 60 or -60), 0, max_s); gfx.mouse_wheel = 0 end
  if draw_btn(20, H - 38, 100, 26, T("up_btn"), C.panel, C.panel_hi, click, true, 12) then ui.manual_scroll = max(0, ui.manual_scroll - 120) end
  if draw_btn(130, H - 38, 100, 26, T("down_btn"), C.panel, C.panel_hi, click, true, 12) then ui.manual_scroll = min(max_s, ui.manual_scroll + 120) end
  draw_text(250, H - 31, T("footer_man"), C.muted, 12, false)
end

-- === DIBUJO PRINCIPAL ===
local function draw()
  ui.hint = nil
  local W, H = gfx.w, gfx.h
  local cap = gfx.mouse_cap
  local held = (cap & 1) == 1
  local click = held and (last_cap & 1) == 0
  local right_click = ((cap & 2) == 2) and ((last_cap & 2) == 0)

  if ui.manual_overlay then
    draw_manual_overlay(W, H, click)
    last_cap = cap
    return
  end

  fill_rect(0, 0, W, H, C.bg)
  if W < 560 or H < 470 then
    draw_text(18, 20, T("st_window_small"), C.accent, 15, true)
    last_cap = cap
    return
  end

  local sc = clamp(min(W / 960, H / 720), 0.72, 1.45)
  local pad = floor(16 * sc)
  local gap = floor(8 * sc)
  local iw = W - pad * 2
  local busy = (scan ~= nil)
  local in_prev = (preview_tx ~= nil and preview_tx.active)
  local f_btn = max(10, floor(12.5 * sc))
  local f_top = max(9, floor(11.5 * sc))

  -- 1. Header
  local hdr_y = floor(10 * sc)
  local top_h = floor(28 * sc)
  draw_text(pad, hdr_y - 2, "P U L S E", C.accent, floor(20 * sc), true)
  local sub_x = pad + floor(152 * sc)
  if W >= 740 then draw_text(sub_x, hdr_y + floor(6 * sc), T("subtitle"), C.muted, f_top, false) end

  local lw = floor(58 * sc)
  local mw = floor(78 * sc)
  local cw = floor(90 * sc)
  local lx = W - pad - lw
  local mx = lx - gap - mw
  local cx = mx - gap - cw
  draw_lang_toggle(lx, hdr_y, lw, top_h, click and not busy, f_top)
  if draw_btn(mx, hdr_y, mw, top_h, T("manual_btn"), C.panel, C.panel_hi, click and not busy, not busy, f_top) then
    open_manual()
  end
  if draw_btn(cx, hdr_y, cw, top_h, params.show_curve and T("curve_on") or T("curve_off"),
     params.show_curve and C.accent_d or C.panel, C.panel_hi, click, true, f_top, params.show_curve and C.accent or C.line) then
    params.show_curve = not params.show_curve
  end
  local badge_txt = busy and T("badge_scan") or (in_prev and (cached_stats.edited_cnt > 0 and T("badge_edit") or T("badge_prev")) or T("badge_orig"))
  local badge_col = busy and C.accent or (in_prev and (cached_stats.edited_cnt > 0 and C.edited or C.cyan) or C.accent)
  gfx.setfont(1, "Segoe UI", f_top, string.byte("b"))
  local btw = gfx.measurestr(badge_txt)
  draw_text(cx - btw - floor(14 * sc), hdr_y + floor(6 * sc), badge_txt, badge_col, f_top, true)

  -- 2. Barra de Presets
  local py = hdr_y + top_h + gap
  local ph = floor(28 * sc)
  local nav_w = floor(30 * sc)
  local info_w = floor(min(280 * sc, iw * 0.30))
  local p_title = selected_preset > 0 and (presets[selected_preset][lang] or presets[selected_preset].es) or T("preset_custom")
  local p_btn_w = iw - info_w - nav_w * 2 - 16
  if draw_btn(pad, py, nav_w, ph, "<", C.panel, C.panel_hi, click and not busy, not busy, f_btn) then
    local prev_idx = (selected_preset > 1) and (selected_preset - 1) or #presets
    apply_preset(prev_idx)
  end
  if draw_btn(pad + nav_w + 4, py, p_btn_w, ph, T("preset_lbl") .. ": " .. p_title .. "  v", C.panel, C.panel_hi, click and not busy, not busy, f_btn) then
    gfx.x, gfx.y = pad + nav_w + 4, py + ph
    local menu = {}
    for i, p in ipairs(presets) do menu[i] = (i == selected_preset and "!" or "") .. (p[lang] or p.es) end
    local k = gfx.showmenu(table.concat(menu, "|"))
    if k > 0 then apply_preset(k) end
  end
  if draw_btn(pad + nav_w + 8 + p_btn_w, py, nav_w, ph, ">", C.panel, C.panel_hi, click and not busy, not busy, f_btn) then
    apply_preset(selected_preset % #presets + 1)
  end
  local dest_short = params.use_prefx and "Pre-FX" or "Post-FX"
  local info_s = string.format("%d/%d reg  |  %s", cached_stats.active_cnt, #regions, dest_short)
  gfx.setfont(1, "Segoe UI", f_top, string.byte("b"))
  local itw = gfx.measurestr(info_s)
  draw_text(W - pad - itw, py + floor(6 * sc), info_s, ui.regions_stale and C.red_hi or C.muted, f_top, true)

  -- Geometría vertical principal
  local status_h = floor(32 * sc)
  local act_h = floor(36 * sc)
  local act_y = H - status_h - act_h - gap * 2
  local control_h = floor(212 * sc)
  local body_y = act_y - gap - control_h
  local tab_h = floor(28 * sc)
  local tab_y = body_y - tab_h - gap
  local leg_h = floor(26 * sc)
  local visor_y = py + ph + gap
  local visor_h = max(80, tab_y - visor_y - leg_h - gap)

  -- 3. Visor Gráfico
  local gx = pad + floor(34 * sc)
  local gw = W - gx - pad - (params.show_curve and floor(40 * sc) or 4)
  draw_visor(gx, visor_y, gw, visor_h, sc, click, held, right_click)
  draw_legend(gx, visor_y + visor_h + floor(5 * sc), W - gx - pad, sc)

  -- 4. Pestañas
  local tab_w = (iw - gap * 2) / 3
  local tab_names = { T("tab_1"), T("tab_2"), T("tab_3") }
  for i = 1, 3 do
    local tx = pad + (i - 1) * (tab_w + gap)
    local is_on = (ui.page == i)
    if draw_btn(tx, tab_y, tab_w, tab_h, tab_names[i], is_on and C.accent_d or C.panel, C.panel_hi, click and not busy, not busy, f_btn, is_on and C.accent or C.line) then
      ui.page = i
    end
  end

  -- 5. Cuerpo de la pestaña activa
  fill_rect(pad, body_y, iw, control_h, C.panel, 0.45)
  stroke_rect(pad, body_y, iw, control_h, C.line, 0.65)
  local bx = pad + floor(12 * sc)
  local bw = iw - floor(24 * sc)
  local by = body_y + floor(10 * sc)

  if ui.page == 1 then
    local col_w = (bw - floor(20 * sc)) / 2
    local rx = bx + col_w + floor(20 * sc)
    local rh = floor(47 * sc)
    draw_slider("target_db", bx, by, col_w, sc, click, held, not busy)
    draw_slider("strength",  rx, by, col_w, sc, click, held, not busy)
    draw_slider("max_gain",  bx, by + rh, col_w, sc, click, held, not busy)
    draw_slider("ramp_sec",  rx, by + rh, col_w, sc, click, held, not busy)
    draw_slider("peak_ceil", bx, by + rh * 2, col_w, sc, click, held, not busy and params.protect_peaks)
    local qw = (col_w - gap) / 2
    local qy = by + rh * 2 + floor(10 * sc)
    local qh = floor(28 * sc)
    if draw_btn(rx, qy, qw, qh, params.protect_peaks and T("prot_on") or T("prot_off"),
       params.protect_peaks and C.accent_d or C.panel, C.panel_hi, click and not busy, not busy, f_top, params.protect_peaks and C.accent or C.line, "hint_peak_ceil") then
      params.protect_peaks = not params.protect_peaks; refresh_calc()
    end
    local sh_lbl = params.env_shape == 2 and T("shape_2") or (params.env_shape == 1 and T("shape_1") or T("shape_0"))
    if draw_btn(rx + qw + gap, qy, qw, qh, sh_lbl, C.panel, C.panel_hi, click and not busy, not busy, f_top, C.line, "hint_shape") then
      params.env_shape = (params.env_shape == 0) and 2 or (params.env_shape == 2 and 1 or 0)
      refresh_calc()
    end
    local ry3 = by + rh * 3 + floor(2 * sc)
    if draw_btn(bx, ry3, col_w, qh, params.use_prefx and T("dest_pre") or T("dest_post"),
       C.panel, C.panel_hi, click and not busy, not busy, f_btn, C.accent, "hint_dest") then
      if preview_tx and not exit_preview(true) then
        -- Usuario canceló la restauración; mantener destino actual
      else
        params.use_prefx = not params.use_prefx
        selected_preset = 0
        refresh_calc()
        set_status("st_need_rescan_m", C.accent)
      end
    end
    local dir_lbl = params.direction == 1 and T("dir_1") or (params.direction == 2 and T("dir_2") or T("dir_0"))
    if draw_btn(rx, ry3, col_w, qh, dir_lbl, C.panel, C.panel_hi, click and not busy, not busy, f_btn, C.line, "hint_dir") then
      params.direction = (params.direction + 1) % 3
      selected_preset = 0
      refresh_calc()
    end
    local metric_s = T("st_metric_unscan")
    if cached_stats.has_measured then
      local mk = "LUFS"
      for _, rg in ipairs(regions) do if rg.metric then mk = rg.metric; break end end
      metric_s = string.format(T("st_metric_note"), mk, cached_stats.min_g, cached_stats.max_g, cached_stats.peak_lim_cnt, cached_stats.edited_cnt)
    end
    draw_text(bx, body_y + control_h - floor(20 * sc), shorten(metric_s, bw), C.muted, f_top, false)

  elseif ui.page == 2 then
    -- Tabla interactiva de regiones
    local row_h = floor(22 * sc)
    local hdr_h = floor(18 * sc)
    local tbl_y = by + hdr_h + 2
    local btns_h = floor(28 * sc)
    local tbl_h = control_h - floor(24 * sc) - hdr_h - btns_h - 6
    local rows_vis = max(2, floor(tbl_h / row_h))
    scroll = clamp(scroll, 0, max(0, #regions - rows_vis))
    if chosen > 0 then
      if chosen <= scroll then scroll = chosen - 1
      elseif chosen > scroll + rows_vis then scroll = chosen - rows_vis end
    end

    local c_meas = bx + floor(bw * 0.48)
    local c_tgt  = bx + floor(bw * 0.62)
    local c_gain = bx + floor(bw * 0.76)
    local c_pk   = bx + floor(bw * 0.89)
    draw_text(bx + 24, by, T("hdr_col_name"), C.muted, f_top, true)
    draw_text(c_meas,  by, T("hdr_col_meas"), C.muted, f_top, true)
    draw_text(c_tgt,   by, T("hdr_col_tgt"),  C.muted, f_top, true)
    draw_text(c_gain,  by, T("hdr_col_gain"), C.muted, f_top, true)
    draw_text(c_pk,    by, T("hdr_col_pk"),   C.muted, f_top, true)

    fill_rect(bx, tbl_y, bw, rows_vis * row_h, C.visor_bg)
    stroke_rect(bx, tbl_y, bw, rows_vis * row_h, C.line, 0.7)

    for j = 1, rows_vis do
      local i = scroll + j
      local rg = regions[i]
      if rg then
        local yy = tbl_y + (j - 1) * row_h
        if i == chosen then fill_rect(bx + 1, yy + 1, bw - 2, row_h - 1, C.accent_d, 0.9) end
        -- Checkbox
        fill_rect(bx + 5, yy + floor((row_h - 12) * 0.5), 12, 12, rg.on and C.green or C.line)
        if rg.on then stroke_rect(bx + 5, yy + floor((row_h - 12) * 0.5), 12, 12, C.bar_res, 0.6) end
        local name_s = string.format("#%02d  %s  (%.1f-%.1fs)", rg.idx, rg.name, rg.start, rg.finish)
        draw_text(bx + 24, yy + floor((row_h - 13) * 0.5), shorten(name_s, c_meas - bx - 30), rg.on and (rg.overlap and C.red_hi or C.text) or C.muted, f_top, i == chosen)
        local meas_s = rg.measured and string.format("%.1f %s", rg.measured, rg.metric == "RMS" and "R" or "") or "--"
        draw_text(c_meas, yy + floor((row_h - 13) * 0.5), meas_s, C.muted, f_top, false)
        local tgt_tag = rg.target_src == "ui" and "*" or (rg.target_src == "name" and "[]" or "")
        draw_text(c_tgt, yy + floor((row_h - 13) * 0.5), string.format("%.1f%s", rg.target_used, tgt_tag), rg.target_src ~= "global" and C.accent or C.muted, f_top, rg.target_src ~= "global")
        local g_col = not rg.on and C.muted or (rg.manual_gain and C.edited or (rg.peak_limited and C.red_hi or C.cyan))
        local g_s = rg.measured and string.format("%+.2f dB", rg.gain_db) or "--"
        draw_text(c_gain, yy + floor((row_h - 13) * 0.5), g_s, g_col, f_top, true)
        local pk_s = rg.res_peak and string.format("%.1f", rg.res_peak) or "--"
        local pk_c = (rg.res_peak and params.protect_peaks and rg.res_peak > params.peak_ceil + 0.05) and C.red_hi or C.muted
        draw_text(c_pk, yy + floor((row_h - 13) * 0.5), pk_s, pk_c, f_top, false)

        if click and not busy and hit(bx, yy, bw, row_h) then
          if gfx.mouse_x < bx + 22 then
            push_undo(); rg.on = not rg.on; refresh_calc(); chosen = i
          else
            local now = r.time_precise()
            local is_dbl = (last_reg_click_i == i and (now - last_reg_click_t) <= 0.34)
            last_reg_click_i, last_reg_click_t = i, now
            choose_region(i, true, is_dbl or params.auto_play)
            if is_dbl then last_reg_click_i = 0 end
          end
          click = false
        end
      end
    end

    if not busy and gfx.mouse_wheel ~= 0 and hit(bx, tbl_y, bw, rows_vis * row_h) then
      scroll = clamp(scroll - (gfx.mouse_wheel > 0 and 1 or -1), 0, max(0, #regions - rows_vis))
      gfx.mouse_wheel = 0
    end

    local rby = body_y + control_h - btns_h - floor(8 * sc)
    local b_cnt = 7
    local b_w = (bw - (b_cnt - 1) * 5) / b_cnt
    local r_btns = {
      { T("btn_prev_reg"), function() choose_region(chosen - 1, true, params.auto_play) end, #regions > 0 },
      { T("btn_next_reg"), function() choose_region(chosen + 1, true, params.auto_play) end, #regions > 0 },
      { T("btn_all"),      function() push_undo(); for _, rg in ipairs(regions) do rg.on = true end; refresh_calc() end, #regions > 0 },
      { T("btn_none"),     function() push_undo(); for _, rg in ipairs(regions) do rg.on = false end; refresh_calc() end, #regions > 0 },
      { T("btn_reg_tgt"),  function() prompt_region_target(chosen) end, chosen > 0 },
      { T("btn_reg_rst"),  function() if chosen > 0 then push_undo(); regions[chosen].manual_gain = nil; regions[chosen].ui_target = nil; refresh_calc(); set_status("st_reg_reset", C.cyan, regions[chosen].name) end end, chosen > 0 },
      { T("btn_listen"),   function() listen_region(chosen, true) end, chosen > 0 }
    }
    for k, a in ipairs(r_btns) do
      if draw_btn(bx + (k - 1) * (b_w + 5), rby, b_w, btns_h, a[1], C.panel, C.panel_hi, click and not busy, a[3] and not busy, f_top) then
        a[2]()
      end
    end

  else
    -- Pestaña 3: Avanzado
    local col_w = (bw - floor(20 * sc)) / 2
    local rx = bx + col_w + floor(20 * sc)
    local rh = floor(47 * sc)
    draw_slider("silence_db", bx, by, col_w, sc, click, held, not busy)
    draw_slider("gap_sec",    rx, by, col_w, sc, click, held, not busy)
    local qh = floor(29 * sc)
    local y1 = by + rh + floor(4 * sc)
    local rm_lbl = params.ramp_mode == 1 and T("rmode_1") or (params.ramp_mode == 3 and T("rmode_3") or T("rmode_2"))
    if draw_btn(bx, y1, col_w, qh, rm_lbl, C.panel, C.panel_hi, click and not busy, not busy, f_btn, C.line, "hint_rmode") then
      params.ramp_mode = params.ramp_mode % 3 + 1; refresh_calc()
    end
    local sh_lbl = params.env_shape == 2 and T("shape_2") or (params.env_shape == 1 and T("shape_1") or T("shape_0"))
    if draw_btn(rx, y1, col_w, qh, sh_lbl, C.panel, C.panel_hi, click and not busy, not busy, f_btn, C.line, "hint_shape") then
      params.env_shape = (params.env_shape == 0) and 2 or (params.env_shape == 2 and 1 or 0); refresh_calc()
    end
    local y2 = y1 + qh + floor(10 * sc)
    if draw_btn(bx, y2, col_w, qh, params.anchor_edges and T("anchor_on") or T("anchor_off"),
       params.anchor_edges and C.accent_d or C.panel, C.panel_hi, click and not busy, not busy, f_btn, params.anchor_edges and C.accent or C.line, "hint_anchor") then
      params.anchor_edges = not params.anchor_edges; refresh_calc()
    end
    if draw_btn(rx, y2, col_w, qh, params.auto_play and T("autoplay_on") or T("autoplay_off"),
       params.auto_play and C.accent_d or C.panel, C.panel_hi, click and not busy, not busy, f_btn, params.auto_play and C.accent or C.line) then
      params.auto_play = not params.auto_play
    end
    local y3 = y2 + qh + floor(10 * sc)
    if draw_btn(bx, y3, col_w, qh, string.format(T("btn_action_id"), action_id), C.panel, C.panel_hi, click and not busy, not busy, f_btn, C.line, "hint_action_id") then
      prompt_action_id()
    end
    if draw_btn(rx, y3, col_w, qh, T("btn_rescan"), C.panel, C.panel_hi, click and not busy, not busy, f_btn) then
      refresh_regions_list(true)
      set_status("st_regions_upd", C.green_hi, #regions, cached_stats.active_cnt)
    end
    local y4 = y3 + qh + floor(10 * sc)
    local tw3 = (bw - gap * 2) / 3
    if draw_btn(bx, y4, tw3, qh, T("btn_report_con"), C.panel, C.panel_hi, click and not busy, #regions > 0 and not busy, f_btn) then
      export_report_console()
    end
    if draw_btn(bx + tw3 + gap, y4, tw3, qh, T("btn_report_txt"), C.panel, C.panel_hi, click and not busy, #regions > 0 and not busy, f_btn) then
      export_report_file()
    end
    if draw_btn(bx + (tw3 + gap) * 2, y4, tw3, qh, T("btn_reset_auto"), C.accent_d, C.panel_hi, click and not busy, #regions > 0 and not busy, f_btn, C.accent) then
      reset_all_manual()
    end
  end

  -- 6. Pie de acciones
  if busy then
    local prog_w = iw - floor(170 * sc)
    local frac = clamp((scan.pos - 1) / max(1, #scan.targets), 0, 1)
    fill_rect(pad, act_y, prog_w, act_h, C.panel)
    fill_rect(pad, act_y, prog_w * frac, act_h, C.accent, 0.75)
    stroke_rect(pad, act_y, prog_w, act_h, C.accent, 0.9)
    draw_text(pad + 12, act_y + floor(10 * sc), string.format("%d / %d  (%.0f%%)", min(scan.pos, #scan.targets), #scan.targets, frac * 100), C.text, f_btn, true)
    if draw_btn(pad + prog_w + gap, act_y, iw - prog_w - gap, act_h, T("btn_cancel_scan"), C.red, C.red_hi, click, true, f_btn) then
      finish_scan(true, nil)
    end
  elseif preview_tx then
    local bw5 = (iw - gap * 4) / 5
    local ab_lbl = preview_tx.active and T("btn_ab_to_a") or T("btn_ab_to_b")
    if draw_btn(pad, act_y, bw5, act_h, ab_lbl, preview_tx.active and C.accent_d or C.panel_hi, C.panel_hi, click, true, f_btn, C.cyan) then
      toggle_ab()
    end
    if draw_btn(pad + (bw5 + gap), act_y, bw5, act_h, T("btn_listen"), C.panel, C.panel_hi, click, chosen > 0, f_btn) then
      listen_region(chosen, true)
    end
    if draw_btn(pad + (bw5 + gap) * 2, act_y, bw5, act_h, T("btn_reset_auto"), C.accent_d, C.panel_hi, click, true, f_btn, C.accent) then
      reset_all_manual()
    end
    if draw_btn(pad + (bw5 + gap) * 3, act_y, bw5, act_h, T("btn_cancel"), C.red, C.red_hi, click, true, f_btn) then
      if exit_preview(true) then set_status("st_cancelled", C.accent) end
    end
    if draw_btn(pad + (bw5 + gap) * 4, act_y, bw5, act_h, string.format(T("btn_confirm"), cached_stats.active_cnt), C.green, C.green_hi, click, #clusters > 0, f_btn, C.bar_res) then
      commit_changes()
    end
  else
    local bw5 = (iw - gap * 4) / 5
    if draw_btn(pad, act_y, bw5, act_h, T("btn_analyze"), C.accent_d, C.panel_hi, click, #regions > 0, f_btn, C.accent) then
      start_scan()
    end
    if draw_btn(pad + (bw5 + gap), act_y, bw5, act_h, T("btn_auto_lufs"), C.panel, C.panel_hi, click, cached_stats.has_measured, f_btn) then
      auto_detect_target()
    end
    if draw_btn(pad + (bw5 + gap) * 2, act_y, bw5, act_h, T("btn_reset_auto"), C.panel, C.panel_hi, click, cached_stats.has_measured, f_btn) then
      reset_all_manual()
    end
    if draw_btn(pad + (bw5 + gap) * 3, act_y, bw5, act_h, T("btn_preview"), C.panel, C.panel_hi, click, cached_stats.has_measured and #clusters > 0, f_btn, C.cyan) then
      enter_preview()
    end
    if draw_btn(pad + (bw5 + gap) * 4, act_y, bw5, act_h, T("btn_apply"), C.green, C.green_hi, click, cached_stats.has_measured and #clusters > 0, f_btn, C.bar_res) then
      commit_changes()
    end
  end

  -- 7. Barra de estado y pista contextual
  local sy = act_y + act_h + floor(7 * sc)
  draw_text(pad, sy, shorten(status_text, iw), status_col, max(10, floor(12 * sc)), true)
  if ui.hint then
    draw_text(pad, sy + floor(15 * sc), shorten(ui.hint, iw), C.muted, max(9, floor(10.5 * sc)), false)
  end

  last_cap = cap
end

-- === PERSISTENCIA DE VENTANA Y LOOP PRINCIPAL ===
local function save_window(force)
  if last_win.w >= 480 and last_win.h >= 400 and last_win.x and last_win.y then
    local s = string.format("%d,%d,%d,%d,%d", floor(last_win.dock or 0), floor(last_win.x), floor(last_win.y), floor(last_win.w), floor(last_win.h))
    if s ~= last_win_str and (force or r.time_precise() - last_win_save_t > 0.35) then
      r.SetExtState(EXT_SECTION, "win_state_v1", s, true)
      last_win_str = s
      last_win_save_t = r.time_precise()
    end
  end
end

local function load_window()
  local str = r.GetExtState(EXT_SECTION, "win_state_v1") or ""
  local d, x, y, w, h = str:match("^(%-?%d+),(%-?%d+),(%-?%d+),(%d+),(%d+)$")
  d, x, y, w, h = tonumber(d), tonumber(x), tonumber(y), tonumber(w), tonumber(h)
  if d and x and y and w and h and w >= 560 and h >= 470 and w <= 16000 and h <= 16000 then
    last_win = { dock = d, x = x, y = y, w = w, h = h }
  end
end

local function on_exit()
  save_window(true)
  if scan then finish_scan(true, nil) end
  if preview_tx and preview_tx.active then
    exit_preview(true)
  end
end

local function loop()
  if ui.pending_manual_reopen and r.time_precise() >= ui.pending_manual_reopen then
    ui.pending_manual_reopen = nil
    launch_manual_script()
  end

  local ext_l = r.GetExtState(EXT_SECTION, "lang")
  if (ext_l == "es" or ext_l == "en") and ext_l ~= lang then lang = ext_l end

  local key = gfx.getchar()
  if key < 0 then return end

  if key == 27 then
    if ui.manual_overlay then ui.manual_overlay = false
    elseif scan then finish_scan(true, nil)
    elseif preview_tx then if exit_preview(true) then set_status("st_cancelled", C.accent) end
    else return end
  elseif key == 32 and not scan and same_project() then
    r.Main_OnCommand(40044, 0)
  elseif key == 13 and not ui.manual_overlay and not scan and cached_stats.has_measured and #clusters > 0 then
    commit_changes()
  elseif key == 26 and not scan then
    pop_undo()
  end

  local w, h = gfx.w, gfx.h
  if w >= 560 and h >= 470 then
    local d, wx, wy = gfx.dock(-1, 0, 0, 0, 0)
    last_win = { dock = d or 0, x = wx, y = wy, w = w, h = h }
    save_window(false)
  end

  if (gfx.mouse_cap & 1) == 0 then
    if active_node and node_pushed_undo and not node_drag_moved and #undo_stack > 0 then
      table.remove(undo_stack)
    end
    active_slider = nil
    active_line = nil
    active_node = nil
    node_drag_moved = false
    node_pushed_undo = false
    drag_g_range = nil
  end

  -- Detección discreta de cambios externos en regiones
  if not scan and r.time_precise() - ui.last_region_poll > 0.75 then
    ui.last_region_poll = r.time_precise()
    if same_project() then
      local _, sig = read_project_regions()
      if sig ~= region_sig and not ui.regions_stale then
        ui.regions_stale = true
        set_status("st_regions_chg", C.accent)
      end
    end
  end

  -- Avanzar escaneo no bloqueante (1 región por ciclo)
  if scan then step_scan() end

  -- Actualizar vista previa en tiempo real al mover controles
  if preview_dirty and preview_tx and preview_tx.active and r.time_precise() - preview_last_write > 0.10 then
    apply_preview_points()
  end

  draw()
  gfx.mouse_wheel = 0
  gfx.update()
  r.defer(loop)
end

-- === INICIO ===
if selected_preset > 0 and presets[selected_preset] then
  apply_preset(selected_preset, true)
end

load_window()
if last_win.x and last_win.y then
  gfx.init("PULSE | Master Region Leveler v1.1 | ParanoidAudio", last_win.w, last_win.h, last_win.dock, last_win.x, last_win.y)
else
  gfx.init("PULSE | Master Region Leveler v | ParanoidAudio", last_win.w, last_win.h, last_win.dock)
end

refresh_regions_list(false)
if #regions > 0 then
  set_status("st_init", C.muted, #regions)
else
  set_status("st_no_regions", C.accent)
end

r.atexit(on_exit)
loop()