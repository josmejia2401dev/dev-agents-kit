---
name: scaffold-v5-migration
description: Migración del plugin Bancolombia Clean Architecture (co.com.bancolombia.cleanArchitecture) de 4.7.x a 5.x, conservando locking, overrides de Jackson y dependencias propias. Usar SOLO cuando el usuario pida migrar el scaffold. Java 25 y Gradle 9 deben estar migrados antes (ver java25-springboot4-gradle9-migration).
---
# Migración del scaffold Clean Architecture 4.7.x → 5.x
**Solo con orden explícita.** La versión objetivo se verifica en el Gradle Plugin Portal y se confirma con el usuario.
## Alcance
- Solo el plugin. No cambia código productivo ni tests. El plugin pasa a gestionar la versión de Spring Boot (puede subirla: confirmarlo antes).
- Requisitos: scaffold 4.7.x con el actualizador `UpgradeY2026M11D07ScaffoldFive`, Gradle 9.x, Java 25 y build en verde.
- Qué cubre y qué no cubre el plugin v5: `references/cobertura-plugin-v5.md`.
## Pasos
1. **Respaldo**: rama o worktree aparte. Copiar `applications/app-service/gradle.lockfile` como referencia.
2. **Actualizador**: `cleanArchitectureVersion = '<objetivo>'` y `./gradlew updateCleanArchitecture --git=FALSE`. El error "reading file ...dependencyMgmt.gradle" es esperado si no existe.
3. **Corregir lo que deja mal el actualizador**
   | Archivo | Problema | Corrección |
   |---|---|---|
   | `gradle.properties` | `javaVersion` incorrecto | `javaVersion=25` |
   | `gradle.properties` | Agrega `org.gradle.caching`, `org.gradle.configuration-cache*`, `systemProp.sonar.gradle.skipCompile` | Quitarlas si no existían |
   | `build.gradle` | `id 'info.solidsoft.pitest' apply false` | Quitarlo si no se usa |
   | `build.gradle` | `ext` mal indentado y variables sin uso (`javaLanguageVersion`, `blockhoundVersion`) | Reformatear y eliminarlas |
   | `app-service/build.gradle` | `developmentOnly(devtools)` rompe la configuración | Eliminar la línea; la agrega el plugin |
   | `*Test.java` | Renombra métodos de test | `git checkout -- '*Test.java'` |
   | Módulos vacíos | Quedan `gradle.lockfile` huérfanos | Eliminar la carpeta |
4. **Restaurar en el `build.gradle` raíz** lo que el plugin no cubre: locking, overrides y `enforcedPlatform` de Jackson 2/3, logback/logstash, forzados de `resolutionStrategy`, tarea `wrapper`, BOM del AWS SDK. Estructura en `references/cobertura-plugin-v5.md`.
   - El locking va **una sola vez, en `allprojects`**.
   - `reactor-extra` se excluye solo si no se usa: buscar `reactor\.(extra|retry|math|function|bool|swing|cache)` en `*.java`.
5. **Regenerar todos los lockfiles** (`build --write-locks` deja entradas viejas en configuraciones no resueltas):
   ```powershell
   Get-ChildItem -Recurse -Filter gradle.lockfile | ?{ $_.FullName -notmatch '\\build\\' } | Remove-Item
   $projs = (./gradlew projects -q) | Select-String "Project '(:[\w\-]+)'" -AllMatches | % { $_.Matches.Groups[1].Value } | Sort-Object -Unique
   ./gradlew dependencies ($projs | % { "${_}:dependencies" }) --write-locks
   ```
6. **Commit** (si se pide): `refactor: migrar scaffold clean architecture a <versión>`. Rollback sin commit: `git restore .`.
## Verificación final
- [ ] `./gradlew clean build` sin `--write-locks` en verde, mismo nº de tests.
- [ ] Un solo jar `<proyecto>.jar` en `applications/app-service/build/libs`, sin `-plain.jar` ni `spring-boot-devtools`.
- [ ] Lockfile de `app-service` comparado con el respaldo: ninguna versión baja; Jackson 2/3 en las versiones de `ext`.
- [ ] Arranque `Started MainApplication`, `/actuator/health` `UP`, OpenAPI con todos los endpoints.
- [ ] E2E diferencial de casos exitosos sin diferencias.
