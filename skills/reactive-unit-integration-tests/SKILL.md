---
name: reactive-unit-integration-tests
description: Tests unitarios y de integración reactivos con JUnit 5, StepVerifier, Mockito, WebTestClient y MockWebServer. Usar solo cuando el usuario pida tests. No usar para E2E de caja negra (ver e2e-differential-validation).
---
# Tests unitarios e integración (WebFlux / Hexagonal)
Solo cuando se piden tests explícitamente. Calidad: `sonar-best-practices`.
## Reglas
- **Contrato exacto**: status HTTP, códigos de error de negocio, tipo de excepción y campos obligatorios se validan con su valor exacto.
- **Datos volátiles**: no validar textos libres, fechas generadas ni IDs aleatorios; validar presencia y tipo.
- **Mocks**: `any()` si el argumento no es lo que se prueba; `eq()` o `ArgumentCaptor` si lo es.
- **Datos de prueba**: Object Mothers o Test Data Builders.
- **Reactivo**: siempre `StepVerifier` (`expectNext`, `expectErrorMatches`, `verifyComplete`). Sin `.block()`. `StepVerifier.withVirtualTime` para delays y timeouts.
- **Estilo**: AAA, un concepto por test, nombres `should[Resultado]_when[Condición]`.
- **Aserciones**: JUnit 5 con el esperado primero. Prohibida la palabra clave `assert`. Todo test tiene al menos una verificación. Sin `System.out`, `Thread.sleep()`, `@Disabled` sin motivo ni código comentado.
## Estrategia por capa
| Capa | Herramientas | Qué validar |
|---|---|---|
| Use case / dominio | JUnit 5 + Mockito, sin Spring | Reglas, bordes, propagación de errores |
| Entry point | `@WebFluxTest` + `WebTestClient` + mock de beans | Status, estructura, validaciones de entrada |
| Driven adapter | `MockWebServer` | Request (path, headers, body), mapeo de respuesta, 4xx/5xx y timeouts |
Usar las anotaciones y paquetes de la versión de Spring Boot del servicio:
- Boot 3.5: `@WebFluxTest` de `org.springframework.boot.test.autoconfigure.web.reactive`. Para mocks, `@MockitoBean` / `@MockitoSpyBean` en tests nuevos; si el módulo usa `@MockBean`, mantenerlo.
- Boot 4: `@WebFluxTest` de `org.springframework.boot.webflux.test.autoconfigure` (dependencia `spring-boot-webflux-test`) y `@MockitoBean`.
- Errores de serialización: `JsonProcessingException` (Jackson 2) o `JacksonException` (Jackson 3, unchecked), según el servicio.
## Flujo
1. **Análisis**: `src/test/java`, utilidades existentes y componentes a probar.
2. **Plan**: clases `*Test`, builders y matriz de escenarios (éxito, errores, bordes).
3. **Pausa de aprobación.**
4. **Implementación**: tests completos y compilables.
## Restricciones
- Tests solo para lo trabajado en la sesión. Sin modificar producción para facilitar pruebas.
- Cobertura objetivo 90% de las clases nuevas (meta, no bloqueante); reportar el valor de JaCoCo.
## Cierre
`./gradlew test` en verde, sin `assert` ni bloqueos, cobertura reportada, y `delivery-checklist`.
