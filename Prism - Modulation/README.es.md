# PRISM — Estudio de Modulación (JSFX para REAPER)

[English](README.md) | **Español**

[![Apoyar](https://img.shields.io/badge/Apoyar-Donar-8acce3?style=flat-square)](https://ko-fi.com/ParanoidAudio)

**PRISM** es un procesador estéreo de modulación de latencia cero para REAPER con interpolación Cubic Hermite de 4 puntos, arquitectura multivoz (1 a 4 voces), LFO multiforma (Seno, Triángulo, Orgánica), calidez analógica BBD en el bus wet y control estéreo Mid/Side con filtro Graves mono de 12 dB/oct — con interfaz bilingüe integrada **EN / ES**.

---

## Instalación

1. En REAPER, abre **Options > Show REAPER resource path in explorer/finder**.
2. Copia `Prism.jsfx` dentro de la carpeta `Effects/` (por ejemplo, `Effects/TuColeccion/Prism.jsfx`).
3. Reinicia REAPER o pulsa **F5** en el explorador de FX y busca `PRISM`.

---

## Flujo de señal

```text
Entrada (L/R)
  └─> Suma de Feedback (Soft-Clipping, -80% a +80%)
       └─> Retardo Multi-Tap Cubic Hermite 4-pt (1–4 Voces, LFO + Desfase)
            └─> Pasa-altos Wet (20–1500 Hz) ──> Pasa-bajos Wet (500–18000 Hz)
                 ├─> Retorno de Feedback (Soft-Clipping)
                 └─> Saturador Analógico BBD Warmth (Solo Bus Wet)
                      └─> Codificación Mid/Side
                           ├─> Side: Anchura (0%–200%) ──> Graves mono HPF (12 dB/oct)
                           └─> Mid:  Directo
                      └─> Decodificación Mid/Side
                           └─> Mezcla Dry/Wet ──> Salida ──> Medidores de Pico y Visor
```

---

## Características destacadas

* **Latencia cero (0 muestras PDC)** con suavizado libre de clics en todos los controles.
* **Chorus, Flanger y Vibrato** en un mismo motor de estudio.
* **Campo de modulación interactivo**: arrastra directamente sobre el gráfico para ajustar **Velocidad (X)** y **Profundidad (Y)**.
* **Visor de Voces en vivo (L / R)** y detección automática de modo (`CHORUS`, `FLANGER`, `VIBRATO`).
* **18 presets de fábrica**, comparación A/B, Volver (Undo), macro Variar y selector de idioma **EN / ES** persistente.

---

## Documentación

* [PRISM v2.7 Manual de Usuario (ES)](PRISM%20v2.7%20Manual%20de%20Usuario%20(ES).pdf)
* [PRISM v2.7 User Manual (EN)](PRISM%20v2.7%20User%20Manual%20(EN).pdf)