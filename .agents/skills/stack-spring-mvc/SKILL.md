---
name: stack-spring-mvc
description: Desarrollo en Spring MVC imperativo (servlet, bloqueante): controladores, servicios, persistencia y errores. Usar cuando el proyecto Spring sea imperativo. No usar para proyectos reactivos (ver stack-spring-webflux).
---
# Spring MVC (imperativo)
Complementos: `arch-hexagonal`, `principles-solid-clean`, y la versión (`stack-spring-boot-3|4`). El código nuevo es imperativo: no introducir `Mono`/`Flux` en un servicio imperativo.
## Señales
`spring-boot-starter-web`, `@RestController`/`@Controller`, JPA/JDBC.
## Estilo
- **Endpoints**: `@RestController` delgados que delegan en un caso de uso; sin lógica de negocio. Si el proyecto ya usa `RouterFunction` imperativo, mantenerlo.
- **Inyección**: constructor, campos `final`.
- **Transacciones**: `@Transactional` en el caso de uso o servicio, nunca en el controlador. Lecturas con `readOnly = true`.
- **Persistencia**: consultas parametrizadas; evitar N+1 (fetch join o proyecciones); sin entidades JPA fuera del adaptador.
- **Validación**: Jakarta Validation (`@Valid`) en requests; errores con `@RestControllerAdvice` mapeando a la respuesta existente.
- **Clientes externos**: `RestClient` o el cliente que el módulo ya use, con timeouts de conexión y lectura configurables.
- **Hilos**: si se evalúan hilos virtuales, cambia el modelo de ejecución del servicio: solo con orden explícita y revisando `ThreadLocal`, pools y pinning.
- **Modelos**: `record` para DTOs; si el módulo usa Lombok, mantenerlo.
## Referencias
`references/testing.md`.
## Verificación
- [ ] Controladores sin lógica de negocio.
- [ ] Sin entidades de persistencia fuera del adaptador.
- [ ] Timeouts explícitos en clientes externos.
