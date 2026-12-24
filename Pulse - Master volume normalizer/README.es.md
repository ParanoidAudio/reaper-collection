# PULSE — Master Region Leveler v1.1 (ReaScript para REAPER)

[English](README.md) | **Español**

[![Support](https://img.shields.io/badge/Support-Donate-f5b84d?style=flat-square)](https://ko-fi.com/ParanoidAudio)

**PULSE** es un auto-nivelador no destructivo de regiones del Master para REAPER basado en medición nativa mediante *Dry Run Render* (sin exportar archivos), con visor interactivo de sonoridad y ganancia, vista previa **A/B** reversible, protección de techo de picos, interfaz bilingüe **ES / EN** y manual rápido redimensionable.

---

## Instalación

1. En REAPER (**6.30+** requerido), ve a **Options > Show REAPER resource path in explorer/finder**.
2. Copia `Pulse_Master_Region_Leveler_v1_1.lua` dentro de la carpeta `Scripts/` (por ejemplo, `Scripts/TuColeccion/Pulse_Master_Region_Leveler_v1_1.lua`).
3. Abre **Actions > Show action list...**, pulsa **New action... > Load ReaScript...**, selecciona `Pulse_Master_Region_Leveler_v1_1.lua` y pulsa **Run**.

> No requiere SWS Extension ni ReaImGui.

---

## Flujo de trabajo

```text
Regiones del proyecto (Intro, Verso, Coro... etiquetas opcionales [valor])
  └─> 1. Analizar (Dry Run Render nativo — Acción 42441, sin exportar audio)
       ├─> Respalda en memoria y restaura la envolvente previa al terminar
       └─> Mide LUFS-I / RMS-I, Peak y True Peak en cada región activa
  └─> 2. Ajustar en visor interactivo y 3 pestañas
       ├─> Arrastra Objetivo LUFS (verde punteada) o Techo de pico (roja)
       ├─> Arrastra nodos cian para ajuste manual en dB (pasan a dorado)
       └─> Configura Pre-FX / Post-FX, Dirección, Intensidad, Máx ±dB y Rampas
  └─> 3. Vista Previa A/B reversible ──> Confirmar
       ├─> Pide confirmación si existe automatización previa en los tramos activos
       ├─> Alterna A (Original) / B (Preview) sin dejar Undo abierto
       └─> Confirmar escribe un único bloque deshacible con Ctrl+Z