# Guía de referencia: Reactor, resiliencia y patrones

Complementa `webflux-hexagonal-dev/SKILL.md`. Contenido práctico, orientado a este tipo de microservicio.

## Operadores de Project Reactor
| Necesidad | Operador | Nota |
|---|---|---|
| Transformación síncrona | `map` | No usar para llamadas que devuelven `Mono`/`Flux` |
| Llamada asíncrona dependiente | `flatMap` | Concurrente en `Flux`; para orden estricto, `concatMap` o `flatMapSequential` |
| Evaluación diferida | `Mono.defer`, `Mono.fromCallable` | Evita ejecutar lógica en el ensamblado |
| Vacío | `switchIfEmpty(Mono.defer(...))`, `defaultIfEmpty` | Sin `defer`, el alternativo se construye siempre |
| Combinar resultados independientes | `Mono.zip`, `zipWhen` | Si uno falla, falla el conjunto |
| Ignorar resultado | `then`, `thenReturn` | |
| Efectos laterales | `doOnNext`, `doOnSuccess`, `doOnError`, `doFinally` | Solo log/métricas; sin lógica de negocio |
| Hilos | `subscribeOn(boundedElastic)` para bloqueo inevitable; `publishOn` cambia el hilo aguas abajo | |
| Errores | `onErrorMap` (traducir), `onErrorResume` (recuperar), `onErrorReturn` (valor fijo) | Evitar `onErrorContinue` |

**Antipatrones**: `.subscribe()` dentro de un flujo (pierde errores y contexto; usar `then`/`flatMap`), `.block()`, `Thread.sleep()`, construir `Mono` costosos fuera de `defer`.

## WebClient y pools de conexión
- Un `ConnectionProvider` por proveedor crítico, con `maxConnections`, `pendingAcquireTimeout`, `maxIdleTime` y `maxLifeTime`: evita reutilizar conexiones que el servidor o un balanceador ya cerró (causa típica de `PrematureCloseException` y timeouts intermitentes).
- `maxIdleTime` debe ser menor que el idle timeout del servidor/balanceador.
- Las conexiones inactivas se descartan al pedirlas del pool o en `evictInBackground`.
- Timeouts: conexión (`CONNECT_TIMEOUT_MILLIS`), lectura y escritura (`ReadTimeoutHandler`/`WriteTimeoutHandler`) por cliente.
- Si se firma el body (AWS SigV4), serializar con el **mismo** mapper que usa el codec del WebClient.

## Resilience4j (reactor)
- **Circuit Breaker**: estados `CLOSED` → `OPEN` → `HALF_OPEN`; protege dependencias caídas.
- **Retry**: backoff exponencial con jitter; solo para errores transitorios y operaciones idempotentes.
- **TimeLimiter / `timeout`**: límite por llamada, coherente con los timeouts del cliente.
- **Bulkhead**: limita la concurrencia hacia un proveedor.

## Arquitectura hexagonal (scaffold Bancolombia)
- `domain/model`: entidades, value objects, gateways (puertos OUT) y excepciones de dominio. Sin dependencias de frameworks.
- `domain/usecase`: orquestación de negocio; depende solo de `model`.
- `infrastructure/entry-points`: routers y handlers (puertos IN), DTOs de entrada/salida y mappers hacia el dominio.
- `infrastructure/driven-adapters`: implementaciones de gateways (REST, DynamoDB, SQS) y sus DTOs.
- `infrastructure/helpers`: utilidades transversales.
- `applications/app-service`: configuración y ensamblado (beans de casos de uso).
- Las reglas de ArchUnit del scaffold validan estas dependencias en el build.

## Principios
- **KISS / YAGNI**: la solución más simple que cumple el requisito actual.
- **DRY**: una sola fuente para cada regla o constante.
- **SOLID**: responsabilidades únicas, dependencias hacia abstracciones (gateways), interfaces pequeñas.
- **Guard clauses**: validar y salir temprano en lugar de anidar condiciones.
