# AUREA — Armonizador Vocal Natural (v3.2.2)

> **Idioma:** [English](README.md) | **Español**
[![Apoyar en Ko-fi](https://img.shields.io/badge/Apoyar-Ko--fi-FF5E5B?style=flat-square&logo=ko-fi&logoColor=white)](https://ko-fi.com/paranoidaudio)

<p align="center">
  <img src="../images/Aurea.png" alt="AUREA — Natural Voice Harmonizer" width="850">
</p>

**AUREA** es un procesador y armonizador vocal nativo en **REAPER JSFX** diseñado para generar armonías naturales y musicales sin artefactos metálicos ni respaldos por remuestreo (*resampled fallback*). Combina un motor vocal de solapamiento y suma síncrona (**Natural OLA**) con dos modos **Direct** sin transposición de tono, **7 voces armónicas independientes**, **7 dobles satélite opcionales**, capas por voz de **Dobles Crowd** y **Sala temprana**, una etapa de tono, dinámica y seguridad estéreo exclusiva para el coro, **208 presets de fábrica en 26 familias** y una interfaz escalable **Amber Studio UI** bilingüe (**ES/EN**) con manual rápido interactivo integrado.

---

## Características principales

- **Tres motores de audio dedicados:** Alterna entre **Natural OLA** (armonización vocal monofónica con seguimiento de F0), **Direct ensemble** (multiplicación de voz o instrumentos sin transposición de tono) y **Direct MIDI gate** (capas Direct controladas por compuerta MIDI).
- **7 voces independientes y capas espaciales:** Hasta 7 flujos armónicos, 7 dobles satélite opcionales (`Ensemble`), 2 tomas espejo de `Dobles Crowd` por voz y 2 reflexiones sintéticas de `Sala temprana` por voz, leyendo siempre del mismo historial de retardo por voz sin bucles de realimentación.
- **Cinco fuentes armónicas:** Armonización automática por **Escala**, **Notas MIDI**, **Acorde MIDI** (con **Conducción de voz** suave), **Melodía MIDI** (pista guía MIDI local) y **Voces MIDI** (control independiente por voz en los canales MIDI 2 al 8).
- **8 paletas de color armónico:** Moldea los acordes en *Escala* y *Melodía MIDI* con *Original*, *Tríada menor*, *Menor 7*, *Menor add9*, *Menor 6*, *Sus2*, *Sus4* y *Frigio*, eligiendo entre *Dentro de tonalidad* o *Notas prestadas*.
- **Mezcla y protección de fase exclusivas del coro:** La voz **Lead** nunca se transpone ni pasa por el procesamiento del coro. Las armonías cuentan con **Tone Match**, **De-ess**, **Personalidad**, **Paso alto / Paso bajo**, **Graves mono**, **Auto balance**, **Seguridad estéreo**, **Compresión RMS** y **Normalización** por voces activas, además de un **Protector de picos** en la salida maestra.
- **208 presets de fábrica y 6 memorias de proyecto:** Explora 26 familias musicales conservando siempre tu **Tono** y **Escala** (con bloqueos opcionales para la fuente MIDI y el color armónico), además de **DESHACER** (deshacer/rehacer en un clic) y **MEMORIA A/B** (`A`, `B`, `Usuario 1–4`).
- **Interfaz bilingüe Amber Studio (`1100 × 730` escalable):** 6 pestañas organizadas (`INICIO`, `VOCES`, `SONIDO`, `ARTICULACIÓN`, `AJUSTES`, `MONITOR`), un **ESCENARIO** 2D interactivo, ayudas contextuales al pasar el cursor y un **`? Manual`** integrado en Español e Inglés.

---

## Instalación (REAPER)

1. Abre REAPER y ve a **Opciones → Mostrar ruta de recursos de REAPER en el explorador/Finder** (*Options → Show REAPER resource path in explorer/finder*).
2. Entra en la carpeta `Effects` (puedes crear una subcarpeta como `Effects/AUREA/`).
3. Copia el archivo `Aurea.jsfx` dentro de esa carpeta.
4. En REAPER, abre el **navegador de FX** y pulsa **F5** (o reinicia REAPER) para escanear los nuevos JSFX.
5. Busca **`AUREA - Natural Voice Harmonizer`** e insértalo en tu pista vocal o en una pista auxiliar.

**Rutas predeterminadas de la carpeta `Effects` de REAPER:**
- **Windows:** `%APPDATA%\REAPER\Effects\`
- **macOS:** `~/Library/Application Support/REAPER/Effects/`
- **Linux:** `~/.config/REAPER/Effects/`

---

## Inicio rápido

1. **Inserta AUREA** en una pista vocal mono/estéreo (o en un bus auxiliar de envío).
2. **Elige un preset** en la barra superior (`<` / menú de presets / `>`) entre los 208 ajustes de fábrica.
3. **Ajusta Tono y Escala** en la barra global. El Tono y la Escala seleccionados se conservan siempre al cambiar entre presets de fábrica.
4. **Equilibra Lead y Coro** en la barra inferior (`Lead`, `Coro`, `Salida`).
   - Si usas AUREA en una **pista auxiliar** o quieres audicionar solo las armonías, activa **`SOLO CORO ON`** en la barra global para silenciar la voz Lead.
5. **Ubica las voces en el Escenario:** Arrastra cualquier esfera numerada en el panel **ESCENARIO** a izquierda/derecha para ajustar **Panorama** y arriba/abajo para cambiar su **Profundidad** (distancia y suavizado de agudos).
6. **Cambia de idioma cuando quieras:** Haz clic en **`ES | EN`** en la esquina superior derecha para alternar tanto la interfaz como el **`? Manual`** entre Español e Inglés.

---

## Motores de audio

Selecciona el motor activo en la barra global (**cambia de motor con el transporte detenido**; el cambio limpia notas MIDI retenidas y colas de audio activas):

| Motor | Ideal para | Transposición de tono | Comportamiento principal |
| :--- | :--- | :---: | :--- |
| **Natural OLA** | Voz solista monofónica | Sí (OLA con F0) | Detecta la frecuencia fundamental (`65–1000 Hz`) y sintetiza hasta 7 voces armónicas limpias + 7 satélites con alineación dispersa de épocas en la forma de onda. |
| **Direct ensemble** | Voces, coros, guitarras, sintes, colchones | No | Multiplica cualquier señal entrante en las 7 líneas de voz sin cambiar notas, añadiendo amplitud estéreo, profundidad, satélites, Crowd y sala temprana. Incluye **Estéreo Direct** y **Rescate Mid** opcionales. |
| **Direct MIDI gate** | Colchones rítmicos, coros con compuerta MIDI | No | Mismo procesamiento Direct sin transposición de tono, abriendo o cerrando las voces mediante notas MIDI entrantes. |

> **Nota sobre Native HQ:** La mención a **Native HQ** en la pestaña `AJUSTES` corresponde a un script complementario externo que se ejecuta sobre la pista auxiliar; no es un motor interno dentro de `Aurea.jsfx`.

---

## Fuentes armónicas y flujo MIDI

AUREA recibe MIDI estándar de la pista (bus 0) de forma independiente a la ruta de audio. Elige la fuente en la barra global:

| Fuente armónica | Funcionamiento |
| :--- | :--- |
| **Escala** | Armoniza automáticamente a partir del tono detectado del Lead usando **Tono**, **Escala**, **Paleta armónica** y el intervalo de cada voz (grados diatónicos o semitonos fijos). |
| **Notas MIDI** | Asigna las notas MIDI pulsadas directamente a las voces activas en orden. |
| **Acorde MIDI** | Distribuye acordes MIDI entre las voces activas aplicando **Conducción voz** (en `ARTICULACIÓN`) para enlaces armónicos fluidos. |
| **Melodía MIDI** | Usa una pista MIDI guía local como referencia de melodía aplicando intervalos y paleta de color. Usa **`GUÍA SOLO / AUX`** o **`GUÍA CORO / AUX`** en `INICIO` para configurarlo al instante. |
| **Voces MIDI** | Asigna los **canales MIDI 2 al 8** de forma independiente a las **Voces 1 a 7** (`CH 2 → V1`, `CH 3 → V2`, ..., `CH 8 → V7`) para control polifónico voz por voz. |

**Opciones MIDI (pestaña `AJUSTES`):**
- **Tiempo:** `Alineado` (predeterminado) compensa internamente la latencia de audio (PDC) del complemento; `Inmediato` dispara sin retardo de alineación.
- **Canal MIDI:** `Todos` (omni) o canales `1–16` (`Voces MIDI` utiliza siempre los canales `2–8`).
- **Prioridad:** `Última`, `Más alta` o `Más baja` cuando se solapan notas MIDI en modo guía.
- **Política de octava:** `Octava exacta` o `Ajustar octava` (ajusta automáticamente notas guía que queden a más de una octava de la voz).
- **Salida MIDI:** `Pasar` (thru) o `Consumir notas` (filtra notas, pedal de sustain y mensajes All Notes Off tras procesarlos).
- **PÁNICO MIDI:** Limpia de inmediato notas colgadas, retenciones de pedal y colas de audio.

---

## Guía de interfaz (6 pestañas + encabezado y pie)

### Encabezado y barra global
- **Selector de presets:** Anterior (`<`), menú jerárquico de **26 familias / 208 presets** y Siguiente (`>`).
- **`DESHACER`:** Alterna entre el estado actual y el anterior (guarda instantánea automática al cargar presets, perfiles de articulación, accesos rápidos MIDI, reinicios y acciones de simetría).
- **`MEMORIA A/B >`:** Guarda y recupera **6 instantáneas persistentes en el proyecto** (`A`, `B`, `Usuario 1–4`).
- **`? Manual` y `ES | EN`:** Abre el manual rápido interactivo integrado y cambia el idioma de la interfaz y del manual.
- **Barra global:** Selector de motor, Fuente armónica, Tono (`C`–`B`), Escala (9 escalas), Paleta armónica (8 colores) y **`SOLO CORO`**.

### Resumen de pestañas
1. **`INICIO`:** Controles cotidianos — accesos rápidos (`GUÍA SOLO / AUX`, `GUÍA CORO / AUX`, `TEST DIRECT / SOLO`), interruptores `V1–V7`, 9 deslizadores esenciales (`Ensemble`, `Multitud`, `Anchura`, `Humanizar`, `Afinación`, `Tone Match`, `Sustain`, `Release`, `Sala temprana`), `RESTAURAR NATURAL`, `EDITAR VOCES >` y el **ESCENARIO** interactivo.
2. **`VOCES`:** Mezclador completo de 7 voces (encendido, intervalo diatónico o en semitonos fijos `-12..+12`, nivel `-60..0 dB`, panorama `-100..+100%`, solo `S`, `Editar`), `QUITAR SOLO DE VOZ`, `SIMETRÍA`, **ESCENARIO** interactivo e inspector de voz seleccionada (`Retardo 0–50 ms`, `Profundidad 0–100%`, `Afinación fina -15..+15 cents`).
3. **`SONIDO`:**
   - *Tono y dinámica (solo coro):* `Tone Match`, `De-ess`, `Personalidad`, `Paso alto` (`0–350 Hz`), `Paso bajo` (`3000–20000 Hz`, `20000 Hz` lo desactiva), `Compresión` (RMS), `Seguridad estéreo`, `Graves mono` (`0–350 Hz`), `Auto balance`, `Balance` manual, **`CHEQUEO MONO`** y **`REINICIAR TONO`**.
   - *Espacio y simetría:* `Ensemble`, `Apertura satélites`, `Dobles Crowd`, `Apertura Crowd`, `Movimiento Crowd`, `Sala temprana`, `Tamaño sala`, `Anchura`, `Ancho espejo`, `Satélites espejo` y utilidades de simetría (`ESPEJO + NIVELAR`, `ESPEJO PAN`, `INVERTIR L/R`, `CENTRAR TODO`, `IGUALAR NIVEL`, `REINICIAR SALA`).
4. **`ARTICULACIÓN`:** Tiempo y expresión — tres perfiles en un clic (**`MIDI RÁPIDO`**, **`LEGATO NATURAL`**, **`CORO SOSTENIDO`**) que nunca alteran tonalidad, intervalos ni distribución de voces; además de `Ataque`, `Sustain`, `Release`, `Portamento`, `Retención tono`, `Puente tono`, `Articulación`, `Consonantes`, `Conducción voz`, `Detector` (`Rápido` / `Equilibrado` / `Estable`), `Ataque adaptativo` y `Cola` (`Solo en vivo` / `Cola vocal`).
5. **`AJUSTES`:** Modo armónico (`Diatónico` / `Semitonos fijos`), canal de entrada (`Mid` / `Izq` / `Der`), política de color (`Dentro de tonalidad` / `Notas prestadas`), enrutamiento/tiempo/canal/prioridad/salida MIDI, `Ganancia entrada` (`-18..+18 dB`), `Umbral detección` (`-80..-35 dB`), `Confianza mín.` (`65–95%`), `Estéreo Direct`, `Rescate Mid`, `Protector picos`, `Normalizar`, `PÁNICO MIDI` y bloqueos de presets (**`MANTENER FUENTE MIDI`** y **`MANTENER COLOR`**).
6. **`MONITOR`:** Tabla de diagnóstico en tiempo real para las 7 voces (`VOZ`, nota `OBJETIVO` o `DIRECT`, nota `MEDIDO`, barra de `NIVEL`, `ESTADO`: `OFF` / `LISTO` / `SOSTIENE` / `RELEASE` / `ESPERA MIDI` y `SOLO` individual), `MEDICIÓN ON/OFF`, `QUITAR SOLO`, contadores de eventos MIDI / Note-ons / último canal, porcentaje de confianza F0, correlación estéreo (`+1.00` mono, `0.00` estéreo amplio, negativo = alerta de fase) y latencia **PDC** exacta reportada en milisegundos.

### Barra inferior
- Deslizadores maestros (`Lead`, `Coro`, `Salida`), medidores en vivo de `ENTRADA` / `CORO` / `SALIDA` y barra de ayuda contextual según el control bajo el cursor.

---

## Arquitectura DSP, latencia y transparencia técnica

AUREA prioriza un comportamiento limpio y predecible, diferenciando con exactitud qué hace cada etapa de procesamiento:

| Etapa | Implementación real | Precisión técnica |
| :--- | :--- | :--- |
| **PDC / Latencia** | Fija `lat = floor(sr * 0.080 + 0.5)` (**80 ms** a cualquier frecuencia de muestreo), reportada mediante `pdc_delay = lat` en canales `0–2`. | Siempre 80 ms independientemente de la frecuencia de muestreo (p. ej., 3,528 muestras a 44.1 kHz o 3,840 muestras a 48 kHz). |
| **Detector F0** | Diferencia normalizada acumulativa tipo YIN sobre flujo diezmado a ~8 kHz (`65–1000 Hz`). Modos: `Rápido` (14 ms + respaldo de 26 ms, salto de 6 ms), `Equilibrado` (22 ms, salto de 9 ms), `Estable` (32 ms, salto de 12 ms). | Detector monofónico pensado para voz solista; para fuentes polifónicas o mezclas, usa los modos **Direct**. |
| **Núcleo de síntesis** | OLA síncrono con ventana Hann a tasa unitaria y alineación de épocas por plantilla paso bajo dispersa (`aligned_epoch`). | Sin respaldo por remuestreo (*no resampled fallback*); las notas fuera de rango permanecen silenciadas en lugar de sustituir el Lead. |
| **Tone Match** | Compensación relativa acotada de envolvente espectral en 3 bandas (`<350 Hz`, `350–2600 Hz`, `>2600 Hz`, limitada a `0.70–1.40×`) respecto al Lead retardado. | Compensación espectral aproximada — **no es un desplazador completo de formantes**. |
| **Personalidad** | Inclinación espectral fija y alternada en banda alta (`>2.6 kHz`) por voz (`-14%` pares / `+12%` impares). | Diferenciación tímbrica sutil — **no es transposición de formantes**. |
| **De-ess** | Atenuación dinámica de sibilancia en banda alta (`~5.2 kHz`) basada en la relación de energía alta/total, enlazada con los satélites. | Se aplica **únicamente a las voces armónicas**, nunca al Lead. |
| **Sala temprana** | 2 tomas sintéticas de reflexiones tempranas por voz (`6–27 ms` y `11–43 ms` escaladas por `Tamaño sala`, paneo cruzado `85/25` y `25/85` L/R). | Reflexiones tempranas sintéticas sobre el historial por voz — **no utiliza respuestas al impulso (IR) ni cola de reverberación algorítmica difusa**. |
| **Crowd y Ensemble** | 1 doble satélite (`12 ms+`) y 2 tomas espejo de multitud (`17 ms` / `28 ms` + modulación sinusoidal lenta `Movimiento Crowd`) por voz. | Comparten el mismo búfer de historial por voz con ganancias acotadas y retardos desiguales — sin realimentación ni motores de tono extra. |
| **Compresión del coro** | Reducción dinámica basada en RMS aplicada solo al coro por encima de `-18 dBFS` RMS (ataque 18 ms, relajación 180 ms). | Compresión suave de cohesión en el bus del coro — **no es un limitador de picos tipo brickwall**. |
| **Seguridad estéreo y Auto balance** | `Seguridad estéreo` atenúa energía lateral (Side) cuando supera la potencia central (Mid), buscando correlación $\ge 0$; `Auto balance` atenúa el lado dominante (hasta `0.5×`). | Solo atenuación; nunca amplifica artificialmente el canal lateral. |
| **Protector de picos** | Guarda de ganancia maestra con ataque instantáneo y relajación de 90 ms hacia un techo lineal de `0.95` (`~ -0.45 dBFS`). | Protección suave contra saturación en la salida — **no es un limitador de masterización True Peak con anticipación (lookahead)**. |
| **Puente tono y Cola** | `Puente tono` cubre cortes breves de F0 (confianza $\ge 0.45$) leyendo audio real entrante; `Cola: Solo en vivo` evita bucles vocales sintéticos. | Sin caché de forma de onda congelada en `Solo en vivo` (`Cola vocal` es opcional y puede sonar sintética). |

---

## Biblioteca de presets de fábrica (208 presets / 26 familias)

Cada familia incluye **8 presets** (208 en total), accesibles desde el menú superior (los nombres de familias y presets se mantienen en inglés dentro del complemento):

| # | Familia | # | Familia |
| :-: | :--- | :-: | :--- |
| 1 | Natural Duets | 14 | Double Tracking |
| 2 | Choir & Gospel | 15 | Chromatic Intervals |
| 3 | Dream Pop & Shoegaze | 16 | MIDI Performance |
| 4 | Double & Mix | 17 | Mirror Duets |
| 5 | Lead Studio | 18 | Symmetric Triads |
| 6 | Indie & Folk | 19 | Quartet Architecture |
| 7 | Pop & RnB | 20 | Grand Balanced Choirs |
| 8 | Gospel & Soul | 21 | MIDI Melody Aux |
| 9 | Chamber Choir | 22 | MIDI Independent Aux |
| 10 | Cinematic Ensemble | 23 | Mono Friendly Studio |
| 11 | Dream Pop | 24 | Atmospheric Mirrors |
| 12 | Shoegaze Walls | 25 | Crowd & Room |
| 13 | Liminal Voices | 26 | Direct Ensemble |

---

## Controles de ratón y teclado

| Contexto | Acción | Resultado |
| :--- | :--- | :--- |
| **Cualquier deslizador** | Clic izquierdo + arrastrar horizontalmente | Ajusta el valor del parámetro |
| **Cualquier deslizador** | Rueda del ratón arriba / abajo | Sube o baja el parámetro en un paso |
| **Escenario (`ESCENARIO`)** | Clic en una esfera de voz | Selecciona esa voz para editar (`Retardo`, `Profundidad`, `Afinación fina`) |
| **Escenario (`ESCENARIO`)** | Clic izquierdo + arrastrar esfera | Horizontal = **Panorama (L/R)**, Vertical = **Profundidad (Cerca/Lejos)** |
| **Manual rápido (`? Manual`)** | Rueda del ratón | Desplaza el contenido de forma fluida |
| **Manual rápido (`? Manual`)** | Flechas `Arriba` / `Abajo` | Desplaza arriba / abajo (pasos de `70 px`) |
| **Manual rápido (`? Manual`)** | `Re Pág` / `Av Pág` | Desplaza por página (pasos de `260 px`) |
| **Manual rápido (`? Manual`)** | `Esc` | Cierra el manual rápido |

---

## Guardado de proyecto, compatibilidad y automatización

- **Persistencia en el proyecto (`@serialize`, `stateVersion 322`):** Guarda el preset activo, la pestaña visible, el banco, la memoria `Solo Lead`, los bloqueos `Mantener fuente MIDI` y `Mantener color`, la voz seleccionada, el idioma de la interfaz (`ES` / `EN`), las **6 memorias de usuario (`A`, `B`, `Usuario 1–4`)** y el estado de **DESHACER** dentro del proyecto de REAPER.
- **Estados transitorios de escucha:** El solo individual de voz (`soloVoice`), `CHEQUEO MONO` y el panel `? Manual` se reinician intencionalmente al volver a abrir el proyecto.
- **Compatibilidad hacia atrás:** Los parámetros ocultos `slider101–109` y `slider111–113` se conservan como espacios inactivos únicamente para mantener alineados los proyectos creados en la versión v3.0.
- **Automatización en REAPER:** Los deslizadores nativos permanecen ocultos (`slider_show(-1, 0)`) para priorizar la interfaz Amber Studio, pero todos los controles activos pueden automatizarse normalmente mediante las envolventes de pista de REAPER (`touch()` / `slider_automate()`).

---

## Solución de problemas

- **Silencio al activar `SOLO CORO ON`:** Revisa `MONITOR` para comprobar el nivel de entrada, la confianza F0 (`Natural OLA`) o la llegada de notas MIDI (estado `ESPERA MIDI`). En `Notas MIDI`, `Acorde MIDI`, `Melodía MIDI`, `Voces MIDI` o `Direct MIDI gate`, el coro permanece en silencio hasta recibir notas MIDI válidas.
- **Notas MIDI colgadas o colas activas:** Pulsa **`PÁNICO MIDI`** en `AJUSTES`. Además, AUREA limpia automáticamente notas retenidas y colas al detener/iniciar la reproducción o saltar en la línea de tiempo de REAPER.
- **Cancelación de fase al sumar a mono:** Abre `SONIDO`, activa **`CHEQUEO MONO`**, sube **`Seguridad estéreo`** y **`Graves mono`**, y vigila la lectura de correlación estéreo en `MONITOR` (procura mantenerla en `0.00` o superior).
- **Sibilancia excesiva en las armonías:** Sube **`De-ess`** en `SONIDO` (afecta solo a las armonías y sus satélites) o baja **`Paso bajo`**.
- **Señal débil o con cancelaciones en modo Direct:** Activa **`Rescate Mid`** en `AJUSTES` o cambia **`Entrada`** de `Mid` a `Izq` o `Der`.

---

## Créditos y versión

- **Versión actual:** `v3.2.2` — Interfaz Amber Studio (ES/EN + Manual rápido interactivo) y revisión de presets; núcleo DSP de la v3.1.
- **Inspiración:** Implementación original en REAPER JSFX inspirada en el enfoque Vocal OLA de *Tidal Layers*.
