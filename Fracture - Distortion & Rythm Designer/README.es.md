# FRACTURE — Diseñador de Distorsión y Ritmo
**v1.1.1 Chaos Edition** | Plugin JSFX Estéreo para **REAPER**

[English](README.md) | **Español**

[![Apoyar en Ko-fi](https://img.shields.io/badge/Apoyar-Ko--fi-FF5E5B?style=flat-square&logo=ko-fi&logoColor=white)](https://ko-fi.com/ParanoidAudio)

<p align="center">
  <img src="../images/Fracture.png" alt="FRACTURE — Distortion & Rhythm Designer" width="850">
</p>

---

## Descripción general

**Fracture** es un diseñador estéreo de distorsión multietapa y ritmo sincronizado al tempo desarrollado de forma nativa en JSFX para REAPER. Combina nueve modelos de saturación no lineal, distorsión de banda completa o multibanda de 3 bandas, sobremuestreo FIR (hasta 8x), coloración sintética de amplificador y gabinete, drive dinámico, feedback fuzz acotado, reducción de bits/muestreo y un secuenciador glitch de 16 pasos con 16 acciones de manipulación en tiempo real, disparos por transitorios o MIDI, morph de patrones y 160 presets de fábrica distribuidos en 20 bancos.

---

## Instalación y requisitos

### Requisitos
- **DAW:** REAPER (cualquier versión moderna con soporte JSFX estándar).
- **Dependencias:** Ninguna (100% EEL2/JSFX nativo; no requiere librerías externas ni scripts Lua adicionales).
- **Audio E/S:** Estéreo (entradas y salidas `Left` / `Right`).
- **MIDI (Opcional):** Envío estándar de notas MIDI (Note-On) a la pista para disparar acciones rítmicas (notas `36–43`).

### Instalación paso a paso
1. Descarga o descomprime el archivo `Fracture.jsfx`.
2. En REAPER, abre **Options → Show REAPER resource path in explorer/finder** (Opciones → Mostrar ruta de recursos de REAPER).
3. Abre la carpeta `Effects` (puedes colocarlo directamente ahí o en una subcarpeta personalizada como `Effects/Distortion/`).
4. Copia `Fracture.jsfx` dentro de esa carpeta.
5. En el **FX Browser** de REAPER, pulsa `F5` (o reinicia REAPER) para actualizar la lista de plugins.
6. Busca **`Fracture`** e insértalo en cualquier pista o bus estéreo.

---

## Diagrama de flujo de señal y trabajo

```text
Entrada Estéreo (L/R)
  │
  ├──[Ruta Seca]──────────────────────────────────► Alineación (16 muestras si FIR OS > Off) ┐
  │                                                                                         │
  └──[Ruta Wet]──► Ganancia Entrada ──► Pre HP ──► Puerta de Ruido (Umbral / Profundidad)   │
                     │                                                                      │
                     ├──► Seguidor Envolvente (Rápida/Lenta) ──► Drive Dinámico / Disparo   │
                     │                                                                      │
                     ▼                                                                      │
                  Color Amp (EQ + Ganancia) ◄── Feedback Fuzz Acotado                       │
                     │                                                                      │
                     ▼                                                                      │
                  Distorsión (9 Modelos | Banda Completa o 3 Bandas | FIR OS Off/2x/4x/8x)  │
                     │                                                                      │
                     ▼                                                                      │
                  Foco Espectral ──► Gabinete Sintético ──► Filtro DC                       │
                     │                                                                      │
                     ▼                                                                      │
                  Prof. Bits y Ret. Muestra ──► Tono LP ──► Nivel Auto (RMS + Ajuste)       │
                     │                                                                      │
                     ▼                                                                      │
                  Ancho Estéreo (M/S) ──► Búfer de Historial (~21.8 s a 48 kHz)             │
                     │                                                                      │
                     ▼                                                                      │
                  Lab Ritmo (16 Pasos) y Disparos Caos (Transitorio / MIDI / Morph)         │
                     │                     (Mezcla Ritmo y Pan Ritmo)                       │
                     ▼                                                                      │
                  Mezcla Global (Dry/Wet) ◄─────────────────────────────────────────────────┘
                     │
                     ▼
                  Salida (dB) ──► Fade Inicio (Coseno) ──► Protec. Picos (-1 dBFS) ──► Salida (L/R)
```

---

## Funciones clave y controles principales

### Barra superior y barra maestra persistente (Interfaz escalable `1000 × 700`)
- **Navegador de presets:** Botones `<`, menú desplegable y `>` para recorrer **160 presets de fábrica** agrupados en **20 bancos temáticos** (Saturación, Shoegaze, Voces, Digital/Lo-Fi, Glitch, Puertas, Cinta, Amp/Gabinete, Bajo, Dinámica, Industrial, Compases Impares, Disparos por Transitorios/MIDI, Caos Cinemático y Color Espectral).
- **Utilidades de flujo:** Comparación `FIJAR A` / `A/B`, `VOLVER` (Deshacer), `VARIAR` (variación musical sobre el banco actual), `INIT`, `? MANUAL` (guía rápida integrada) y selector de idioma en vivo `ES` / `EN`.
- **Barra maestra:** Medidores de pico `IN`, `WET` y `OUT` en dB siempre visibles junto a los faders horizontales de **Mezcla global (%)** y **Salida (dB)**.
- **Control con ratón:** Arrastre vertical en perillas (`Ctrl` o `Shift` + arrastre para ajuste fino), rueda del ratón por pasos y **clic derecho** para restablecer cualquier perilla o fader a su valor inicial.

### 1. DISTORSION
- **9 modelos de saturación:** `Limpio`, `Bulbo`, `Cinta`, `Clip duro`, `Fuzz`, `Pliegue`, `Asimétrico`, `Rectificador` y `Digital`.
- **Moldeado principal:** `Drive` (`0–48 dB`), `Sesgo` (`-100 a 100%`), `Tono LP` (`500–20000 Hz`), `Entrada` (`-24 a 12 dB`), `Pre HP` (`20–2000 Hz`), `Puerta ruido` (`-90 a -20 dB`), `Prof. puerta` (`0–100%`), `Nivel auto` y `Protec. picos` (limitador de picos de muestra a `-1 dBFS`).

### 2. MULTIBANDA
- **División en 3 bandas:** Alterna entre `Banda completa` y `3 bandas` con frecuencias de `Cruce graves` (`80–1000 Hz`) y `Cruce agudos` (`1500–8000 Hz`), más compensaciones independientes de drive para `Graves`, `Medios` y `Agudos` (`-24 a +24 dB`).
- **Lo-Fi y estéreo:** `Prof. bits` (`4–24` bits), `Ret. muestra` (`1–32` muestras) y `Ancho estéreo` M/S (`0–200%`).

### 3. LAB RITMO
- **Secuenciador sincronizado al tempo:** 11 divisiones (`1/4` a `1/64`, tresillos y puntillos), 7 longitudes de patrón (`4, 5, 6, 7, 8, 12, 16` pasos), `Repeticiones` (`2–8`), `Ciclo útil` (`10–100%`), `Mezcla ritmo` (`0–100%`), `Fundido` (`0.5–20 ms`), `Probabilidad` determinista (`0–100%`), `Swing` (`0–65%`), `Pitch rep.` (`-12 a +12 st`) y `Rep. en vivo` automatizable.
- **16 acciones por paso:** `Pasar`, `Gate`, `Silenciar`, `Repetir`, `Reversa`, `Lento`, `Octava`, `Subida`, `Decaimiento`, `Trémolo`, `Pingpong`, `Parada cinta`, `Acelerar`, `Rep. reversa`, `Dispersar` y `Micro loop`. Clic izquierdo cicla acciones; clic derecho abre el menú completo.

### 4. AMP / COLOR
- **Sobremuestreo FIR:** `Apagado`, `2x`, `4x` y `8x` con ventana Blackman en la etapa no lineal (`16 muestras` de latencia PDC cuando está activo, con ruta seca alineada).
- **Coloración y dinámica:** `Color amp` (4 perfiles de EQ/ganancia), `Gabinete` sintético (5 perfiles de filtro), `Drive dinámico` (`-100 a +100%`), `Feedback fuzz` acotado por envolvente (`0–80%`), `Foco espectral` (`0–100%` en `100–10000 Hz`), `Fade inicio` (`0–200 ms`) y `Ajuste nivel auto` (`-12 a +6 dB`).

### 5. CAOS / DISPARO
- **Disparos one-shot:** Activa acciones rítmicas por `Transitorio` de audio, `MIDI` o `Ambos`, con `Sensibilidad` (`0–100%`), `Duración disparo` (`1/16` a `1 compás 4/4`) y `Canal MIDI` (`0=todos`, `1–16`). Las notas MIDI `36–43` disparan *Repetir, Gate, Silenciar, Reversa, Lento, Octava, Parada cinta* y *Dispersar*.
- **Morph de patrón y paneo:** `Morph patrón` determinista (`0–100%`) contra 8 plantillas integradas de `Patrón B`, además de `Pan ritmo` alternado (`0–100%`).

### 6. SALIDA / USUARIO
- **Bancos de usuario:** 4 ranuras de presets de usuario por instancia (`Guardar usuario` / `Cargar usuario`) guardadas directamente en el proyecto de REAPER.
- **Utilidades:** `Bypass ritmo` en un clic y botón `Parámetros host` para mostrar u ocultar los deslizadores nativos de REAPER.