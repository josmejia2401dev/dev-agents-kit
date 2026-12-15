---
name: hexagonal-architecture-java25
description: Ubicar clases por módulo y verificar la dirección de dependencias en la Arquitectura Hexagonal del scaffold Bancolombia (Java 25). Usar al crear clases o revisar fugas entre capas.
---
# Arquitectura Hexagonal (scaffold Bancolombia, Java 25)
## Módulos y dependencias
| Módulo | Contiene | Puede depender de |
|---|---|---|
| `domain/model` | Entidades, value objects, gateways (puertos OUT), excepciones de dominio | Solo JDK (y Lombok si el módulo ya lo usa) |
| `domain/usecase` | Orquestación de negocio, `[Acción]UseCase` | `model` y Reactor |
| `infrastructure/entry-points` | Routers, handlers, DTOs de entrada/salida, mappers hacia el dominio | `model`, `usecase`, Spring Web |
| `infrastructure/driven-adapters` | Implementan gateways (REST, DynamoDB, SQS), con sus DTOs | `model`, SDKs y clientes |
| `infrastructure/helpers` | Utilidades transversales | Lo mínimo |
| `applications/app-service` | Configuración y beans de casos de uso | Todos |
- Dirección: `entry-points` y `driven-adapters` → `usecase` → `model`. Nunca al revés.
- El scaffold valida estas reglas con ArchUnit en el build. No desactivarlas ni editarlas para que pase.
## Reglas
- El dominio no importa `org.springframework.*`, `tools.jackson.*`/`com.fasterxml.jackson.*` (salvo anotaciones que el módulo ya use), clases del SDK de AWS, `WebClient` ni DTOs de infraestructura.
- Un adaptador no devuelve su DTO externo al caso de uso: lo mapea a un modelo del dominio en el borde.
- Un caso de uso depende de gateways (interfaces), no de implementaciones.
- La traducción de errores técnicos a `BusinessException` / `TechnicalException` ocurre en el adaptador.
- Los beans de casos de uso se declaran en `app-service`; no se anota el caso de uso con `@Service` salvo que el módulo ya lo haga.
## Java 25 en código nuevo del dominio
- `record` para value objects, commands y results inmutables, con `List.copyOf()` en colecciones. Si el módulo usa Lombok (`@Data`, `@Builder`), mantener esa convención.
- `sealed interface` + `switch` con patrones para modelar resultados cerrados cuando elimina `instanceof` encadenados y simplifica el código. No introducirlos por estilo.
- Sin APIs en preview.
## Al detectar una fuga de capa
1. Señalar archivo e import.
2. Si el código es de la tarea, corregirlo con el mínimo cambio.
3. Si es código existente que la tarea no tocó, informarlo sin modificarlo.
