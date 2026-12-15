# Guía de referencia: Reactor, WebClient y resiliencia
Complementa `webflux-hexagonal-dev` y `reactive-non-blocking`. La estructura de módulos está en `hexagonal-architecture-java25`.
## Operadores de Project Reactor
| Necesidad | Operador | Nota |
|---|---|---|
| Transformación síncrona | `map` | No usar para llamadas que devuelven `Mono`/`Flux` |
| Llamada asíncrona dependiente | `flatMap` | Concurrente en `Flux`; para orden, `concatMap` o `flatMapSequential` |
| Evaluación diferida | `Mono.defer`, `Mono.fromCallable` | Evita ejecutar lógica en el ensamblado |
| Vacío | `switchIfEmpty(Mono.defer(...))`, `defaultIfEmpty` | Sin `defer`, el alternativo se construye siempre |
| Combinar independientes | `Mono.zip`, `zipWhen` | Si uno falla, falla el conjunto |
| Ignorar resultado | `then`, `thenReturn` | |
| Efectos laterales | `doOnNext`, `doOnSuccess`, `doOnError`, `doFinally` | Solo log y métricas |
| Hilos | `subscribeOn(boundedElastic)` para bloqueo inevitable; `publishOn` cambia el hilo aguas abajo | |
| Errores | `onErrorMap`, `onErrorResume`, `onErrorReturn` | Evitar `onErrorContinue` |
## WebClient y pools de conexión
- Un `ConnectionProvider` por proveedor crítico, con `maxConnections`, `pendingAcquireTimeout`, `maxIdleTime` y `maxLifeTime`. Evita reutilizar conexiones que el servidor o un balanceador ya cerró (causa típica de `PrematureCloseException` y timeouts intermitentes).
- `maxIdleTime` menor que el idle timeout del servidor o balanceador.
- Timeouts por cliente: conexión (`CONNECT_TIMEOUT_MILLIS`), lectura y escritura (`ReadTimeoutHandler` / `WriteTimeoutHandler`).
- Si se firma el body (AWS SigV4), serializar con el **mismo** mapper que usa el codec del WebClient.
## Resilience4j (reactor)
- **Circuit Breaker**: `CLOSED` → `OPEN` → `HALF_OPEN`; protege dependencias caídas.
- **Retry**: backoff exponencial con jitter; solo errores transitorios y operaciones idempotentes.
- **TimeLimiter / `timeout`**: límite por llamada, coherente con los timeouts del cliente.
- **Bulkhead**: limita la concurrencia hacia un proveedor.
- Usar el artefacto de Resilience4j que corresponda a la versión de Spring Boot del servicio.
