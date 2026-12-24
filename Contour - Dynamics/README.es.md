# CONTOUR — Dinámica Integral (v2.0)
**Plataforma:** REAPER JSFX (`Contour.jsfx`) | **E/S de Audio:** Estéreo (2 entradas / 2 salidas) | **Latencia (PDC):** 0 muestras | **Dependencias:** Ninguna

[English](README.md) | **Español** &nbsp; [![Apoyar / Donar](https://img.shields.io/badge/Apoyar-Donar-ED9F63?style=flat-square)](https://ko-fi.com/paranoidaudio)

CONTOUR es un procesador de dinámica estéreo de latencia cero en formato JSFX para REAPER que reúne un compresor RMS de codo suave, un expansor/puerta de apertura rápida, un moldeador de transientes de doble envolvente y un de-esser de banda dividida protegido contra silencio, todo dentro de una interfaz bilingüe (`EN / ES`) con escalado proporcional, curva de transferencia interactiva, historial de reducción de ganancia de 2.5 segundos, 18 presets de fábrica y compresión paralela integrada.

---

## Instalación y Requisitos

### Requisitos
- **Anfitrión (Host):** REAPER (Windows, macOS o Linux) con soporte nativo JSFX.
- **Dependencias externas:** Ninguna (no requiere SWS, ReaPack ni `js_ReaScriptAPI`).
- **Audio / MIDI:** Estéreo (`Left` / `Right` en entrada y salida); no requiere MIDI.
- **Latencia (PDC):** `0` muestras (procesamiento en tiempo real sin retardo en todas las etapas).

### Instalación paso a paso
1. Abre REAPER y ve a **Options > Show REAPER resource path in explorer/finder...** (Mostrar ruta de recursos de REAPER).
2. Entra en la carpeta **`Effects`** (puedes crear una subcarpeta como `Effects/Contour/`).
3. Copia el archivo `Contour.jsfx` dentro de esa carpeta.
4. Vuelve a REAPER, abre el **FX Browser** (Navegador de efectos) y pulsa **`F5`** (o clic derecho > *Scan for new plugins*).
5. Busca **`CONTOUR - Dynamics`** e insértalo en cualquier pista de audio o bus.

---

## Diagrama de Flujo de Señal

```text
Entrada Estéreo (L/R)
  |
  +-----------------------------------------------------------+ (Ruta Seca / Dry)
  |                                                           |
  +--> [Filtro HP Detector 1-Polo (20-500 Hz)]                |
  |      |                                                    |
  |      +--> [Detector RMS 12 ms] --> [Compresor Codo Suave] |
  |      |                         --> [Expansor / Puerta]    |
  |      +--> [Doble Envolvente (1.5 ms / 45 ms)]             |
  |                                --> [Transientes (±12 dB)] |
  |                                                           |
  v                                                           |
[De-Esser Banda Dividida (2.5-10 kHz, protegido en silencio)] |
  |                                                           |
  v                                                           |
[Etapa de Ganancia: Comp + Puerta + Transientes + Compens.]   |
  |                                                           |
  +----------------------------+------------------------------+
                               v
                   [Mezcla Dry / Wet (0-100%)]
                               v
                     [Ganancia de Salida (dB)]
                               v
                      Salida Estéreo (L/R)
```

---

## Resumen de Funciones Clave y Controles

### Arquitectura e Interfaz (`v2.0`)
- **4 Vistas de Interfaz:** `COMPRESOR`, `PUERTA / FORMA`, `MONITOR` (medidores de pico dedicados `ENTRADA / PROCESADA / SALIDA` junto a frecuencia de muestreo y tempo) y `? AYUDA` (guía rápida integrada), además del botón `PAR. HOST` para mostrar u ocultar los sliders nativos de REAPER.
- **Curva Interactiva y Telemetría en Vivo:** Arrastra horizontalmente sobre la curva para ajustar el `Umbral`, observa el punto de entrada en tiempo real, consulta `REDUCCION (GR)` con botón rápido `AUTO GAN.`, revisa los medidores auxiliares (`PUERTA`, `TRANS`, `DE-ESS`) y sigue la gráfica `HISTORIAL GR / 2.5 s`.
- **18 Presets de Fábrica Balanceados en Nivel:** `Vocal Gentle`, `Vocal Close`, `Rap Control`, `Choir Glue`, `Soft Breath`, `Bass Steady`, `Guitar Smooth`, `Drum Punch`, `Transient Soft`, `Parallel Crush`, `De-ess Only`, `Quiet Expander`, `Vocal Glue`, `Tight Rap`, `Warm Bus`, `Dark Control`, `Gentle Expander` y `Slow Pad Level`.
- **Flujo de Trabajo y Persistencia:** Comparación instantánea `FIJAR A` / `A/B`, `VOLVER` (Deshacer), `VARIAR` (aplica variaciones sutiles a `Umbral`, `Ratio`, `Ataque`, `Relajacion`, `Codo` y `Compensacion`), `INIT` (restablece con `Mezcla` al `100%`), selector `EN / ES`, escalado proporcional uniforme (`@gfx 1000 700`) y guardado en proyecto vía `@serialize` (preset activo, estado de Deshacer e idioma de interfaz).

### Referencia de Controles (15 Sliders del Host)
| Sección | Parámetro | Rango / Opciones | Inicial | Función |
|---|---|---|---|---|
| **COMPRESOR** | `Umbral` (`slider1`) | `-60` a `0 dB` (paso `0.5`) | `-20.0 dB` | Umbral de compresión RMS (también arrastrable en la curva). |
| **COMPRESOR** | `Ratio` (`slider2`) | `1` a `12 :1` (paso `0.1`) | `3.0 :1` | Relación de compresión (`1:1` = apagado, `12:1` = límite firme). |
| **COMPRESOR** | `Ataque` (`slider3`) | `1` a `150 ms` (paso `1`) | `15 ms` | Tiempo de ataque del compresor. |
| **COMPRESOR** | `Relajacion` (`slider4`) | `10` a `1000 ms` (paso `5`) | `140 ms` | Tiempo de recuperación (también escala la relajación de puerta). |
| **COMPRESOR** | `Codo (Knee)` (`slider5`) | `0` a `18 dB` (paso `0.5`) | `6.0 dB` | Suaviza la entrada en compresión (`0 dB` = codo duro). |
| **COMPRESOR** | `Compensacion` (`slider6`) | `-12` a `12 dB` (paso `0.1`) | `0.0 dB` | Ganancia manual de compensación. |
| **PUERTA / FORMA** | `Transientes` (`slider7`) | `-100` a `100 %` (paso `1`) | `0 %` | Realza (`+`) o suaviza (`-`) los ataques (hasta `±12 dB`). |
| **PUERTA / FORMA** | `Umbral puerta` (`slider8`) | `-90` a `-20 dB` (paso `1`) | `-55 dB` | Nivel por debajo del cual actúa el expansor/puerta. |
| **PUERTA / FORMA** | `Puerta` (`slider9`) | `0` a `100 %` (paso `1`) | `0 %` | Profundidad del expansor (hasta `-24 dB`, apertura rápida de `3 ms`). |
| **PUERTA / FORMA** | `De-ess` (`slider10`) | `0` a `100 %` (paso `1`) | `0 %` | Reduce sibilancias en banda aguda (hasta `-12 dB`, sin actuar en silencio). |
| **PUERTA / FORMA** | `Frec. sibil.` (`slider11`) | `2500` a `10000 Hz` (paso `50`) | `5500 Hz` | Frecuencia de cruce del de-esser de banda dividida. |
| **PUERTA / FORMA** | `HP detector` (`slider12`) | `20` a `500 Hz` (paso `5`) | `80 Hz` | Filtro pasa-altos del detector para evitar bombeo por subgraves. |
| **CURVA / PANEL** | `Auto gan.` (`slider13`) | `Manual` (`0`) / `Auto` (`1`) | `Manual` | Estima compensación automática según Umbral y Ratio. |
| **BARRA INFERIOR** | `Mezcla` (`slider14`) | `0` a `100 %` (paso `1`) | `100 %` | Mezcla Dry/Wet (avisa en ámbar como `Mezcla (DRY)` bajo `5%`). |
| **BARRA INFERIOR** | `Salida` (`slider15`) | `-24` a `6 dB` (paso `0.1`) | `0.0 dB` | Ganancia final de salida. |

### Atajos e Interacciones de Ratón
| Interacción | Acción |
|---|---|
| **Arrastre vertical izquierdo** sobre cualquier perilla | Ajustar el valor del parámetro |
| **Mantener `Ctrl` + arrastrar** sobre una perilla | Ajuste fino de precisión (`5×` más preciso) |
| **Rueda del ratón** sobre una perilla | Avanzar/retroceder por pasos (`Ctrl` + rueda = paso mínimo) |
| **Arrastre horizontal** sobre la curva de transferencia | Mover directamente el `Umbral` |
| **Clic derecho** sobre perilla, fader o curva | Restablecer el parámetro a su valor inicial de fábrica |
| **`FIJAR A` / `A/B` / `VOLVER` / `VARIAR` / `INIT`** | Guardar estado A, comparar A/B, deshacer, variar compresor o reiniciar |

---

## Notas Técnicas y Rigor DSP
- **Latencia cero real:** Las cuatro etapas de dinámica operan con `0` muestras de latencia (sin búfer de *lookahead* ni compensación PDC).
- **Detector estéreo enlazado:** Compresor, expansor y transientes comparten un detector estéreo enlazado (`max(scL², scR²)`) precedido por un filtro pasa-altos de 1 polo y envolvente RMS de `12 ms`.
- **Estimación de Auto Ganancia:** `Auto gan.` calcula una compensación estática (`0` a `+12 dB`) a partir del `Umbral` y el `Ratio`; sirve como referencia rápida y no como igualación dinámica de sonoridad.
- **Medidores de pico de muestra:** Las barras `IN`, `WET` y `OUT` muestran niveles de pico de muestra con decaimiento suave en dBFS (en rojo al superar `0 dBFS`), no *True Peak* ni sonoridad LUFS.
- **De-Esser protegido contra ruido de fondo:** Compara la energía por encima de `Frec. sibil.` contra la energía total y solo actúa cuando la señal supera el piso interno de silencio, evitando atenuaciones en pausas.