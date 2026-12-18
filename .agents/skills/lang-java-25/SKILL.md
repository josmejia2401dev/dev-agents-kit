---
name: lang-java-25
description: Características y límites de Java 25 (LTS) para código nuevo: records, sealed, pattern matching, valores finales frente a preview. Usar cuando el proyecto compile con Java 25. No usar para Java 21 (ver lang-java-21).
---
# Java 25
Contrastar con las notas de versión del JDK usado: qué es final y qué sigue en preview puede cambiar.
## Señales
Toolchain 25, `javaVersion=25`, `maven.compiler.release=25`, imagen base JDK 25.
## Disponible (estable) para código nuevo
- Todo lo de Java 21: `record`, `sealed`, pattern matching, record patterns, hilos virtuales.
- Variables y patrones sin nombre (`_`), útiles en `catch`, lambdas y `switch` donde el valor no se usa.
- Constructores flexibles (sentencias antes de `super()`/`this()` para validar o preparar argumentos).
- Declaraciones de importación de módulo y clases con `main` de instancia (útiles en scripts, no en servicios).
- Valores con ámbito (`ScopedValue`) como alternativa a `ThreadLocal` en código imperativo con hilos virtuales.
- `synchronized` ya no fija (pina) el hilo virtual en la mayoría de los casos (desde 24); el código nativo con retrollamadas aún puede fijarlo.
## No usar en código productivo (preview)
- `StructuredTaskScope` y otras APIs marcadas preview o experimental. No habilitar `--enable-preview`.
## Reglas
- Compatibilidad: el plugin de build, las librerías y el bytecode de herramientas (JaCoCo, ASM, Lombok, MapStruct) deben soportar Java 25; si fallan, es un tema de versiones, no de código. No subir versiones sin orden explícita.
- Imagen base y parches de seguridad del SO los define la organización; no cambiar el Dockerfile.
- Hilos virtuales y reactividad: no se mezclan en el mismo flujo (`reactive-principles`).
- Memoria en contenedores: usar flags porcentuales (`-XX:MaxRAMPercentage`) provistos por la configuración del ambiente.
## Verificación
- [ ] Sin `--enable-preview`.
- [ ] Build y tests con el JDK 25 del proyecto.
