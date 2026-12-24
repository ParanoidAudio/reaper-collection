# MATCH — Igualador de Dos Pistas v1.3 (ReaScript para REAPER)

[English](README.md) | **Español**

[![Support](https://img.shields.io/badge/Support-Donate-31d4bf?style=flat-square)](https://ko-fi.com/ParanoidAudio)

**MATCH** es un igualador ligero de dos pistas para REAPER sin dependencias externas. Muestrea en tiempo real los medidores de picos de los canales 1/2 durante la reproducción para igualar la pista **B** (Objetivo) a la pista **A** (Referencia), modificando únicamente el fader de volumen (`D_VOL`) de B dentro de un único bloque de *Undo*, con protección de picos, seguimiento desde el mixer, interfaz bilingüe **ES / EN** y manual rápido redimensionable.

---

## Instalación

1. En REAPER, ve a **Options > Show REAPER resource path in explorer/finder**.
2. Copia `Match track leveler 1.3.lua` dentro de la carpeta `Scripts/` (por ejemplo, `Scripts/TuColeccion/Match track leveler 1.3.lua`).
3. Abre **Actions > Show action list...**, pulsa **New action... > Load ReaScript...**, selecciona `Match track leveler 1.3.lua` y pulsa **Run**.

> No requiere SWS Extension ni ReaImGui.

---

## Flujo de trabajo

```text
Pista A (Referencia — intacta)  y  Pista B (Objetivo — solo D_VOL)
  └─> 1. Selecciona pistas desde menús o desde el mixer ("Seguir B" opcional)
  └─> 2. Elige duración (3 / 5 / 10 / 20 s), Modo y Protección de picos (-1 dB)
  └─> 3. Inicia reproducción (sin grabar) ──> Pulsa "MEDIR Y AJUSTAR B A A"
       ├─> Muestrea medidores 1/2 con puerta -60 dB (cancela ante saltos o cambios)
       └─> Aplica el ajuste al fader de B en un solo bloque Undo (Ctrl+Z)
```

---

## Características principales

- **Referencia intacta**: La pista **A** nunca se modifica. Solo se ajusta el fader de volumen (`D_VOL`) de la pista **B** al completar una medición válida.
- **Dos modos de medición**:
  - **Promedio de picos**: Calcula el promedio energético de las lecturas muestreadas de los medidores 1/2 (con puerta de silencio a `-60 dB`).
  - **Pico máximo**: Iguala el transitorio más alto detectado durante la ventana.
- **Protección de picos y límites**: Con **Protección picos: ON**, la subida en B se frena si su pico proyectado superaría `-1.0 dB`. El cambio máximo por medición está acotado a `±18 dB` y el fader B se mantiene dentro de `-90` a `+12 dB`.
- **Integración con el mixer**: Captura A o B directamente desde la selección del mixer, invierte A/B al instante o activa **Seguir B: ON** para que la pista objetivo siga tu selección en el mixer (nunca cambia durante una medición activa).
- **Protecciones de seguridad**: Cancela automáticamente sin tocar faders si alguna pista está en *Mute*, si B no está en `Trim/Read` (o hay *global automation override*), si el fader B está en `-inf` o si se detectan saltos de reproducción, bucles o movimientos de fader durante la medición.
- **Interfaz bilingüe y manual independiente**: Selector **ES | EN** en vivo y botón `? Manual` que abre una ventana independiente redimensionable (`Match_Manual_v1_3.lua`, con respaldo integrado). Guarda idioma, geometría de ventana y zoom del manual en `ExtState` (`MatchTrackLeveler`).

---

## Atajos de teclado

| Entrada | Acción |
| :--- | :--- |
| `Espacio` | Play / Stop del transporte de REAPER (en reposo) |
| `Esc` | Cerrar manual integrado, cancelar medición en curso o salir |
| `Ctrl+Z` (en REAPER) | Deshacer el ajuste aplicado al fader de la pista B |

---

## Requisitos y notas técnicas

- **Dependencias**: Ninguna (sin SWS ni ReaImGui).
- **Nota sobre la medición**: Utiliza lecturas muestreadas de los medidores de picos de los canales 1/2 (`Track_GetPeakInfo`); es una medición aproximada, no RMS ni LUFS por muestra.
- **Requisitos de la pista B**: Modo de automatización en `Trim/Read` (sin override global), sin *Mute* y fader por encima de `-inf dB`.