# ORBIT — Stereo Delay v2.1 (JSFX para REAPER)

[English](README.md) | **Español**

[![Support](https://img.shields.io/badge/Support-Donate-38b6f5?style=flat-square)](https://ko-fi.com/ParanoidAudio)

<p align="center">
  <img src="../images/Orbit.png" alt="ORBIT — Stereo Delay" width="850">
</p>

**ORBIT** es un plugin JSFX independiente de delay estéreo y ping-pong para REAPER sin dependencias externas. Combina enrutamiento estéreo/ping-pong real (`Izq. primero`, `Der. primero` o `Estereo`), sincronización al tempo, *ducking*, modulación LFO en cuadratura, saturación suave tipo cinta en la realimentación, 48 presets integrados, un Mapa de Ecos interactivo, interfaz bilingüe **ES / EN** y manual rápido integrado.

---

## Instalación

1. En REAPER, ve a **Options > Show REAPER resource path in explorer/finder**.
2. Copia `Orbit.jsfx` dentro de la carpeta `Effects/` (por ejemplo, `Effects/TuColeccion/Orbit.jsfx`).
3. Abre el navegador de FX en REAPER, pulsa **F5** para actualizar y carga **JS: ORBIT - Stereo Delay**.

> No requiere SWS Extension ni ReaImGui.

---

## Flujo de señal

```text
Entrada Estéreo (L/R)
  ├─> Enrutador Ping Start (Izq. primero / Der. primero / Estereo)
  ├─> Doble Buffer Circular (20–4000 ms o Sync Tempo) + LFO Motion en cuadratura
  ├─> Lazo Feedback (0–85%): Low-Pass ──> Matriz Cross (0–100%) ──> Saturación Tape
  ├─> Moldeado Wet: High-Pass ──> Anchura Mid/Side (0–150%) ──> Ducking dinámico
  └─> Mezcla Dry/Wet (0–100%) ──> Ganancia Output (-24 a +6 dB) ──> Limitador (-0.9 dBFS)
```

---

## Características principales

- **Ping-Pong Real y Stereo Motion**: Elige el lado de inicio del primer eco (`Izq. primero`, `Der. primero` o `Estereo`) y transiciona de estéreo independiente (`Cross 0%`) a ping-pong completo (`Cross 100%`).
- **48 Presets integrados**: Organizados en 6 categorías (*Original v2.0*, *Stereo Motion*, *Crystal*, *Velvet*, *Cassette* y *Liminal*) con slaps vocales, divisiones con puntillo/tresillo, ecos de cinta, *ducked leads* y envíos auxiliares al 100% wet.
- **Mapa de Ecos interactivo y Pulso de Prueba**: Visualiza los rebotes L/R y su decaimiento en tiempo real, muestra lecturas de intervalo, cross, ducking y limitador, e incluye `LIMPIAR` (vacía el buffer) y `PROBAR` (pulso de 440 Hz en ping-pong).
- **Herramientas de flujo de trabajo**: Comparación `GUARD. A` / `A/B`, `UNDO` (revierte el último cambio), `VARIAR` (variación sutil de Time, Feedback, Cross y Duck), `INIT` (restaura valores iniciales incluyendo `Mix 0%`) y botón `PARAMS HOST`.
- **Protección integrada**: Realimentación limitada al `85%`, protección contra muestras inválidas y limitador de seguridad a `-0.9 dBFS`.
- **Interfaz bilingüe y Manual rápido**: Selector **ES | EN** en vivo (guardado con el proyecto) y pestaña `? MANUAL` dentro de la interfaz.

---

## Controles y atajos de ratón

| Entrada | Acción |
| :--- | :--- |
| **Arrastre vertical** | Ajustar el valor del knob |
| **`Ctrl` + Arrastre / Rueda** | Ajuste fino |
| **Rueda del ratón** | Avanzar o retroceder por pasos |
| **Clic derecho** | Restaurar el valor inicial de fábrica |

---

## Requisitos y notas técnicas

- **Dependencias**: Ninguna (JSFX nativo de REAPER).
- **Uso en bus auxiliar**: Ajusta `Mix` al `100%` (o carga cualquier preset `* Aux`).
- **Memoria**: Reserva `maxmem=4000000` con doble buffer circular de 1,048,576 muestras por canal.