---
name: springboot-3.5-to-4-readiness
description: Escribir código nuevo en Spring Boot 3.5 que no complique una migración posterior a 4.x, sin migrar. Usar al crear código en un servicio que sigue en Boot 3.x. No usar para migrar (ver java25-springboot4-gradle9-migration).
---
# Preparación para Spring Boot 4.x (sin migrar)
**No se migra sin orden explícita.** Esta skill solo orienta el código nuevo. El código existente no se toca para "prepararlo".
## Para código nuevo
- No usar APIs marcadas `@Deprecated` en 3.5 (el compilador las avisa). Boot 4 / Framework 7 remueven las deprecadas.
- **Jackson**: Boot 4 pasa a Jackson 3 (`tools.jackson.*`). Aislar `ObjectMapper` y excepciones de Jackson en adaptadores y configuración; no usarlos en `domain`. Usar anotaciones de `com.fasterxml.jackson.annotation` (se mantienen). No capturar `JsonProcessingException` en el dominio.
- **Tests nuevos**: `@MockitoBean` / `@MockitoSpyBean` en lugar de `@MockBean` / `@SpyBean` (ya existen en Spring Framework 6.2, base de Boot 3.5).
- **Comparación de status**: `statusCode().value()` en lugar de `equals` entre `HttpStatusCode` y `HttpStatus`.
- **Propiedades**: `@ConfigurationProperties` con constructor/`record`, sin `@Value` disperso.
- **Dependencias**: usar starters y artefactos estándar; evitar clases internas de Spring (`org.springframework.boot.autoconfigure.*` de otros módulos).
- Sin `javax.*`; solo `jakarta.*`.
## Qué NO hacer
- Subir Spring Boot, Jackson, Gradle ni el scaffold.
- Cambiar imports de código existente a Jackson 3.
- Agregar dependencias de Boot 4 a un servicio en 3.5.
## Cuando el usuario pida migrar
Usar `java25-springboot4-gradle9-migration` (empieza con un diagnóstico de solo lectura y un plan por fases). Verificar las notas de versión oficiales de Spring Boot 4 el día de la ejecución; no asumir de memoria.
