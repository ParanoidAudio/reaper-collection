# AFTERGLOW 4 — Warm Memory Reed Studio
**Versión 4.0 | Instrumento JSFX para REAPER (Estéreo)**

[English](README.md) | **Español**  
[![Apoyar en Ko-fi](https://img.shields.io/badge/Apoyar-Ko--fi-FF5E5B?style=flat-square&logo=ko-fi&logoColor=white)](https://ko-fi.com/paranoidaudio)

<p align="center">
  <img src="../images/Afterglow.png" alt="AFTERGLOW 4 — Warm Memory Reed Studio" width="850">
</p>

---

**AFTERGLOW 4** es un sintetizador JSFX estéreo de latencia cero diseñado de forma nativa para REAPER, especializado en lengüetas cálidas y teclados de carácter orgánico. Incorpora 28 motores de síntesis en tiempo real, hasta 4 capas simultáneas (`Single`, `Dual` y `XY Quad` con morfing bilineal), 288 presets de fábrica calibrados en 33 bancos, etapas opcionales de coloración (`Cinta`, `Resonancia` cromática de 12 bandas y `Nube granular`), además de eco estéreo y reverb FDN integrados con interfaz escalable bilingüe (`EN` / `ES`).

---

## Instalación y Requisitos

### Requisitos
- **DAW:** REAPER (Windows, macOS o Linux) con soporte JSFX estándar.
- **Dependencias:** Ninguna. Síntesis EEL2 pura en tiempo real sin muestras de audio externas ni librerías de terceros.
- **Entradas / Salidas:** Entrada MIDI (`in_pin:none`) → Salida de audio estéreo (`Left`, `Right`).

### Instalación paso a paso
1. Descarga y descomprime el archivo `Afterglow_v4_0.jsfx`.
2. En REAPER, ve a **Options → Show REAPER resource path in explorer/finder...**
3. Abre la carpeta `Effects` (puedes colocarlo en una subcarpeta como `Effects/Instruments/`).
4. Copia `Afterglow_v4_0.jsfx` dentro de esa carpeta.
5. En REAPER, abre el **FX Browser**, pulsa **F5** (o vuelve a escanear plugins) y busca `AFTERGLOW 4`.
6. Insértalo en una pista armada para grabación MIDI con monitoreo activado.

---

## Flujo de Señal y Trabajo

```text
Entrada MIDI (Canales 1-16: Notas, Pitch Bend +/-2 st, CC1*, CC11, CC64, CC120/123)
   │
   ▼
[ 28 Motores de Síntesis ] ─► Capas: Single (16v) | Dual (32v) | XY Quad (64v)
   │                          Morfing bilineal (Morf X / Morf Y, suavizado 22 ms)
   ▼
[ Escalado Polifónico ] + [ Compensación de Patch (slider28, calibrado por preset) ]
   │
   ▼
[ Coloración Opcional ] ───► Resonancia (12 bandas C3-B3) ─► Cinta (Wow/Flutter/Sat) ─► Nube Granular (3 Hann)
   │
   ▼
[ Tono (LPF 1 polo) ] ─────► [ Eco Estéreo Cruzado (173/239 ms) ] ──► [ Reverb FDN 4 líneas ]
   │
   ▼
[ Ajuste Maestro (Fijo) ] ─► [ Limitador Pico Muestra (+/-0.90) ] ──► Salida Estéreo (L / R)
```
*\*La rueda de modulación CC1 aplica vibrato (4.8 Hz) y trémolo en los modelos 14–27.*

---

## Funciones Clave

- **28 Motores de Síntesis en Tiempo Real (`0–27`):**
  - *Familia 1 (`0–13`):* Modelos armónicos clásicos (Chebyshev) con suboctava cálida y capa senoidal de aire (`Reed Keys` a `Reed Brass`).
  - *Familia 2 (`14–27`):* Modelos de lengüetas y tubos con ruido de aliento paso-banda, formantes y expresión por CC1 (`Hall Reed Soft` a `Evening Reed`).
- **Motor Multicapa y Pad XY:** Alterna entre `Single` (16 voces), `Dual` (32 voces, A↔B) y `XY Quad` (64 voces, A/B/C/D) con mezcla bilineal continua en tiempo real.
- **288 Presets de Fábrica (33 Bancos):** 168 presets `Single` (28 bancos por modelo × 6 variaciones) y 120 presets `Dual` / `XY Quad` (5 bancos de mezclas × 24 presets), cada uno con su `Compensación de patch` calibrada.
- **`Ajuste maestro` fijo:** El nivel de salida permanece intacto al cambiar presets o usar `INIT`, `A/B` y `VOLVER`.
- **Interfaz Bilingüe y Persistencia Retrocompatible:** Cambio instantáneo `EN` / `ES` en la barra de pestañas; `@serialize` guarda idioma, pestaña activa, visibilidad de parámetros del host, `VOLVER` y `FIJAR A` sin romper proyectos v4.0 previos.

---

## Resumen de Controles Principales

| Pestaña / Sección | Controles Principales |
| :--- | :--- |
| **Barra Superior** | Navegación `<` / `>`, menú de 33 bancos, `FIJAR A`, `A/B`, `VOLVER`, `PANICO`, `INIT` |
| **INSTRUMENTO** | `Ataque`, `Relajación`, `Calidez`, `Teclas`, `Aire`, `Deriva` |
| **ESPACIO / TONO** | `Chorus`, `Amplitud`, `Sala`, `Tamaño sala`, `Tono` |
| **MODELO / HALO** | `Modelo` (Capa A), `Halo`, `Textura`, `Cuerpo`, `Decaimiento`, `Eco` |
| **CAPAS / XY** | `Capas` (`Single`/`Dual`/`XY Quad`), `Modelo B/C/D`, `Pad XY` (`Morf X`/`Y`), `Cinta`, `Resonancia`, `Nube granular` |
| **Barra Inferior** | Medidor `OUTPUT / PEAK`, indicador `LIMIT`, fader fijo `Ajuste maestro` |
| **? AYUDA y Visor** | Botón `SOLO FOCUS` (acorta envolventes/espacio para líneas solistas), `HOST PARAMS`, `? AYUDA`, `EN` / `ES` |

---

## Atajos e Interacción

- **Arrastre vertical (knobs) / horizontal (Ajuste maestro):** Ajusta el parámetro.
- **`Ctrl` + Arrastre:** Ajuste fino (`5×` mayor precisión).
- **Rueda del ratón:** Incrementos escalonados (`Ctrl` + rueda = 1 paso mínimo).
- **Clic derecho sobre cualquier control:** Restaura el valor por defecto.
- **Pad XY (`CAPAS / XY`):** Arrastra horizontalmente (`Morf X`) y verticalmente (`Morf Y`, activo en `XY Quad`).
- **Detener transporte del host:** Silencia automáticamente todas las voces activas.

---

## Notas Técnicas y Precauciones

- **Latencia (PDC):** `0 muestras`.
- **Limitador de pico de muestra (no True Peak):** Techo fijo en `±0.90` (`≈ -0.915 dBFS`) sin *lookahead*. Protege el margen interno, pero no garantiza cumplimiento de estándares True Peak (`dBTP`) ni LUFS.
- **Medidor de salida:** Mide pico de muestra (caída de `200 ms`), no RMS ni sonoridad LUFS.
- **Reverb FDN sintética (sin IRs):** Red ortogonal de 4 líneas con 2 difusores allpass. Evita automatizar `Tamaño sala` durante reproducción continua, ya que recalcular las líneas reinicia los búferes de reverb y eco.
- **Rueda de modulación (CC1):** Activa en modelos `14–27`; sin efecto audible en modelos `0–13`.
- **Consumo de CPU en `XY Quad`:** Usar hasta 64 voces simultáneas junto con `Resonancia`, `Cinta` y `Nube granular` incrementa la carga de CPU; vigila el rendimiento en acordes densos con pedal de sustain.