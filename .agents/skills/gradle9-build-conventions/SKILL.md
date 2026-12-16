---
name: gradle9-build-conventions
description: Convenciones de build Gradle 9.x con locking y versiones centralizadas, y qué comandos correr según el alcance. Usar al tocar build.gradle, gradle.properties, lockfiles o al validar un cambio.
---
# Convenciones de build (Gradle 9.x)
## Reglas
- Usar la versión de Gradle, Java y Spring Boot que ya tiene el microservicio. Cambiarlas es una migración (solo con orden explícita).
- **Sin versiones quemadas** en los `build.gradle` de módulos: variables en `buildscript.ext` del `build.gradle` raíz, consumidas por interpolación (`"${miVersion}"`). `gradle.properties` no interpola. Excepción: `com.tngtech.archunit:archunit`, que el scaffold reescribe.
- **Locking**: `dependencyLocking { lockAllConfigurations() }` una sola vez, en `allprojects`.
- **Lockfiles** viajan en el mismo commit que el cambio de dependencias. `--write-locks` solo en tareas de dependencias; nunca en una validación.
- Versión nueva de una librería: verificarla el día de uso (`https://repo1.maven.org/maven2/<grupo>/<artefacto>/maven-metadata.xml`; plugins en el Gradle Plugin Portal).
## Qué correr
| Situación | Comando |
|---|---|
| Iteración en un módulo | `./gradlew :<modulo>:test` |
| Cierre de una tarea | `./gradlew clean build` (sin `--write-locks`) |
| Cambio de dependencias | `./gradlew clean build --write-locks`, luego `./gradlew clean build` estricto |
| Ver origen de una dependencia | `./gradlew :<modulo>:dependencyInsight --dependency <nombre>` |
## Locking
- Error "Did not resolve ... forced": regenerar con `--write-locks`.
- `build --write-locks` no actualiza configuraciones que el build no resuelve. Para regenerarlos todos, ver `scaffold-v5-migration`.
- Revisar `git diff` de los lockfiles: ninguna versión debe bajar sin motivo.
## Verificación
- [ ] Build estricto en verde con el mismo nº de tests.
- [ ] Lockfiles sin cambios inesperados.
- [ ] Sin versiones literales fuera de `buildscript.ext`.
