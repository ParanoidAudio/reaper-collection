# HORIZON — Imagen Estéreo (v2.0)
**Plataforma:** REAPER JSFX (`Horizon.jsfx`) | **E/S de Audio:** Estéreo (2 entradas / 2 salidas) | **Latencia (PDC):** 0 muestras | **Dependencias:** Ninguna

[English](README.md) | **Español** &nbsp; [![Apoyar / Donar](https://img.shields.io/badge/Apoyar-Donar-75D9B5?style=flat-square)](https://ko-fi.com/ParanoidAudio)

HORIZON es un procesador de imagen estéreo Mid/Side y compatible con mono de latencia cero en formato JSFX para REAPER creado por Julio Guzman, que reúne una etapa de anchura Mid/Side de 0–300%, un ensanchador *Stereoize* de 6 etapas pasa-todo 100% compatible con mono, filtro *Graves mono* de 12 dB/oct, retardo Haas de un canal, *Crossfeed*, protección dinámica *Seg. estereo* y *Check mono* post-mezcla dentro de una interfaz bilingüe (`EN / ES`) con escalado proporcional, vectorscopio polar en vivo, medidor de correlación, pad 2D de Anchura/Posición y 18 presets de fábrica.

---

## Instalación y Requisitos

### Requisitos
- **Anfitrión (Host):** REAPER (Windows, macOS o Linux) con soporte nativo JSFX.
- **Dependencias externas:** Ninguna (no requiere SWS, ReaPack ni `js_ReaScriptAPI`).
- **Audio / MIDI:** Estéreo (`Left` / `Right` en entrada y salida); no requiere MIDI.
- **Latencia (PDC):** `0` muestras (procesamiento en tiempo real sin retardo en todas las etapas).

### Instalación paso a paso
1. Abre REAPER y ve a **Options > Show REAPER resource path in explorer/finder...** (Mostrar ruta de recursos de REAPER).
2. Entra en la carpeta **`Effects`** (puedes crear una subcarpeta como `Effects/Horizon/`).
3. Copia el archivo `Horizon.jsfx` dentro de esa carpeta.
4. Vuelve a REAPER, abre el **FX Browser** (Navegador de efectos) y pulsa **`F5`** (o clic derecho > *Scan for new plugins*).
5. Busca **`HORIZON - Stereo Imaging`** e insértalo en cualquier pista mono o estéreo, o en un bus.

---

## Diagrama de Flujo de Señal

```text
Entrada Estéreo (L/R)
  |
  +-------------------------------------------------------------+ (Ruta Seca / Dry)
  |                                                             |
  +--> [Retardo Haas de un canal (1-30 ms, Izq. o Der.)]        |
  |      |                                                      |
  |      v                                                      |
  |    [Codificación Mid / Side]                                |
  |      |                                                      |
  |      +--> Mid  --> [Stereoize 6 etapas Pasa-Todo] --+       |
  |      |         --> [Ganancia Mid (dB)]              |       |
  |      |                                              v       |
  |      +--> Side --> (+ Stereoize) --> [Graves Mono 12 dB/oct]|
  |                --> [Filtro Side LP] --> [Anchura y Gan. Side]
  |                --> [Limitador Dinámico Seg. Estéreo]        |
  |      |                                                      |
  |      v                                                      |
  |    [Decodificación Mid / Side] --> [Crossfeed] --> [Posic.] |
  |                                                             |
  +------------------------------+------------------------------+
                                 v
                     [Mezcla Dry / Wet (0-100%)]
                                 v
                     [Ganancia de Salida (dB)]
                                 v
                   [Check Mono Post-Mezcla (L+R)]
                                 v
                        Salida Estéreo (L/R)
```

---

## Resumen de Funciones Clave y Controles

### Arquitectura e Interfaz (`v2.0`)
- **4 Vistas de Interfaz:** `ESCENA`, `ESPACIO / SEG.`, `MONITOR` (medidores de pico dedicados `ENTRADA / PROCESADA / SALIDA` junto a frecuencia de muestreo y tempo) y `? AYUDA` (guía rápida integrada), además del botón `PAR. HOST` para mostrar u ocultar los sliders nativos de REAPER.
- **Vectorscopio en Vivo, Correlación y Pad 2D:** Incluye un vectorscopio polar Lissajous con guías `L / R` a ±45° y ejes `MID / SIDE`, medidor de correlación de fase `-1` a `+1` con botón rápido `ESCUCHA MONO` e indicador de atenuación `SEG`, además de un `PAD ANCHURA / POSICION` interactivo (`0–300%` de Anchura con línea de referencia en `100%` y `-100%` a `+100%` de Posición).
- **18 Presets de Fábrica:** `Natural Stage`, `Focused Vocal`, `Mono to Stereo`, `Wide Chorus`, `Ultra Panorama`, `Shoegaze Wall`, `Mono Bass Club`, `Soft Crossfeed`, `Haas Left`, `Haas Right`, `Dream Stereo`, `Airy Sides`, `Distant Stage`, `Tight Center`, `Master Polish`, `Mono Safe Wide`, `Side Focus` y `Mono Reference`.
- **Flujo de Trabajo y Persistencia:** Comparación instantánea `FIJAR A` / `A/B`, `VOLVER` (Deshacer), `VARIAR` (aplica variaciones sutiles a `Anchura`, `Stereoize`, `Posicion`, `Graves mono`, `Ganancia Mid` y `Ganancia Side`), `INIT` (restablece con `Mezcla` al `100%` y `Seg. estereo` al `0%`), selector `EN / ES`, escalado proporcional uniforme (`@gfx 1000 700`) y guardado en proyecto vía `@serialize` (preset activo, estado de Deshacer e idioma de interfaz).

### Referencia de Controles (15 Sliders del Host)
| Sección | Parámetro | Rango / Opciones | Inicial | Función |
|---|---|---|---|---|
| **ESCENA** | `Anchura` (`slider1`) | `0` a `300 %` (paso `1`) | `100 %` | Anchura estéreo Mid/Side (`0%` = mono, `100%` = original). |
| **ESCENA** | `Stereoize` (`slider2`) | `0` a `100 %` (paso `1`) | `0 %` | Ensanchador pasa-todo de 6 etapas; crea estéreo real incluso en pistas mono con 100% de compatibilidad mono. |
| **ESCENA** | `Posicion` (`slider3`) | `-100` a `100 %` (paso `1`) | `0 %` | Balance estéreo solo por atenuación (reduce el canal opuesto sin amplificar). |
| **ESCENA** | `Graves mono` (`slider4`) | `0` a `400 Hz` (paso `5`) | `120 Hz` | Filtro pasa-altos Butterworth 12 dB/oct en Side para centrar graves (`0 Hz` = apagado). |
| **ESCENA** | `Ganancia Mid` (`slider5`) | `-12` a `6 dB` (paso `0.1`) | `0.0 dB` | Nivel del canal central (Mid). |
| **ESCENA** | `Ganancia Side` (`slider6`) | `-18` a `6 dB` (paso `0.1`) | `0.0 dB` | Nivel de los lados (Side). |
| **ESPACIO / SEG.** | `Crossfeed` (`slider7`) | `0` a `50 %` (paso `1`) | `0 %` | Mezcla simétrica L/R para cohesión natural en audífonos o escena. |
| **ESPACIO / SEG.** | `Retardo Haas` (`slider8`) | `1` a `30 ms` (paso `0.1`) | `12.0 ms` | Tiempo de retardo Haas aplicado a un solo canal. |
| **ESPACIO / SEG.** | `Lado Haas` (`slider9`) | `Izquierdo` (`0`) / `Derecho` (`1`) | `Derecho` | Selecciona qué canal recibe el retardo Haas. |
| **ESPACIO / SEG.** | `Mezcla Haas` (`slider10`) | `0` a `100 %` (paso `1`) | `0 %` | Cantidad de retardo Haas (`100%` = retardo puro sin filtro peine en estéreo). |
| **ESPACIO / SEG.** | `Filtro Side` (`slider11`) | `1000` a `18000 Hz` (paso `100`) | `18000 Hz` | Filtro pasa-bajos en Side para suavizar agudos laterales (`18000 Hz` = bypass). |
| **ESPACIO / SEG.** | `Seg. estereo` (`slider12`) | `0` a `100 %` (paso `1`) | `0 %` | Limita dinámicamente el exceso de Side frente a Mid (`0%` de fábrica para no frenar Anchura). |
| **CORRELACIÓN** | `Check mono` (`slider13`) | `Estereo` (`0`) / `Mono` (`1`) | `Estereo` | Suma la salida final a mono para revisar fase (funciona incluso con `Mezcla = 0%`). |
| **BARRA INFERIOR** | `Mezcla` (`slider14`) | `0` a `100 %` (paso `1`) | `100 %` | Mezcla Dry/Wet (avisa en ámbar como `Mezcla (DRY)` bajo `5%`). |
| **BARRA INFERIOR** | `Salida` (`slider15`) | `-24` a `6 dB` (paso `0.1`) | `0.0 dB` | Ganancia final de salida. |

### Atajos e Interacciones de Ratón
| Interacción | Acción |
|---|---|
| **Arrastre vertical izquierdo** sobre cualquier perilla | Ajustar el valor del parámetro |
| **Mantener `Ctrl` + arrastrar** sobre una perilla | Ajuste fino de precisión (`5×` más preciso) |
| **Rueda del ratón** sobre una perilla | Avanzar/retroceder por pasos (`Ctrl` + rueda = paso mínimo) |
| **Arrastrar sobre el Pad 2D** | Ajustar simultáneamente `Posicion` (X) y `Anchura` (Y) |
| **Clic derecho** sobre perilla, fader o Pad 2D | Restablecer a fábrica (`0% / 100%` en el Pad 2D) |
| **`FIJAR A` / `A/B` / `VOLVER` / `VARIAR` / `INIT`** | Guardar estado A, comparar A/B, deshacer, variar Escena o reiniciar |

---

## Notas Técnicas y Rigor DSP
- **Latencia cero real:** Todas las etapas operan con `0` muestras de latencia (sin búfer de *lookahead* ni compensación PDC).
- **Stereoize 100% compatible con mono:** Procesa la señal Mid mediante una cascada pasa-todo de 6 etapas (`180 Hz` a `9.5 kHz`) y la suma únicamente al canal Side; al colapsar a mono (`L + R`), el canal Side se cancela por completo sin colorear el centro.
- **Precaución mono con Retardo Haas:** A diferencia de `Stereoize`, el retardo Haas retrasa un canal entre `1` y `30 ms` y puede introducir filtrado peine al sumar en mono; utiliza `ESCUCHA MONO` para comprobar la fase.
- **Medidores de pico de muestra:** Las barras `IN`, `WET` y `OUT` muestran niveles de pico de muestra con decaimiento suave en dBFS (en rojo al superar `0 dBFS`), no *True Peak* ni sonoridad LUFS.