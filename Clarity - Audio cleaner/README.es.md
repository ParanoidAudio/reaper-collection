# CLARITY — Auto Pop & Click Remover (ReaScript para REAPER)

[English](README.md) | **Español**

[![Support](https://img.shields.io/badge/Support-Donate-46d9b5?style=flat-square)](https://ko-fi.com/paranoidaudio)

**CLARITY** es un script ReaScript reversible para REAPER orientado a la restauración de pops, clicks y ruidos bucales. Combina vista previa mediante edición espectral nativa, espectrograma local FFT de 512 muestras, reconstrucción WAV no destructiva (Natural periódico, AR corto y rescate espectral), escucha exacta de diferencia A–B en float de 32 bits e interfaz y manual rápido integrados en **ES / EN**. Nunca sobrescribe los archivos de audio originales.

---

## Instalación

1. En REAPER (**7.51+** requerido por la API `IP_SPECEDIT`), ve a **Options > Show REAPER resource path in explorer/finder**.
2. Copia `Clarity_Pop_Click_Remover_v3_2_EN_ES.lua` dentro de la carpeta `Scripts/` (por ejemplo, `Scripts/TuColeccion/Clarity_Pop_Click_Remover_v3_2_EN_ES.lua`).
3. Abre **Actions > Show action list...**, pulsa **New action... > Load ReaScript...**, selecciona `Clarity_Pop_Click_Remover_v3_2_EN_ES.lua` y pulsa **Run**.

> No requiere SWS Extension ni ReaImGui.

---

## Flujo de restauración

```text
Ítem de audio seleccionado (selección temporal opcional: 40 ms – 180 s)
  └─> 1. DETECTAR: Elige preset y parámetros de detección ──> Analizar
       └─> 2. REVISAR: Forma de onda general y espectrograma local FFT (512)
            ├─> Activa / excluye candidatos o añade marcas manuales "+ Cursor"
            └─> Ajusta tiempo, banda, atenuación, margen y Solo banda
       └─> 3. REPARAR / WAV
            ├─> Vista espectral (ediciones espectrales nativas temporales)
            └─> Reconstrucción WAV completa (Natural / AR corto / Rescate espectral)
                 ├─> Banda completa o Banda seleccionada (IFFT de fase lineal)
                 ├─> Escucha A / B y diferencia exacta A–B en float de 32 bits
                 └─> Confirmar / Confirmar WAV (reemplazo reversible con Ctrl+Z)
```

---

## Características principales

- **Dos flujos no destructivos**: vista previa con edición espectral nativa temporal en REAPER o reconstrucción WAV sobre copia completa de la fuente.
- **12 presets de fábrica**: clicks digitales, voz / mouth clicks, instrumentos, pops graves, búsqueda intensa, voz delicada / legato, voz cercana / podcast, vinilo / microclicks, guitarra limpia, piano / ataques protegidos, plosivas suaves y clicks aislados fuertes.
- **Espectrograma local FFT de 512 muestras**: arrastra un rectángulo directamente sobre el espectro para redefinir tiempo y banda de frecuencia del candidato seleccionado, o alterna con la vista de onda local.
- **Cuatro modos de reconstrucción WAV**:
  - `Natural estricto` — búsqueda de periodo en audio limpio y unión de ciclos con alineación de fase.
  - `AR corto` — predicción autorregresiva regularizada para núcleos de hasta 3 ms.
  - `Natural + rescate espectral` *(inicial)* — intenta Natural, luego AR corto y, si ambos se rechazan, atenúa localmente las frecuencias seleccionadas por encima de 1 kHz (máx. 12 dB por región).
  - `Solo rescate espectral` — omite la predicción de forma de onda y aplica atenuación espectral local directamente.
- **Control de banda y verificación**: Banda completa o Banda seleccionada (residuo mediante IFFT de fase lineal) y escucha exacta `DELTA | A-B` (`Original menos Reparado`, silencio fuera de correcciones).
- **Seguridad y persistencia**: guarda tamaño, posición, acoplamiento e idioma (`ES` / `EN`) en ExtState de REAPER; detecta cambios externos en el ítem durante la vista previa; deshacer completo con `Ctrl+Z` al confirmar.

---

## Requisitos y compatibilidad

- **REAPER**: `7.51+` (API nativa de edición espectral `IP_SPECEDIT`).
- **Dependencias**: Ninguna (sin SWS ni ReaImGui).
- **Formatos WAV admitidos (reconstrucción)**: RIFF WAV PCM `16 / 24 / 32` bits o float `32 / 64` bits (núcleo máximo de reparación: `40 ms`).
- **Ítems de origen**: Se admite recorte normal. Cambios de velocidad (*playrate*), *pitch*, bucles o *stretch markers* requieren consolidar primero una copia con **Glue**.