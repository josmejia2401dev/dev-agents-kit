---
name: build-gradle
description: Convenciones de build Gradle (8.x y 9.x) con locking y versiones centralizadas, y qué comandos correr según el alcance. Usar al tocar build.gradle, gradle.properties, lockfiles o al validar un cambio.
---
# Build con Gradle
## Reglas
- Usar la versión de Gradle, Java y framework que ya tiene el proyecto. Cambiarlas solo con orden explícita.
- **Sin versiones quemadas** en los `build.gradle` de módulos: variables en `buildscript.ext` (o un catálogo de versiones) del raíz, por interpolación. `gradle.properties` no interpola. Respetar excepciones que el proyecto ya tenga.
- **Locking**: `dependencyLocking { lockAllConfigurations() }` una sola vez, en `allprojects`.
- **Lockfiles** viajan en el mismo commit que el cambio de dependencias. `--write-locks` solo en tareas de dependencias; nunca en una validación.
- Versión nueva de una librería: verificarla el día de uso (`https://repo1.maven.org/maven2/<grupo>/<artefacto>/maven-metadata.xml`; plugins en el Gradle Plugin Portal).
## Comandos
| Situación | Comando |
|---|---|
| Iteración en un módulo | `./gradlew :<modulo>:test` |
| Cierre | `./gradlew clean build` (sin `--write-locks`) |
| Cambio de dependencias | `./gradlew clean build --write-locks`, luego el build estricto |
| Origen de una dependencia | `./gradlew :<modulo>:dependencyInsight --dependency <nombre>` |
| Tests de integración (Quarkus) | `./gradlew quarkusIntTest` |
## Locking
- "Did not resolve ... forced": regenerar con `--write-locks`.
- `build --write-locks` no actualiza configuraciones que el build no resuelve. Para regenerar todos:
  ```powershell
  Get-ChildItem -Recurse -Filter gradle.lockfile | ?{ $_.FullName -notmatch '\\build\\' } | Remove-Item
  $projs = (./gradlew projects -q) | Select-String "Project '(:[\w\-]+)'" -AllMatches | % { $_.Matches.Groups[1].Value } | Sort-Object -Unique
  ./gradlew dependencies ($projs | % { "${_}:dependencies" }) --write-locks
  ```
- Revisar el diff de lockfiles: ninguna versión debe bajar sin motivo.
## Verificación
- [ ] Build estricto en verde con el mismo nº de tests.
- [ ] Lockfiles sin cambios inesperados.
- [ ] Sin versiones literales fuera del lugar centralizado.
