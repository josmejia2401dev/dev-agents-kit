---
name: build-maven
description: Convenciones de build Maven con versiones centralizadas y wrapper, y qué comandos correr según el alcance. Usar al tocar pom.xml o al validar un cambio en un proyecto Maven.
---
# Build con Maven
## Reglas
- Usar la versión de Maven, Java y framework que ya tiene el proyecto. Cambiarlas solo con orden explícita.
- **Versiones centralizadas**: `<properties>` y `<dependencyManagement>` / BOM en el `pom` raíz o padre. Sin versiones literales en los módulos.
- Usar `./mvnw` (wrapper) si existe.
- Versión nueva de una librería: verificarla el día de uso en Maven Central (`maven-metadata.xml`).
- Si el proyecto fija versiones transitivas (`maven-enforcer` con `dependencyConvergence`, `versions-maven-plugin`), respetarlas; no añadirlas sin orden.
## Comandos
| Situación | Comando |
|---|---|
| Iteración en un módulo | `./mvnw -pl <modulo> -am test` |
| Cierre | `./mvnw clean verify` |
| Origen de una dependencia | `./mvnw dependency:tree -Dincludes=<grupo>:<artefacto>` |
| Tests de integración (Quarkus) | `./mvnw verify -DskipITs=false` |
## Notas
- `verify` ejecuta Surefire (unitarios) y Failsafe (integración); `test` solo los unitarios.
- En multimódulo, `-am` compila también los módulos de los que depende.
- No usar `-DskipTests` ni `-Dmaven.test.skip` para "validar".
## Verificación
- [ ] `clean verify` en verde con el mismo nº de tests.
- [ ] `pom.xml` sin versiones literales en módulos.
- [ ] Sin cambios de versión no pedidos.
