---
name: scaffold-v5-migration
description: Migración del plugin Bancolombia Clean Architecture (co.com.bancolombia.cleanArchitecture) de 4.7.x a 5.4.0, conservando locking, overrides de Jackson y dependencias propias. Usar solo para el scaffold; Java 25 y Gradle 9 deben estar migrados antes (ver java25-springboot4-gradle9-migration).
---
# Migración del scaffold Clean Architecture 4.7.x → 5.4.0

## Alcance
- Solo el plugin. No cambia código productivo ni tests. Spring Boot lo pasa a gestionar el plugin (5.4.0 → Spring Boot 4.2.0).
- Requisitos: scaffold 4.7.x (trae el actualizador `UpgradeY2026M11D07ScaffoldFive`), Gradle 9.x, Java 25 y `./gradlew clean build` en verde.

## Qué cubre el plugin v5 (convenciones)
| Aspecto | Detalle |
|---|---|
| Módulos | Plugin `co.com.bancolombia.cleanArchitecture.settings` descubre los módulos; sobran los `include` |
| Toolchain | `javaVersion` en `gradle.properties` (obligatorio) |
| Dependencias base | BOM de Spring Boot, Lombok, `reactor-core`, `reactor-extra`, `reactor-test`, `blockhound-junit-platform`, `spring-boot-starter-test`, `junit-platform-launcher` |
| Compilación y tests | `-Amapstruct.suppressGeneratorTimestamp=true`, `validateStructure`, `useJUnitPlatform`, `-XX:+AllowRedefinitionToAddDeleteMethods`, `-XX:+EnableDynamicAgentLoading` (clase `ChildConventionPlugin`) |
| Calidad | `jacocoTestReport`, `jacocoMergedReport`, propiedades base de Sonar |
| `app-service` | Plugin Spring Boot, todos los módulos como dependencia, `devtools` como `developmentOnly`, archunit, `bootJar` = `<proyecto>.jar`, `jar` deshabilitado, `explodedJar` |
| Resto de módulos | Dependencias a `:model` / `:usecase` y `spring-context` |

**No cubre** (restaurar a mano en el `build.gradle` raíz): `dependencyLocking`, overrides y `enforcedPlatform` de Jackson 2/3, logback/logstash, forzados de `resolutionStrategy`, tarea `wrapper`, BOM del AWS SDK.

## Pasos
1. **Respaldo**: rama o worktree aparte. Copiar `applications/app-service/gradle.lockfile` como referencia.
2. **Actualizador**: `cleanArchitectureVersion = '5.4.0'` y `./gradlew updateCleanArchitecture --git=FALSE`. El error "reading file ...dependencyMgmt.gradle" es esperado si no existe.
3. **Corregir lo que deja mal el actualizador**
   | Archivo | Problema | Corrección |
   |---|---|---|
   | `gradle.properties` | `javaVersion=17` | `javaVersion=25` |
   | `gradle.properties` | Agrega `org.gradle.caching`, `org.gradle.configuration-cache*`, `systemProp.sonar.gradle.skipCompile` | Quitarlas si no existían (no cambiar funcionalidades del build) |
   | `build.gradle` | `id 'info.solidsoft.pitest' apply false` | Quitarlo si no se usa |
   | `build.gradle` | `ext` mal indentado, variables sin uso (`javaLanguageVersion`, `blockhoundVersion`) | Reformatear y eliminarlas |
   | `app-service/build.gradle` | `developmentOnly(devtools)` rompe la configuración | Eliminar la línea; la agrega el plugin |
   | `*Test.java` | Renombra métodos de test | `git checkout -- '*Test.java'` |
   | Módulos vacíos | Quedan `gradle.lockfile` huérfanos | Eliminar la carpeta |
4. **Restaurar en el `build.gradle` raíz** (estructura de referencia):
   ```groovy
   allprojects {
       repositories { mavenCentral() }
       dependencyLocking { lockAllConfigurations() }
   }
   subprojects {
       configurations.configureEach {
           exclude group: 'io.projectreactor.addons', module: 'reactor-extra' // solo si no se usa
           if (!it.isCanBeResolved()) { resolutionStrategy.deactivateDependencyLocking() }
           resolutionStrategy.eachDependency { DependencyResolveDetails details -> /* forzados previos */ }
       }
       ext['jackson-2-bom.version'] = "${jacksonVersion}"
       ext['jackson-bom.version'] = "${jacksonToolsVersion}"
       dependencies {
           implementation platform("software.amazon.awssdk:bom:${awsSdkVersion}")
           if (!project.name.equalsIgnoreCase(modelModule) && !project.name.equalsIgnoreCase(useCaseModule)) {
               implementation "ch.qos.logback:logback-classic:${logbackVersion}"
               implementation "net.logstash.logback:logstash-logback-encoder:${logstashLogbackVersion}"
               implementation enforcedPlatform("com.fasterxml.jackson:jackson-bom:${jacksonVersion}")
               implementation enforcedPlatform("tools.jackson:jackson-bom:${jacksonToolsVersion}")
           }
       }
   }
   tasks.named('wrapper') { gradleVersion = "${gradleVersion}" }
   ```
   - El locking va **una sola vez, en `allprojects`**; dos bloques (raíz y `subprojects`) se leen como duplicados en la revisión.
   - Para saber si `reactor-extra` se usa: buscar `reactor\.(extra|retry|math|function|bool|swing|cache)` en `*.java`.
5. **Regenerar todos los lockfiles**: `build --write-locks` no actualiza las configuraciones que el build no resuelve y deja entradas viejas.
   ```powershell
   Get-ChildItem -Recurse -Filter gradle.lockfile | ?{ $_.FullName -notmatch '\\build\\' } | Remove-Item
   $projs = (./gradlew projects -q) | Select-String "Project '(:[\w\-]+)'" -AllMatches | % { $_.Matches.Groups[1].Value } | Sort-Object -Unique
   ./gradlew dependencies ($projs | % { "${_}:dependencies" }) --write-locks
   ```
6. **Validación** (ver lista al final).
7. **Commit**: `refactor: migrar scaffold clean architecture a 5.4.0`. Rollback sin commit: `git restore .`.

## Respuestas para la revisión del PR
- "¿Quién cubre blockhound, `-Amapstruct.suppressGeneratorTimestamp` y los `jvmArgs` sin `main.gradle`?" → El `ChildConventionPlugin` del scaffold. Evidencia: `blockhound-junit-platform` en los lockfiles y el argumento de mapstruct en el log de compilación.
- "Subió Spring Boot" → Lo gestiona el plugin; ninguna versión resuelta baja y Jackson se mantiene en la versión de `ext`.

## Verificación final
- [ ] `./gradlew clean build` sin `--write-locks` en verde, mismo número de tests.
- [ ] Un solo jar `<proyecto>.jar` en `applications/app-service/build/libs`, sin `-plain.jar` ni `spring-boot-devtools`.
- [ ] Lockfile de `app-service` comparado con el respaldo: ninguna versión baja; Jackson 2/3 en las versiones de `ext`.
- [ ] Arranque `Started MainApplication`, `/actuator/health` `UP`, OpenAPI con todos los endpoints.
- [ ] E2E diferencial de casos exitosos sin diferencias.
