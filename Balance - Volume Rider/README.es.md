# BALANCE — Auto-Nivelador de Volumen (ReaScript para REAPER)

[English](README.md) | **Español**

[![Apoyar](https://img.shields.io/badge/Apoyar-Donar-46d9b5?style=flat-square)](https://ko-fi.com/paranoidaudio)

**BALANCE** es un ReaScript (Lua) interactivo para REAPER que analiza la selección de tiempo de una pista y escribe automatización de volumen limpia y musical en **Pre-FX** o **Post-FX** — con techo de picos, protección de sibilancias (>4.5 kHz), escucha previa en vivo, edición manual de puntos cian, 21 presets e interfaz bilingüe **ES / EN** con ventana de manual redimensionable.

---

## Instalación

1. Copia `Balance_Auto_Volume_Leveler_v4_0.lua` dentro de tu carpeta `Scripts/` de REAPER (por ejemplo, `Scripts/TuColeccion/Balance_Auto_Volume_Leveler_v4_0.lua`).
2. En REAPER, abre **Actions > Show action list...** (`?`).
3. Haz clic en **New action... > Load ReaScript...** y selecciona `Balance_Auto_Volume_Leveler_v4_0.lua`.
4. Ejecútalo desde la lista de acciones (o asígnalo a un botón de barra o atajo de teclado).

---

## Flujo de procesamiento

```text
Pista Seleccionada + Selección de Tiempo
  └─> Análisis de Audio (bloques de 30–500 ms: RMS, Pico, Energía >4.5 kHz)
       └─> Cálculo de Ganancia ((Objetivo RMS - RMS Bloque) × Sensibilidad, ±Límite)
            └─> Filtro de Dirección (Ambos / Solo reducir / Solo subir)
                 └─> Protector de Sibilancias y Techo de Picos
                      └─> Suavizado de Curva (0%–100%) + Protección Final
                           └─> Generación de Puntos y Edición Manual (Puntos Cian/Dorados)
                                └─> Transacción de Escucha Temporal (Pre-FX o Post-FX)
                                     └─> Continuar (Escribir) o Cancelar (Revertir todo)
```

---

## Características destacadas

* **Escucha temporal segura**: al pulsar **Aplicar...**, escribe una envolvente provisional para escuchar y ajustar en tiempo real antes de confirmar (o cancelar revirtiendo todo).
* **Edición directa de puntos cian**: arrastra nodos, mantén `Shift` para precisión vertical fina, doble clic añade puntos, clic derecho elimina y `Ctrl+Arrastrar` dibuja a mano alzada.
* **Protección de sibilancias y picos**: evita amplificar consonantes filosas (>4.5 kHz) y frena subidas para respetar el techo de picos.
* **Navegación directa en la onda**: haz clic o arrastra en la onda para mover el cursor de REAPER, doble clic para reproducir y `Espacio` para Play/Stop.
* **21 presets de fábrica**, detección **Auto RMS**, cambio de idioma **ES / EN** y ventana **`? Manual`** integrada con zoom persistente.

---

## Documentación

* [BALANCE v4.0 Manual de Usuario (ES)](BALANCE%20v4.0%20Manual%20de%20Usuario%20(ES).pdf)
* [BALANCE v4.0 User Manual (EN)](BALANCE%20v4.0%20User%20Manual%20(EN).pdf)