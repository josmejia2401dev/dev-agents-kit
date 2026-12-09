---
name: reactive-unit-integration-tests
description: Diseño e implementación de tests unitarios y de integración reactivos con JUnit 5, StepVerifier, Mockito, WebTestClient y MockWebServer en Spring Boot 4 / Jackson 3. Usar solo cuando el usuario pida tests. No usar para E2E de caja negra (ver e2e-differential-validation).
---
# Tests Unitarios e Integración (Spring WebFlux / Hexagonal)

Aplica las reglas de AGENTS.md. Esta skill solo se usa cuando se piden tests explícitamente.

## Reglas
### 1. Qué validar
- **Contrato exacto**: status HTTP, códigos de error de negocio, tipo de excepción y campos obligatorios de la respuesta se validan con su valor exacto; son el contrato con web/app.
- **Datos de prueba**: no validar textos libres, fechas generadas ni identificadores aleatorios; validar presencia y tipo.
- **Mocks**: `any()` cuando el argumento no es lo que se prueba; `eq()` o `ArgumentCaptor` cuando sí lo es.
- **Datos**: Object Mothers / Test Data Builders para respuestas sintéticas.

### 2. Estilo reactivo
- `StepVerifier` siempre (`expectNext`, `expectNextCount`, `expectErrorMatches`, `verifyComplete`). Prohibido `.block()`.
- `StepVerifier.withVirtualTime` para delays y timeouts.
- Patrón AAA, un concepto por test, nombres `should[Resultado]_when[Condición]`.

### 3. Estrategia por capa
| Capa | Herramientas | Qué validar |
|---|---|---|
| Use case / dominio | JUnit 5 + Mockito, sin Spring | Reglas, casos límite, propagación de errores |
| Entry point | `@WebFluxTest` (`org.springframework.boot.webflux.test.autoconfigure.WebFluxTest`, dependencia `spring-boot-webflux-test`) + `WebTestClient` + `@MockitoBean` | Status, estructura y validaciones de entrada |
| Driven adapter | `MockWebServer` | Request construido (path, headers, body), mapeo de respuesta, errores 4xx/5xx y timeouts |

### 4. Spring Boot 4 / Jackson 3
- `@MockBean` / `@SpyBean` → `@MockitoBean` / `@MockitoSpyBean`.
- Errores de serialización: `JacksonException` (unchecked); simular con `InvalidDefinitionException.class` o `mock(JacksonException.class)`.

## Flujo
1. **Análisis**: `src/test/java`, utilidades existentes y componentes a probar.
2. **Plan**: clases `*Test`, builders y matriz de escenarios (éxito, errores, bordes).
3. **Pausa de aprobación**.
4. **Implementación**: tests completos y compilables.

## Restricciones
- Tests solo para lo trabajado en la sesión.
- Sin modificar código de producción para facilitar pruebas.
- Cobertura objetivo: 90% de las clases nuevas (meta, no bloqueante; reportar el valor obtenido con JaCoCo).

## Verificación final
- [ ] `./gradlew test` en verde.
- [ ] Sin `.block()` ni `Thread.sleep()` en tests.
- [ ] Cobertura de las clases nuevas reportada.
