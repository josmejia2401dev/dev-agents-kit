---
name: lang-java-21
description: Características y límites de Java 21 (LTS) para código nuevo: records, sealed, pattern matching, hilos virtuales. Usar cuando el proyecto compile con Java 21. No usar para Java 25 (ver lang-java-25).
---
# Java 21
## Señales
Toolchain 21, `javaVersion=21`, `maven.compiler.release=21`.
## Disponible (estable) para código nuevo
- `record` y `sealed` para modelos y resultados cerrados.
- Pattern matching para `instanceof` y `switch` (con `when`), y record patterns.
- Hilos virtuales (`Executors.newVirtualThreadPerTaskExecutor()`).
- Colecciones secuenciadas (`getFirst`, `getLast`, `reversed`), `text blocks`, `var` local.
## No usar (preview o ausente en 21)
- Plantillas de cadenas (`STR."..."`), `StructuredTaskScope`, `ScopedValue`, variables y patrones sin nombre (`_`): son preview en 21. No habilitar `--enable-preview` en código productivo.
- Constructor flexible (sentencias antes de `super()`).
## Reglas
- En 21 un bloque `synchronized` con I/O bloqueante dentro de un hilo virtual **fija (pina)** el hilo portador. Evitarlo si se usan hilos virtuales.
- Hilos virtuales en un proyecto reactivo: no mezclarlos con el flujo (`reactive-principles`).
- Usar `switch` por patrones solo si elimina `instanceof` encadenados; no por estilo.
- Si una librería exige Java 17, no usar APIs de 21 en ese módulo.
## Verificación
- [ ] Sin `--enable-preview`.
- [ ] Sin APIs posteriores a 21 en código nuevo.
