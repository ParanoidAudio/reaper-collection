# Tidal Layers — Diseñador de Capas Ambientales (v1.8.5)
**Plataforma:** REAPER JSFX (`Tidal_Layers.jsfx`) | **E/S de Audio:** Estéreo (2 entradas / 2 salidas) | **Dependencias:** Ninguna

[English](README.md) | **Español** &nbsp; [![Apoyar / Donar](https://img.shields.io/badge/Apoyar-Donar-38BDF8?style=flat-square)](https://ko-fi.com/ParanoidAudio)

Tidal Layers es un plugin JSFX estéreo sin dependencias para REAPER orientado al diseño sonoro ambiental y la reverberación creativa, que integra transposición de tono, nube granular de 12 voces, bucle a mitad o cuarto de velocidad sincronizado al tempo, tres motores de reverberación (Legacy, Space HQ de 8 rutas y Velvet HQ de 16 rutas con Diseño Acústico), armonía diatónica monofónica, seguridad de fase estéreo y nueve efectos Space FX post-cola dentro de una interfaz bilingüe (`ES / EN`) de escalado proporcional uniforme con temas Noche/Cielo y visor central de 3 modos con compuerta de silencio.

---

## Instalación y Requisitos

### Requisitos
- **Anfitrión (Host):** REAPER (Windows, macOS o Linux) con soporte nativo JSFX.
- **Dependencias externas:** Ninguna (no requiere SWS, ReaPack ni `js_ReaScriptAPI`).
- **Audio / MIDI:** Estéreo (`Left` / `Right` en entrada y salida); no requiere entrada MIDI.
- **Latencia declarada (PDC):** `0` muestras (consulta las Notas Técnicas sobre el retardo interno del modo experimental Vocal OLA).

### Instalación paso a paso
1. Abre REAPER y ve a **Options > Show REAPER resource path in explorer/finder...** (Mostrar ruta de recursos de REAPER).
2. Entra en la carpeta **`Effects`** (puedes crear una subcarpeta como `Effects/TidalLayers/`).
3. Copia el archivo `Tidal_Layers.jsfx` dentro de esa carpeta.
4. Vuelve a REAPER, abre el **FX Browser** (Navegador de efectos) y pulsa **`F5`** (o clic derecho > *Scan for new plugins*).
5. Busca **`Tidal Layers - Ambient Layer Designer`** e insértalo en una pista de audio o en una pista auxiliar de envío (para envío puro, elige **Ruta Señal** en `Solo reverb` y **Mezcla** en `100%`, o pulsa **`ENVÍO / 100% WET`** en *Espacio > Diseño Acústico*).

---

## Diagrama de Flujo de Señal

```text
Entrada Estéreo (L/R)
  |
  +--> [Ganancia de Entrada]
         |
         +---------------------------------------------------+ (Ruta Seca / Dry)
         |                                                   |
         v (Ruta Procesada / Wet — Ruta Señal seleccionable) |
   [Ruta: Creativo | Voz Natural | Solo Reverb]              |
         |                                                   |
         +-- Creativo / Voz Natural:                         |
         |     Motor de Tono (Classic / Vocal OLA)           |
         |     + Bloqueo Escala (Intervalo Raíz / Audio Mono)|
         |     + Color Formante (aprox.) e Igualar Tono (EQ) |
         |     + Armonía Diatónica (Tercera / Quinta / Ambas)|
         |     + Nube Granular 12 Voces (Congelar / Reversa) |
         |     + Bucle 1/2 o 1/4 Velocidad y Desaf. Estéreo  |
         |                                                   |
         +-- Solo Reverb: omite tono, granos y bucle lento   |
         v                                                   |
   [De-ess Entrada Reverb] --> [Motor de Reverberación]      |
         |  - Legacy | Space HQ (8 rutas) | Velvet HQ (16)   |
         |  - Tipos: Classic, Placa, Sala, Shimmer, Inversa  |
         |  - Diseño Acústico (6 perfiles, ER + Cola, 1-3x)  |
         |  - Congelar Reverb y Shimmer FB recursivo         |
         v                                                   |
   [EQ Reverb 3 Bandas (Graves / Medios / Agudos)]           |
         v                                                   |
   [Ducking de Cola] --> [Mod. Volumen] --> [Autopan]        |
         v                                                   |
   [Space FX Post-Reverb (9 tipos: Eco, Ping Pong, Coro,     |
    Cinta Wow, Resorte, Eco Difuso, Pulso, Oleaje, Cola Gate)|
         v                                                   |
   [Filtros PA / PB Wet] --> [Amplitud y Safe Wet]           |
         |                                                   |
         +-----------------------+---------------------------+
                                 v
                    [Mezcla Dry / Wet (0-100%)]
                                 v
                 [Protección Safe Output y Prueba Mono]
                                 v
                       [Ganancia de Salida (dB)]
                                 v
                        Salida Estéreo (L/R)
```

---

## Resumen de Funciones Clave y Controles

### Arquitectura e Interfaz (`v1.8.5`)
- **8 Vistas de Interfaz:** `PRINCIPAL`, `GRANOS / TONO`, `ESPACIO` (con subpáginas `DISEÑO ACÚSTICO` y `ESTÉREO / SPACE FX`), `VOZ`, `MONITOR NOTAS` y `DETALLE / USUARIO`, además de una superposición `? MANUAL` integrada.
- **200 Presets de Fábrica + 4 Ranuras de Usuario:** Organizados en 24 bancos (Estándar, Espacios liminales, Atmósfera shoegaze, Espacios vocales, Estudio y salas, Salas y escenarios, Iglesias y piedra, Cámaras y placas, Mezcla vocal, Espacios gigantes, Instrumentos y mezcla, Experimental y cine, Mezcla mono segura, Eco y espacio, Mundos ping pong, Coro y sueño, Cinta y wow, Resorte y resonancia, Ecos difusos, Atmósferas rítmicas, Oleajes y puertas, Movimiento shoegaze, Producción vocal y Cine de otro mundo), junto con `GENERAR` para crear variaciones coherentes con el banco activo.
- **Visor Central de 3 Modos con Compuerta de Silencio:**
  - **OLAS:** Malla isométrica 3D de 14×14 nodos impulsada por señal real L/R, granos, dispersión, reverb y ducking; se detiene suavemente y elimina las partículas flotantes al pausar la reproducción o caer la señal por debajo de ~-62 dBFS.
  - **CAMPO:** Goniómetro M/S estéreo L/R en tiempo real con medidor de correlación de salida (`Rho`).
  - **NUBE:** Visualización en vivo de las 12 voces granulares (paneo estéreo frente al ciclo de vida del grano) con barra activa de ducking y medidores laterales L/R.
- **Tema Dual (Noche por defecto) y Escalado Uniforme:** Abre en modo **NOCHE** (celeste nocturno oscuro) con cambio inmediato a **CIELO** (celeste mate). Ventana inicial `@gfx 2200 1480` con escalado proporcional uniforme sin deformación a cualquier tamaño.
- **Flujo de Trabajo y Persistencia de Sesión:** Comparación instantánea `FIJAR A` / `A/B`, `DESHACER / REHACER` (con memoria de preset), selector bilingüe `ES / EN`, botón de visibilidad de parámetros nativos del host (`MOSTRAR / OCULTAR PARAMS HOST`), guardado completo en proyecto vía `@serialize` (retrocompatible `v1.8.0`–`v1.8.5`) y sincronización entre instancias de la misma sesión vía `gmem=TidalLayersState` (idioma, tema, modo de visor, visibilidad de sliders y Ranuras Usuario 1–4).

### Resumen de Controles Principales (64 Sliders del Host + Controles Virtuales)
| Pestaña / Sección | Parámetros Principales |
|---|---|
| **PRINCIPAL** | `Octava`, `Tono`, `Granos`, `Duración`, `Disparo`, `Reloj`, `División`, `Dispersión`, `Reverb`, `Caída`, `Tipo Reverb`, `Volumen`, `Forma`, `Sincro Vol.`, `Velocidad`, `Bucle`, `Suavizado`, `Autopan`, `Sincro Pan`, `Amplitud`, `Mezcla`, `PA (HP)`, `PB (LP)`, `Entrada`, `Salida` |
| **GRANOS / TONO** | `Congelar`, `Reversa`, `Desafinar`, `Tiempo Rev.`, `Bloqueo Escala`, `Tónica`, `Escala` |
| **ESPACIO** | `Motor` (`Legacy / Space HQ / Velvet HQ`), `Predelay`, `Difusión`, `Brillo`, `Movimiento`, `Shimmer FB`, `Ducking`, `Recuperación` |
| **DISEÑO ACÚSTICO** | `Perfil Acústico` (6 recintos + Geometría legacy), `Tamaño`, `Mezcla ER`, `Caída Agudos`, `Caída Graves`, `Ancho ER`, `Escala Cola` (`1x`–`3x`, hasta `45 s` nominales) |
| **ESTÉREO / SPACE FX** | `Modo Estéreo` (`Legacy / Safe Wet / Safe Output`), `Graves Mono`, `Objetivo Corr.`, `Prueba Mono`, `Efecto Post-Reverb` (9 FX), `Mezcla FX`, `Tiempo FX`, `Realim. FX` |
| **VOZ** | `Ruta Señal`, `Capa Tono`, `Igualar Tono`, `Ventana Tono`, `Armonía Diatónica`, `Mezcla Arm.`, `Algoritmo Tono` (`Classic / Vocal OLA`), `Inicio Voz Natural` |
| **MONITOR NOTAS** | `Monitor`, `Croma`, lectura en tiempo real `ENT / Esperada / WET` y gráfico espectral de 12 clases de nota |
| **DETALLE / USUARIO** | `Rev Graves / Medios / Agudos` con gráfica EQ en vivo, `Congelar Reverb`, `Color Formante`, `De-ess`, `Desaf. Estéreo`, `Mezcla Desaf.`, `Guardar / Cargar Usuario 1–4` |

### Atajos e Interacciones de Ratón
| Interacción | Acción |
|---|---|
| **Arrastre vertical izquierdo** sobre perilla | Ajustar el valor del parámetro |
| **Mantener `Ctrl` o `Shift` + arrastrar** | Ajuste fino de precisión (`0.2×` de velocidad) |
| **Rueda del ratón** sobre perilla o barra `xctl` | Aumentar / disminuir por paso definido |
| **Clic derecho** sobre perilla, menú o control Estéreo/FX | Restablecer el parámetro a su valor inicial de fábrica |
| **Clic en el visor central** o en `OLAS / CAMPO / NUBE` | Cambiar el modo de visualización |
| **`FIJAR A` / `A/B` / `DESHACER`** | Capturar estado A, comparar A/B o alternar Deshacer/Rehacer |
| **`<` / Nombre de preset / `>` / `GENERAR` / `REINICIAR`** | Explorar 200 presets + 4 Ranuras Usuario, generar variaciones o volver a `Octave Halo` |

---

## Notas Técnicas y Precauciones DSP Honestas
- **Latencia (PDC):** `0` muestras declaradas (no se asigna `pdc_delay`). Cuando **Algoritmo Tono** está en `Vocal OLA` (experimental), la capa transpuesta añade un retardo interno aproximado de **~55 ms**; usa `Classic` si necesitas alineación temporal ajustada o reserva `Vocal OLA` para voces monofónicas sostenidas.
- **Diseño Acústico frente a Respuestas al Impulso (IRs):** Los perfiles acústicos (`Sala pequeña` hasta `Placa`) utilizan reflexiones tempranas sintéticas multitap y una red algorítmica FDN `Velvet HQ` de 16 rutas, no convolución de IRs grabadas. Activar un perfil acústico selecciona automáticamente el motor `Velvet HQ`.
- **Límites de Detección Monofónica:** `Bloqueo Escala (Audio Mono)`, `Armonía Diatónica`, `Vocal OLA` y `Monitor de Notas` asumen una única nota monofónica estable. Acordes polifónicos, percusión densa o colas largas de reverb no pueden seguirse con precisión tonal única.
- **Igualar Tono y Color Formante:** `Igualar Tono` aplica una ecualización adaptativa de 3 bandas (no preserva formantes vocales exactos); `Color Formante` desplaza de forma aproximada la envolvente espectral sin cambiar la nota.
- **Espectro Croma:** Mide picos de energía espectral FFT por clase de nota (`C` a `B`); los armónicos naturales y los granos previos pueden iluminar notas ajenas a la escala elegida.
- **Seguridad Estéreo (`Safe Wet` / `Safe Output`):** Atenúa el exceso de energía lateral (Side) respecto al centro (Mid) según `Objetivo Corr.` y aplica filtrado progresivo `Graves Mono` sobre el canal Side wet. No modifica el canal Mid ni corrige ensanchadores externos colocados después del plugin.
- **Interacciones con Bloqueo de Escala:** Activar `Bloqueo Escala` desactiva automáticamente `Desafinar` (granos), `Desaf. Estéreo` y la modulación de tono en `Coro` / `Cinta Wow` para mantener la cuantización tonal.
- **Memoria y Tamaño de Ventana:** Utiliza `8,669,826` flotantes de `options:maxmem=10000000`. La sugerencia inicial de ventana es `@gfx 2200 1480`; JSFX nativo en REAPER no puede redimensionar ventanas del host entre instancias sin extensiones externas, por lo que conviene guardar una *FX Chain* si prefieres un tamaño inicial distinto.
