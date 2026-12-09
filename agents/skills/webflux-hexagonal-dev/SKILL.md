---
name: webflux-hexagonal-dev
description: Desarrollo y refactorización de funcionalidades en Java 17-25, Spring Boot 3.x/4.x, Spring WebFlux, Project Reactor y Arquitectura Hexagonal (scaffold Bancolombia). Usar para endpoints, casos de uso, adaptadores o refactors. No usar para bugs (webflux-bugfix) ni para tests (reactive-unit-integration-tests).
---
# Desarrollo y Refactorización (Spring WebFlux / Hexagonal)

Aplica las reglas de AGENTS.md. Esta skill agrega el detalle de estilo para **código nuevo**; el código existente conserva sus convenciones.

## Reglas de estilo (código nuevo)
- **Reactivo**: `Mono.defer()` / `Mono.fromCallable()` para evaluación lazy; `timeout`, `retryWhen`, `onErrorMap`, `onErrorResume` para resiliencia; backpressure con `onBackpressureBuffer` / `onBackpressureDrop` cuando aplique.
- **Endpoints**: `RouterFunction` + `HandlerFunction`; documentación OpenAPI con `SpringdocRouteBuilder` y builders de operación, como en los routers existentes.
- **Clientes externos**: `WebClient` con pool de conexiones explícito (`ConnectionProvider` con `maxIdleTime` / `maxLifeTime`) y timeouts de conexión, lectura y escritura configurables por entorno.
- **Modelos**: `record` con colecciones defensivas (`List.copyOf()`) para DTOs, commands y results nuevos. Si el módulo ya usa Lombok (`@Data`, `@Builder`, `@Jacksonized`), mantén la convención del módulo.
- **Mapeo**: MapStruct (`componentModel = "spring"` o `Mappers.getMapper`, según el módulo) o conversiones explícitas y simples en los bordes. Sin `BeanUtils`.
- **Validación**: Jakarta Validation (`@Valid`, `@NotNull`, `@NotBlank`, `@Size`) en requests nuevos.
- **Errores**: traducir errores técnicos a excepciones de dominio existentes (`BusinessException`, `TechnicalException` + `TechnicalMessage`).
- **Configuración**: propiedades con `@ConfigurationProperties` y valores por defecto en `application.yaml` (`${VAR:default}`); documentar las variables nuevas para la IaC.
- **Métodos**: cortos y de una responsabilidad; extraer cuando superen ~20 líneas o 3 parámetros y mejore la lectura.
- **Nombres**: `[Acción]UseCase`, `[Entidad]Router`, `[Entidad]Handler`, `[Entidad]Mapper`, `[Entidad]Adapter`, `[Entidad]Gateway`; constantes en `*Constant` en lugar de literales.

## Flujo
1. **Análisis**: paquetes, convenciones, DTOs, mappers y librerías existentes del módulo.
2. **Propuesta**: archivos por capa (entry points, use cases, driven adapters, mappers), contratos, puertos IN/OUT, variables de entorno nuevas e impacto en comportamiento.
3. **Pausa de aprobación**.
4. **Implementación**: código completo y compilable.
5. **Validación**: build y, si toca integraciones, E2E del flujo afectado.

## Restricciones
- No generar tests en este flujo salvo que se pidan.
- Prohibido romper la separación de capas hexagonales.

## Referencia
`references/guia-arquitectura-y-desarrollo-backend.md`: operadores de Reactor, resiliencia y patrones de diseño.
