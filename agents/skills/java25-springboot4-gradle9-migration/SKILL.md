---
name: java25-springboot4-gradle9-migration
description: Migración de un microservicio Bancolombia/Nequi a Java 25, Spring Boot 4.x, Jackson 3 y Gradle 9.5.1 con versiones centralizadas. Usar cuando el servicio está en Java 17/21, Spring Boot 3.x o Gradle 8.x. No usar para migrar solo el scaffold (ver scaffold-v5-migration).
---
# Migración a Java 25, Spring Boot 4 y Gradle 9.5.1

## Reglas
- **Cero versiones quemadas** en los `build.gradle` de los módulos. Excepción: `com.tngtech.archunit:archunit`, que el scaffold reescribe con versión literal en cada build.
- **Centralización**: variables en `buildscript.ext` del `build.gradle` raíz, consumidas por interpolación (`"${springBootVersion}"`). `gradle.properties` no admite interpolación.
- **Código productivo**: solo cambios obligados por la migración (imports, excepciones renombradas, APIs removidas), sin alterar comportamiento. Ver "Código Productivo Existente" en AGENTS.md.
- **Versiones**: verificar en Maven Central / Gradle Plugin Portal el día de la ejecución. La tabla es una referencia.
- **Éxito**: build sin errores, tests en verde, lockfiles sincronizados, escaneo de vulnerabilidades del pipeline sin high/critical y despliegue en DEV con la imagen nueva.

## Parámetros de referencia (verificados en noviembre de 2026)
| Variable | Valor | Nota |
|---|---|---|
| `gradleVersion` | `9.5.1` | SHA-256: `bafc141b619ad6350fd975fc903156dd5c151998cc8b058e8c1044ab5f7b031f` |
| `javaLanguageVersion` | `25` | Con scaffold 5.x pasa a `javaVersion` en `gradle.properties` |
| `springBootVersion` | `4.1.2` | Con scaffold 5.4.0 lo gestiona el plugin (4.2.0) |
| `cleanArchitectureVersion` | `4.7.4` | Para 5.x, migrar después con `scaffold-v5-migration` |
| `lombokVersion` | `1.18.48` | Mínimo 1.18.44 para `@Jacksonized` con Jackson 3 |
| `mapstructVersion` | `1.6.3` | |
| `jacocoVersion` | `0.8.14` | |
| `logbackVersion` / `logstashLogbackVersion` | `1.6.5` / `9.0` | |
| `jacksonVersion` (BOM 2.x) | `2.22.4` | 2.22.1 tiene 7 CVE (ver dependency-cve-remediation) |
| `jacksonToolsVersion` (BOM 3.x) | `3.2.4` | |
| `awsSdkVersion` | `2.57.3` | |
| `springDocOpenApiVersion` | `3.1.1` | |
| `sonarVersion` | `7.6.0.18749` | |
| `resilience4jVersion` | `2.4.0` | Artefacto `resilience4j-spring-boot4` |

## Fases
0. **Diagnóstico (solo lectura)**
   - Leer archivos de build, `lombok.config`, `logback.xml`, `Dockerfile`, `azure-pipelines.yml` (anotar `country`).
   - Inventariar: `com.fasterxml.jackson.core|databind|dataformat`, `JsonProcessingException`, `@MockBean`, `@SpyBean`, `@WebFluxTest`, `HttpStatus.UNPROCESSABLE_ENTITY`, `.equals(HttpStatus.`, `javax.*`, `@Jacksonized`, versiones literales.
   - Línea base: build y tests con el JDK actual. Si `JAVA_HOME` ya es 25, usar el JDK anterior para la línea base.
   - Entregar el plan por fases y detenerse.
1. **Gradle 9.5.1**: wrapper + SHA-256, `tasks.named('wrapper') { gradleVersion = "${gradleVersion}" }`, `url = uri(...)`, `sourceCompatibility` dentro de `java {}`, `dependsOn` explícitos en `jacocoMergedReport` (incluido `test` de la raíz).
2. **Java 25**: `java.toolchain.languageVersion = JavaLanguageVersion.of(javaLanguageVersion)`, JaCoCo 0.8.14 en raíz y `subprojects`.
3. **Spring Boot 4 / Spring Framework 7**
   - Quitar forzados obsoletos (netty, reactor-netty, Jackson 2, `org.springframework`) y `reactor-extra` si no se usa.
   - `spring-boot-starter-aop` → `spring-boot-starter-aspectj` (el primero no existe en Boot 4).
   - `resilience4j-spring-boot3` → `resilience4j-spring-boot4`.
   - `@WebFluxTest` → `org.springframework.boot.webflux.test.autoconfigure.WebFluxTest` + `testImplementation 'org.springframework.boot:spring-boot-webflux-test'`.
   - `@MockBean`/`@SpyBean` → `@MockitoBean`/`@MockitoSpyBean`, si existen.
   - `statusCode().equals(HttpStatus.X)` → `statusCode().value() == HttpStatus.X.value()` (sin números literales).
   - No cambiar comparaciones entre enums `HttpStatus` (por ejemplo `HttpStatus.valueOf(n).equals(...)`) salvo que se pida: alterar cómo se trata un status no estándar cambia el tipo de excepción.
   - `spring-boot-devtools` como `developmentOnly`, no `runtimeOnly`, para que no entre en el `bootJar`.
4. **Jackson 3**
   - Imports `com.fasterxml.jackson.core|databind|dataformat` → `tools.jackson.*`. Las anotaciones siguen en `com.fasterxml.jackson.annotation`.
   - `JsonProcessingException` → `tools.jackson.core.JacksonException` (unchecked). En tests, simular con `InvalidDefinitionException.class`.
   - `lombok.config`: `lombok.jacksonized.jacksonVersion += 3`.
   - BOMs en `subprojects` (excepto `model` y `usecase`): `ext['jackson-2-bom.version']`, `ext['jackson-bom.version']` y `enforcedPlatform` de ambos.
   - **Valores por defecto distintos en Jackson 3** (riesgo de contrato, no rompen la compilación):
     - `MapperFeature.SORT_PROPERTIES_ALPHABETICALLY` activado: JSON y XML salen en orden alfabético.
     - `XmlWriteFeature.WRITE_NULLS_AS_XSI_NIL` activado: los nulos en XML salen como `xsi:nil="true"`.
     - Validar con el proveedor (por ejemplo Finacle). Si se cambia el orden del JSON, hacerlo en el mapper de Spring **y** en los codecs de WebClient a la vez; si no, se rompe la firma AWS SigV4 (el body firmado y el enviado difieren).
5. **Logging**: logback 1.6.5 y logstash-logback-encoder 9.0. Reemplazar `<jsonGeneratorDecorator>` por `<decorator>`; logstash 9 ignora el anterior y **deja de enmascarar** sin error. Buscar `Ignoring unknown property` en el arranque.
6. **Despliegue**: reemplazar `deployment/Dockerfile` y `azure-pipelines.yml` por las plantillas de `references/plantillas-despliegue.md`, conservando `country`. La imagen `#{imageDocker}#` y `#{java-opts}#` deben existir en la Library de cada ambiente.

## Cuidados durante la ejecución
- Los lockfiles viajan en el mismo commit que el cambio de dependencias.
- Si el locking falla con "Did not resolve ... forced", regenerar con `--write-locks`.
- El scaffold reescribe `applications/app-service/src/test/java/com/nequi/.gitignore` (solo fin de línea): revertirlo antes de commitear.
- Al desplegar, el tag de imagen de la task ECS debe tener la fecha del build actual. Un tag viejo indica que el pipeline no publicó la imagen.

## Verificación final
- [ ] `./gradlew clean build` sin `--write-locks` en verde, con el mismo número de tests que la línea base.
- [ ] Ninguna versión literal fuera de `buildscript.ext` (salvo archunit).
- [ ] `BOOT-INF/lib` sin `spring-boot-devtools`.
- [ ] Arranque con `Starting MainApplication using Java 25`, sin `Ignoring unknown property`.
- [ ] E2E diferencial de casos exitosos sin diferencias no explicadas (ver e2e-differential-validation).
- [ ] Escaneo de vulnerabilidades del pipeline aprobado.
