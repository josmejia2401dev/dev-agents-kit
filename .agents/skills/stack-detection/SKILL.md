---
name: stack-detection
description: Identifica framework, versión, paradigma (reactivo, imperativo o mixto), lenguaje, build, arquitectura y librerías de test de un proyecto, y decide qué skills cargar. Usar al inicio de toda tarea no trivial y al llegar a un proyecto nuevo.
---
# Detección de stack (solo lectura)
## Qué leer (en este orden, solo lo necesario)
1. Manifiesto de build o dependencias: JVM (`build.gradle(.kts)`, `settings.gradle`, `gradle.properties`, `pom.xml`), Node (`package.json`), Python (`pyproject.toml`, `requirements.txt`), Go (`go.mod`), Rust (`Cargo.toml`), .NET (`*.csproj`), PHP (`composer.json`), Ruby (`Gemfile`).
2. Configuración: `application.yaml|properties`.
3. 3 a 5 imports de clases de entrada (routers, resources, handlers) y de adaptadores.
4. Estructura de carpetas y módulos.
## Señales
| Señal | Conclusión | Skills a cargar |
|---|---|---|
| Plugin o BOM `spring-boot` 3.x | Spring Boot 3 | `stack-spring-boot-3` |
| Plugin o BOM `spring-boot` 4.x | Spring Boot 4 | `stack-spring-boot-4` |
| `spring-boot-starter-webflux`, `Mono`/`Flux` | Spring reactivo | `stack-spring-webflux`, `reactive-principles`, `test-reactive` |
| `spring-boot-starter-web`, controladores `@RestController` | Spring imperativo | `stack-spring-mvc`, `test-imperative` |
| `io.quarkus` + `quarkus-rest` o `quarkus-resteasy*` | Quarkus | `stack-quarkus` |
| Quarkus con `Uni`/`Multi` (Mutiny), `quarkus-hibernate-reactive`, clientes reactivos | Quarkus reactivo | `stack-quarkus-reactive`, `reactive-principles`, `test-reactive` |
| Toolchain, `javaVersion`, `maven.compiler.release` = 21 | Java 21 | `lang-java-21` |
| Idem = 25 | Java 25 | `lang-java-25` |
| `build.gradle*` | Gradle | `build-gradle` |
| `pom.xml` | Maven | `build-maven` |
| Módulos `domain/model`, `usecase`, `entry-points`, `driven-adapters` o paquetes `domain`, `application`, `infrastructure` | Hexagonal | `arch-hexagonal` |
Para una tecnología nueva, añadir una fila aquí junto con su skill `stack-*`.
## Tecnología sin fila
1. Deducir lenguaje, framework y versión del manifiesto y de los imports de entrada. Dato dudoso: `desconocido`.
2. Deducir el paradigma: ¿el código de entrada es asíncrono de punta a punta (event loop, async/await, corrutinas, flujos) o bloqueante?
3. Trabajar con las skills agnósticas y los agentes. Seguir las convenciones del código existente.
4. Informar al usuario y proponer crear `stack-<x>`, `lang-<x>` y `build-<x>` con `.agents/templates/skill-template.md`. Contrastar sus reglas con la documentación oficial antes de escribirlas.
## Paradigma
- **Reactivo**: el entry point devuelve `Mono`/`Flux`/`Uni`/`Multi` o usa `RouterFunction`.
- **Imperativo**: devuelve tipos directos y usa JDBC/JPA/clientes bloqueantes.
- **Mixto**: un módulo es reactivo y otro no. El código nuevo sigue el paradigma del microservicio o módulo que se modifica. Si un mismo módulo mezcla ambos, preguntar.
## Salida (una línea)
`Stack: <framework y versión> | Paradigma: ... | Lenguaje: ... | Build: ... | Arquitectura: ... | Tests: ...`
- Dato no detectable: `desconocido`, sin suponer.
- Tecnología sin skill: informarlo, trabajar con las skills agnósticas y proponer crear un `stack-*` con `.agents/templates/skill-template.md`.
## Límites
No modifica archivos ni sube versiones. Detectar una versión antigua no autoriza a cambiarla.
