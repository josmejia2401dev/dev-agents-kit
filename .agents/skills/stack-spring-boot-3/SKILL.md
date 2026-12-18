---
name: stack-spring-boot-3
description: Convenciones de Spring Boot 3.x (Spring Framework 6, Jakarta EE, Jackson 2) y cómo escribir código nuevo compatible con 4.x. Usar cuando el proyecto use Spring Boot 3.x.
---
# Spring Boot 3.x
Se combina con `stack-spring-webflux` o `stack-spring-mvc` según el paradigma. **No se cambia de versión sin orden explícita.**
## Señales
Plugin `org.springframework.boot` 3.x o BOM `spring-boot-dependencies` 3.x; imports `jakarta.*`; Jackson en `com.fasterxml.jackson.*`.
## Convenciones
- Configuración con `@ConfigurationProperties` (constructor o `record`) y `${VAR:default}` en `application.yaml`. El default reproduce el comportamiento actual.
- Inyección por constructor. Sin `@Autowired` en atributos.
- Excepciones traducidas a las de dominio existentes; manejo global con el mecanismo del paradigma.
- Solo `jakarta.*`, nunca `javax.*`.
- Actuator y health según lo que ya expone el servicio.
## Tests
- Slices: `@WebFluxTest` (`org.springframework.boot.test.autoconfigure.web.reactive`), `@WebMvcTest` (`...web.servlet`).
- Mocks de beans: `@MockitoBean` / `@MockitoSpyBean` (desde Spring Framework 6.2) en tests nuevos; si el módulo usa `@MockBean`, mantenerlo.
## Compatibilidad con 4.x en código nuevo
- No usar APIs `@Deprecated` (el compilador avisa): 4.x remueve las deprecadas.
- Aislar `ObjectMapper` y excepciones de Jackson en adaptadores y configuración; no usarlos en el dominio. Las anotaciones `com.fasterxml.jackson.annotation` se mantienen.
- Comparar status con `statusCode().value()` en lugar de `equals` entre tipos distintos.
- Usar starters estándar; no depender de clases internas de autoconfiguración.
## Qué NO hacer
Subir versiones de Spring Boot, Jackson, Gradle o Java; cambiar imports de código existente; agregar dependencias de 4.x.
## Verificación
- [ ] Sin `javax.*` ni APIs deprecadas nuevas.
- [ ] Sin cambios de versión ni de lockfiles.
