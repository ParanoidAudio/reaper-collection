# MOSAIC — Microloop Studio (JSFX para REAPER)

[English](README.md) | **Español**

[![Support](https://img.shields.io/badge/Support-Donate-f5b84d?style=flat-square)](https://ko-fi.com/ParanoidAudio)

**MOSAIC** es un procesador estéreo de microloops y repeticiones rítmicas en tiempo real para REAPER con captura automática o manual (**Hold**), sincronización al tempo, lectura en reversa o alternada, transposición de velocidad, visor en vivo de forma de onda y patrón, comparación **A/B**, 18 presets de fábrica, interfaz bilingüe **ES / EN** y manual rápido integrado (`? MANUAL`).

---

## Instalación

1. En REAPER, ve a **Options > Show REAPER resource path in explorer/finder**.
2. Copia `Mosaic.jsfx` dentro de la carpeta `Effects/` (por ejemplo, `Effects/TuColeccion/Mosaic.jsfx`).
3. Abre la ventana **FX** de cualquier pista o envío auxiliar, pulsa **F5** (si ya estaba abierta) y busca `MOSAIC - Microloop Studio` en la categoría **JS**.

> No requiere extensiones externas ni librerías adicionales.

---

## Flujo de señal

```text
Entrada Estéreo (L / R)
  └─> 1. Búfer Circular de Captura (1,048,576 muestras · ~21.8 s a 48 kHz)
       ├─> Modo Auto: captura ciclos según Longitud/Tempo, Repeticiones y Pausa (Rest)
       └─> Modo Manual: retiene y repite el fragmento mientras Hold esté activo
  └─> 2. Motor de Microloop y Reproducción
       ├─> Sincronización al BPM (8 divisiones) o Longitud libre (20–2000 ms)
       ├─> Dirección (Adelante, Reversa, Alterna), Velocidad (±12 st), Puerta (Gate) y Fundido (Fade)
       └─> Visor en vivo con forma de onda real del búfer y cuadrícula de patrón/repetición activa
  └─> 3. Estéreo, Mezcla y Salida
       ├─> Anchura Mid/Side (0–150%), Mezcla Seco/Efecto (0–100%) y Salida (-24 a +6 dB)
       └─> Medidores de pico en tiempo real: IN, WET y OUT
```

---

## Características principales

- **Captura automática y manual (`Auto` / `Manual` + `Hold`)**: Dispara ciclos rítmicos automáticos con pausas configurables o congela al instante un microloop en vivo mediante el interruptor **Hold** (automatizable desde REAPER).
- **Visor Captura / Repetición en tiempo real**: Grafica la forma de onda real del audio capturado o del historial reciente junto a un secuenciador visual que indica la dirección (`>` / `<`), el porcentaje de **Gate** y la repetición activa.
- **Sincronización musical y control creativo**: Elige entre 8 divisiones relativas al tempo del proyecto (`1/16` a `1/1`, puntillos y tresillos) o longitud libre en milisegundos, con fundidos cosenoidales suaves (`Fade`) que evitan clics en los bordes.
- **18 presets de fábrica**: Desde repeticiones sutiles y *stutters* rítmicos (`Soft Repeat`, `Glitch Eighth`, `Sixteenth Stutter`, `Triplet Breakdown`) hasta texturas invertidas, *slow motion* y envíos auxiliares (`Reverse Tiles`, `Mirror Loop`, `Octave Scatter`, `Slow Motion`, `Aux Mosaic Wall`, `Live Hold Pad`, entre otros).
- **Comparación A/B, Undo y Variar**: Guarda una referencia con **MEM A**, alterna al instante con **A/B**, deshaz el último cambio con **UNDO**, muta la longitud con **VARIAR** o reinicia con **INIT** (incluyendo Mezcla a `0%`).
- **Controles de salida siempre visibles**: Los medidores de pico (`IN`, `WET`, `OUT`) y los faders de **Mezcla** y **Salida** permanecen fijos en la barra inferior en todas las pestañas.
- **Interfaz bilingüe ES / EN y manual integrado**: Cambia de idioma en un clic desde la cabecera (se guarda junto con el estado del plugin) y consulta el manual rápido de 3 páginas mediante **`? MANUAL`**.

---

## Atajos y controles de ratón

| Entrada | Acción |
| :--- | :--- |
| Arrastrar verticalmente en knob | Ajustar parámetro |
| Arrastrar horizontalmente en fader | Ajustar **Mezcla** o **Salida** en la barra inferior |
| `Ctrl` + arrastrar | Ajuste fino de precisión |
| Rueda del ratón sobre control | Ajuste incremental (`Ctrl` + rueda: paso mínimo) |
| Clic derecho en knob / fader / botón | Restaurar el parámetro a su valor inicial |
| Clic en controles discretos (`Mode`, `Hold`, `Sync`, `Division`, `Direction`) | Alternar estado o abrir menú de selección |
| `Esc` | Cerrar el manual integrado (`? MANUAL`) y volver a la pestaña previa |

---

## Requisitos y compatibilidad

- **REAPER**: Compatible con cualquier versión moderna de REAPER con soporte JSFX estándar.
- **Dependencias**: Ninguna.
- **Nota para pistas Aux / Send**: Utiliza el preset `Aux Mosaic Wall` o ajusta **Mezcla** al `100%` y **Salida** alrededor de `-5 dB`.
- **Nota sobre medidores**: Los medidores `IN`, `WET` y `OUT` muestran nivel de pico instantáneo con decaimiento suave (no LUFS).