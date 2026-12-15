---
name: webflux-hexagonal-dev
description: Desarrollo y refactorización de endpoints, casos de uso y adaptadores en Spring WebFlux con Arquitectura Hexagonal, usando las versiones que ya tiene el servicio. No usar para bugs (webflux-bugfix), tests (reactive-unit-integration-tests) ni migraciones.
---
# Desarrollo y refactorización (WebFlux / Hexagonal)
Detalle de estilo para **código nuevo**. El código existente conserva sus convenciones. Complementan: `reactive-non-blocking`, `hexagonal-architecture-java25`, `scope-and-regression-guard`.
## Estilo (código nuevo)
- **Endpoints**: `RouterFunction` + `HandlerFunction`; OpenAPI con `SpringdocRouteBuilder`, como los routers existentes.
- **Clientes externos**: `WebClient` con `ConnectionProvider` explícito (`maxIdleTime`, `maxLifeTime`) y timeouts de conexión, lectura y escritura configurables por entorno.
- **Modelos**: `record` con `List.copyOf()` para DTOs, commands y results nuevos. Si el módulo usa Lombok (`@Data`, `@Builder`, `@Jacksonized`), mantener su convención.
- **Mapeo**: MapStruct (`componentModel = "spring"` o `Mappers.getMapper`, según el módulo) o conversión explícita en los bordes. Sin `BeanUtils`.
- **Validación**: Jakarta Validation (`@Valid`, `@NotNull`, `@NotBlank`, `@Size`) en requests nuevos.
- **Errores**: traducir errores técnicos a `BusinessException` / `TechnicalException` + `TechnicalMessage` existentes.
- **Configuración**: `@ConfigurationProperties` y `${VAR:default}` en `application.yaml`. El valor por defecto debe reproducir el comportamiento actual. Documentar variables nuevas para la IaC.
- **Métodos**: de una responsabilidad; extraer cuando superen ~20 líneas o 3 parámetros y mejore la lectura.
- **Nombres**: `[Acción]UseCase`, `[Entidad]Router`, `[Entidad]Handler`, `[Entidad]Mapper`, `[Entidad]Adapter`, `[Entidad]Gateway`; constantes en `*Constant`.
- Guard clauses en lugar de anidar condiciones.
## Flujo
1. **Análisis**: paquetes, convenciones, DTOs, mappers y librerías del módulo.
2. **Propuesta**: archivos por capa, contratos, puertos IN/OUT, variables nuevas e impacto en comportamiento.
3. **Pausa de aprobación.**
4. **Implementación**: código completo y compilable.
5. **Validación**: `delivery-checklist`; si toca integraciones, E2E del flujo afectado.
## Restricciones
- Sin tests salvo que se pidan.
- Sin romper la separación de capas.
- Sin cambiar versiones de librerías.
## Referencia
`references/guia-arquitectura-y-desarrollo-backend.md`: operadores de Reactor, WebClient y Resilience4j.
