# Guía: Reactor, WebClient y resiliencia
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
| Concurrencia | `flatMap(fn, concurrency)` | Límite explícito en `Flux` grandes |
| Retry | `retryWhen(Retry.backoff(...).filter(...))` | Solo idempotentes y errores transitorios |
## WebClient y pools de conexión
- Un `ConnectionProvider` por proveedor crítico: `maxConnections`, `pendingAcquireTimeout`, `maxIdleTime`, `maxLifeTime`. Evita reutilizar conexiones que el servidor o un balanceador ya cerró (`PrematureCloseException`, timeouts intermitentes).
- `maxIdleTime` menor que el idle timeout del servidor o balanceador.
- Timeouts por cliente: `CONNECT_TIMEOUT_MILLIS`, `ReadTimeoutHandler`, `WriteTimeoutHandler`.
- Si se firma el body (por ejemplo AWS SigV4), serializar con el **mismo** mapper que usa el codec del WebClient.
## Resilience4j (reactor)
- **Circuit Breaker**: `CLOSED` → `OPEN` → `HALF_OPEN`; protege dependencias caídas.
- **Retry**: backoff exponencial con jitter; solo transitorios e idempotentes.
- **TimeLimiter / `timeout`**: coherente con los timeouts del cliente.
- **Bulkhead**: limita la concurrencia hacia un proveedor.
- Usar el artefacto que corresponda a la versión de Spring Boot del servicio.
