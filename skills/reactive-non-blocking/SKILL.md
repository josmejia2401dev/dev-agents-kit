---
name: reactive-non-blocking
description: Escribir o revisar flujos Reactor sin bloquear el Event Loop en WebFlux. Usar al tocar Mono/Flux, clientes externos o contexto/MDC. No usar para ubicar clases por capa (ver hexagonal-architecture-java25).
---
# Reactividad sin bloqueo (WebFlux / Reactor)
## Bloqueos y su alternativa
| Evitar | Usar |
|---|---|
| `.block()`, `.blockFirst()`, `.toFuture().get()` | Componer con `map`/`flatMap`/`then`; devolver el `Mono`/`Flux` |
| `Thread.sleep()` | `Mono.delay`, `delayElement`, `retryWhen(Retry.backoff(...))` |
| JDBC, `RestTemplate`, `File`/`Files` síncronos, SDK síncrono | Cliente reactivo (`WebClient`, R2DBC, SDK async). Si no existe: `Mono.fromCallable(...).subscribeOn(Schedulers.boundedElastic())` |
| `.subscribe()` dentro de un flujo | `then`, `flatMap`, `zipWith`. Solo se permite un `subscribe` de "disparar y olvidar" explícito con `onErrorResume` y log |
| `synchronized`, `Lock`, `CompletableFuture.join()` en el flujo | Estado inmutable o `Mono.defer` por suscripción |
| Cómputo largo en el Event Loop | `publishOn(Schedulers.parallel())` o `boundedElastic` según sea CPU o bloqueo |
## Reglas de ensamblado
- **Lazy**: lo costoso o con efectos va en `Mono.defer` / `Mono.fromCallable`. `switchIfEmpty(Mono.defer(...))`, nunca con el alternativo ya construido.
- **Vacío vs. error**: no confundir `Mono.empty()` con error. `defaultIfEmpty`, `switchIfEmpty(Mono.error(...))` según el contrato existente.
- **Errores**: `onErrorMap` traduce a excepción de dominio, `onErrorResume` recupera, `onErrorReturn` valor fijo. Evitar `onErrorContinue` (efectos laterales aguas arriba).
- **Concurrencia**: `flatMap(fn, concurrency)` con límite explícito en `Flux` grandes; `concatMap` si el orden importa.
- **Efectos laterales**: `doOnNext`/`doOnError` solo para log y métricas, sin lógica de negocio.
- **Retry**: solo operaciones idempotentes y errores transitorios, con backoff y `filter`.
- **Timeouts**: `timeout` por llamada, coherente con los del cliente.
## Contexto, MDC y Java 25
- `ThreadLocal`/MDC no sobrevive a cambios de hilo. Usar `contextWrite` y, si el servicio ya usa Micrometer, `Hooks.enableAutomaticContextPropagation()`. No inventar un mecanismo propio.
- **Hilos virtuales**: no sustituyen WebFlux ni se mezclan en el flujo reactivo para "resolver" un bloqueo. El bloqueo inevitable va a `boundedElastic`.
- No introducir `StructuredTaskScope` (en preview) en código productivo.
## Detección
- Revisar el diff buscando: `.block(`, `Thread.sleep`, `.subscribe(`, `.get()` sobre futuros, `Files.read`, `new RestTemplate`, `JdbcTemplate`.
- Si el scaffold trae `blockhound-junit-platform`, los tests lo ejecutan. Un fallo de BlockHound es un bloqueo real: corregir el código, no el test.
## Revisión rápida de un flujo
- [ ] Cada rama devuelve un `Mono`/`Flux`, no `null` ni valores sueltos.
- [ ] Nada se ejecuta en ensamblado que deba ejecutarse en suscripción.
- [ ] Errores traducidos a excepciones de dominio existentes.
- [ ] Timeouts y límites de concurrencia explícitos en llamadas externas.
- [ ] Sin bloqueos ni `subscribe()` internos.
## Referencia
`webflux-hexagonal-dev/references/guia-arquitectura-y-desarrollo-backend.md`: tabla de operadores, WebClient y Resilience4j.
