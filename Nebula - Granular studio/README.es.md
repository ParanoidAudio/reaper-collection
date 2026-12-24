# NEBULA — Granular Studio (JSFX para REAPER)

[English](README.md) | **Español**

[![Support](https://img.shields.io/badge/Support-Donate-f5b84d?style=flat-square)](https://ko-fi.com/ParanoidAudio)

<p align="center">
  <img src="../images/Nebula.png" alt="NEBULA — Granular Studio" width="850">
</p>

**NEBULA** es un procesador granular estéreo en tiempo real para REAPER con motor de 4 granos solapados con ventana Hann, modo **Freeze** (congelación de historial), visor gráfico en vivo **Campo Granular**, comparación **A/B**, 18 presets de fábrica, interfaz bilingüe **ES / EN** y manual rápido integrado (`? MANUAL`).

---

## Instalación

1. En REAPER, ve a **Options > Show REAPER resource path in explorer/finder**.
2. Copia `Nebula.jsfx` dentro de la carpeta `Effects/` (por ejemplo, `Effects/TuColeccion/Nebula.jsfx`).
3. Abre la ventana **FX** de cualquier pista o envío auxiliar, pulsa **F5** (si ya estaba abierta) y busca `NEBULA - Granular Studio` en la categoría **JS**.

> No requiere extensiones externas ni librerías adicionales.

---

## Flujo de señal

```text
Entrada Estéreo (L / R)
  └─> 1. Búfer Circular de Historial (1,048,576 muestras · ~21.8 s a 48 kHz)
       ├─> Modo En vivo: grabación continua con limpieza automática al saltar en el transporte
       └─> Modo Congelar (Freeze): pasa a ARMADO hasta reunir audio y luego a CONGELADO
  └─> 2. Motor de 4 Granos Solapados (Ventana Hann interpolada)
       ├─> Posición (10–2000 ms), Dispersión (0–650 ms) y Tamaño de Grano (30–240 ms)
       ├─> Tono (±12 st), Deriva (0–50 cent), Reversa (0–100%), Apertura L/R y Movimiento
       └─> Visualización DSP real de los 4 carriles (G1–G4) en Campo Granular
  └─> 3. Modelado Tonal, Estéreo y Salida
       ├─> Filtros Pasa-Altos (20–1500 Hz) y Pasa-Bajos (500–18000 Hz) de 1 polo
       ├─> Anchura Mid/Side (0–150%), Mezcla Seco/Efecto (0–100%) y Salida (-24 a +6 dB)
       └─> Medidores de pico en tiempo real: IN, WET y OUT