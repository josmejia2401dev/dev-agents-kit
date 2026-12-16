---
name: java25-springboot4-gradle9-migration
description: Migración de un microservicio a Java 25, Spring Boot 4.x, Jackson 3 y Gradle 9.x con versiones centralizadas. Usar SOLO cuando el usuario pida migrar. No usar para migrar solo el scaffold (ver scaffold-v5-migration) ni para preparar código nuevo (ver springboot-3.5-to-4-readiness).
---
# Migración a Java 25, Spring Boot 4 y Gradle 9
**Solo con orden explícita.** Sin ella, cada servicio conserva sus versiones.
## Reglas
- **Versiones**: ninguna viene de este documento. Verificarlas el día de la ejecución: Maven Central (`maven-metadata.xml`), Gradle Plugin Portal y `https://services.gradle.org/versions/current` (el SHA-256 del wrapper, en la página oficial de checksums). Las versiones objetivo de Spring Boot, Jackson y librerías conviene confirmarlas con el usuario.
- **Cero versiones quemadas** en módulos; todo en `buildscript.ext` (ver `gradle9-build-conventions`).
- **Código productivo**: solo cambios obligados por la migración, sin alterar comportamiento (ver `scope-and-regression-guard`).
- **Éxito**: build sin errores, tests en verde con el mismo nº de tests, lockfiles sincronizados, escaneo del pipeline sin high/critical y despliegue en DEV con la imagen nueva.
## Fases
0. **Diagnóstico (solo lectura)**
   - Leer archivos de build, `lombok.config`, `logback.xml`, `Dockerfile`, `azure-pipelines.yml` (anotar `country`).
   - Inventariar: `com.fasterxml.jackson.core|databind|dataformat`, `JsonProcessingException`, `@MockBean`, `@SpyBean`, `@WebFluxTest`, `HttpStatus.UNPROCESSABLE_ENTITY`, `.equals(HttpStatus.`, `javax.*`, `@Jacksonized`, versiones literales.
   - Línea base: build y tests con el JDK actual (si `JAVA_HOME` ya es 25, usar el anterior).
   - Entregar el plan por fases y detenerse.
1. **Gradle 9**: wrapper con SHA-256, `tasks.named('wrapper') { gradleVersion = "${gradleVersion}" }`, `url = uri(...)`, `sourceCompatibility` dentro de `java {}`, `dependsOn` explícitos en `jacocoMergedReport` (incluido `test` de la raíz).
2. **Java 25**: `java.toolchain.languageVersion = JavaLanguageVersion.of(javaLanguageVersion)` y JaCoCo compatible con Java 25 (verificar versión).
3. **Spring Boot 4 / Framework 7**
   - Quitar forzados obsoletos (netty, reactor-netty, Jackson 2, `org.springframework`) y `reactor-extra` si no se usa.
   - `spring-boot-starter-aop` → `spring-boot-starter-aspectj`.
   - `resilience4j-spring-boot3` → `resilience4j-spring-boot4`.
   - `@WebFluxTest` → `org.springframework.boot.webflux.test.autoconfigure.WebFluxTest` + `testImplementation 'org.springframework.boot:spring-boot-webflux-test'`.
   - `@MockBean`/`@SpyBean` → `@MockitoBean`/`@MockitoSpyBean`.
   - `statusCode().equals(HttpStatus.X)` → `statusCode().value() == HttpStatus.X.value()` (sin números literales).
   - No cambiar comparaciones entre enums `HttpStatus` (por ejemplo `HttpStatus.valueOf(n).equals(...)`): alterar cómo se trata un status no estándar cambia el tipo de excepción.
   - `spring-boot-devtools` como `developmentOnly`, no `runtimeOnly`.
4. **Jackson 3**: ver `references/jackson3.md` (imports, excepciones, BOMs y valores por defecto que cambian el contrato).
5. **Logging**: logback y logstash-logback-encoder compatibles (verificar). Reemplazar `<jsonGeneratorDecorator>` por `<decorator>`: el encoder nuevo ignora el anterior y **deja de enmascarar** sin error. Buscar `Ignoring unknown property` al arrancar.
6. **Despliegue**: reemplazar `deployment/Dockerfile` y `azure-pipelines.yml` por `references/plantillas-despliegue.md`, conservando `country`. `#{imageDocker}#` y `#{java-opts}#` deben existir en la Library de cada ambiente.
## Cuidados
- Lockfiles en el mismo commit que el cambio de dependencias. "Did not resolve ... forced": regenerar con `--write-locks`.
- El scaffold reescribe `applications/app-service/src/test/java/com/nequi/.gitignore` (solo fin de línea): revertirlo.
- Tras desplegar, el tag de imagen de la task ECS debe tener la fecha del build. Un tag viejo indica que el pipeline no publicó la imagen.
## Verificación final
- [ ] `./gradlew clean build` sin `--write-locks` en verde, mismo nº de tests que la línea base.
- [ ] Sin versiones literales fuera de `buildscript.ext` (salvo archunit).
- [ ] `BOOT-INF/lib` sin `spring-boot-devtools`.
- [ ] Arranque en Java 25 sin `Ignoring unknown property`.
- [ ] E2E diferencial de casos exitosos sin diferencias no explicadas (`e2e-differential-validation`).
- [ ] Escaneo de vulnerabilidades aprobado.
