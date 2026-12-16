# Cobertura del plugin v5
## Qué cubre
| Aspecto | Detalle |
|---|---|
| Módulos | Plugin `co.com.bancolombia.cleanArchitecture.settings` descubre los módulos; sobran los `include` |
| Toolchain | `javaVersion` en `gradle.properties` (obligatorio) |
| Dependencias base | BOM de Spring Boot, Lombok, `reactor-core`, `reactor-extra`, `reactor-test`, `blockhound-junit-platform`, `spring-boot-starter-test`, `junit-platform-launcher` |
| Compilación y tests | `-Amapstruct.suppressGeneratorTimestamp=true`, `validateStructure`, `useJUnitPlatform`, `-XX:+AllowRedefinitionToAddDeleteMethods`, `-XX:+EnableDynamicAgentLoading` (clase `ChildConventionPlugin`) |
| Calidad | `jacocoTestReport`, `jacocoMergedReport`, propiedades base de Sonar |
| `app-service` | Plugin Spring Boot, todos los módulos como dependencia, `devtools` como `developmentOnly`, archunit, `bootJar` = `<proyecto>.jar`, `jar` deshabilitado, `explodedJar` |
| Resto de módulos | Dependencias a `:model` / `:usecase` y `spring-context` |
**No cubre** (restaurar a mano): `dependencyLocking`, overrides y `enforcedPlatform` de Jackson 2/3, logback/logstash, forzados de `resolutionStrategy`, tarea `wrapper`, BOM del AWS SDK.
## Estructura de referencia del `build.gradle` raíz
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
## Respuestas para la revisión del PR
- "¿Quién cubre blockhound, `-Amapstruct.suppressGeneratorTimestamp` y los `jvmArgs` sin `main.gradle`?" → El `ChildConventionPlugin`. Evidencia: `blockhound-junit-platform` en los lockfiles y el argumento de mapstruct en el log de compilación.
- "Subió Spring Boot" → Lo gestiona el plugin; ninguna versión resuelta baja y Jackson se mantiene en la versión de `ext`.
