---
name: stack-spring-webflux
description: Desarrollo en Spring WebFlux y Project Reactor, 100% reactivo: endpoints funcionales, casos de uso, WebClient y errores. Usar cuando el proyecto Spring sea reactivo. No usar para bugs (workflow-bugfix) ni tests.
---
# Spring WebFlux (Reactor)
Complementos: `reactive-principles`, `arch-hexagonal`, y la versión (`stack-spring-boot-3|4`). Estilo para **código nuevo**; el código existente conserva sus convenciones.
## Señales
`spring-boot-starter-webflux`, `Mono`/`Flux`, `RouterFunction`.
## Estilo
- **Endpoints**: `RouterFunction` + `HandlerFunction`. Prohibido `@RestController` en código nuevo. OpenAPI como en los routers existentes (por ejemplo `SpringdocRouteBuilder`).
- **Flujos**: sin `.block()`, `Thread.sleep()`, JDBC ni `RestTemplate`; bloqueo inevitable con `Mono.fromCallable(...).subscribeOn(Schedulers.boundedElastic())`.
- **Clientes externos**: `WebClient` con `ConnectionProvider` explícito (`maxIdleTime`, `maxLifeTime`) y timeouts de conexión, lectura y escritura configurables por entorno.
- **Modelos**: `record` con `List.copyOf()`; si el módulo usa Lombok, mantener su convención.
- **Mapeo**: MapStruct o conversión explícita en el borde. Sin `BeanUtils`.
- **Validación**: Jakarta Validation en requests nuevos.
- **Errores**: `onErrorMap` a excepciones de dominio; `onErrorResume` solo donde el contrato recupera. Evitar `onErrorContinue`.
- **Configuración**: `@ConfigurationProperties` y `${VAR:default}` documentados para la IaC.
- **Nombres**: `[Acción]UseCase`, `[Entidad]Router`, `[Entidad]Handler`, `[Entidad]Mapper`, `[Entidad]Adapter`, `[Entidad]Gateway`; constantes en `*Constant`.
- **Contexto**: `contextWrite`; si el servicio usa Micrometer, `Hooks.enableAutomaticContextPropagation()` para MDC. Sin mecanismo propio.
## Flujo
1. Análisis del módulo. 2. Propuesta por capa. 3. **Pausa de aprobación.** 4. Implementación completa y compilable. 5. `delivery-checklist`.
## Referencias
- `references/guia-reactor-webclient-resilience.md`: operadores, WebClient y Resilience4j.
- `references/testing.md`: StepVerifier, WebTestClient y MockWebServer.
