---
name: stack-quarkus-reactive
description: Desarrollo en Quarkus reactivo con Mutiny (Uni/Multi), Vert.x, Hibernate Reactive y clientes reactivos, sin bloquear el event loop. Usar cuando el proyecto Quarkus sea reactivo. No usar para Quarkus imperativo (ver stack-quarkus).
---
# Quarkus reactivo (Mutiny / Vert.x)
Complementos: `stack-quarkus` (CDI, configuración, REST), `reactive-principles`, `arch-hexagonal`, `test-reactive`. Verificar APIs en quarkus.io/guides; cambian entre menores.
## Señales
Métodos que devuelven `Uni<T>` / `Multi<T>`, `io.smallrye.mutiny`, `quarkus-hibernate-reactive(-panache)`, clientes reactivos (PostgreSQL, Redis, Mongo, Kafka con Reactive Messaging).
## Modelo de ejecución
- Un método que devuelve `Uni`/`Multi` es **no bloqueante** y corre en el event loop (hilo de I/O). Bloquearlo lanza una excepción (`BlockingOperationNotAllowedException`) o degrada todo el servicio.
- Un método con firma directa (sin tipo reactivo) es bloqueante y corre en un worker.
- `@Blocking` / `@NonBlocking` fuerzan el modelo de ejecución de un método.
## Reglas (código nuevo)
- Devolver `Uni`/`Multi` de punta a punta. Sin `.await().indefinitely()`, `.await().atMost(...)` ni `.toCompletableFuture().get()` en el flujo.
- Trabajo bloqueante inevitable aislado: `Uni.createFrom().item(...).runSubscriptionOn(Infrastructure.getDefaultWorkerPool())`, o un método `@Blocking` en el borde.
- `Uni.createFrom().item(supplier)` o `.deferred(...)` para lo costoso: nada se ejecuta al ensamblar.
- Errores: `onFailure().transform(...)` para traducir a excepciones de dominio; `onFailure().recoverWithItem/Uni(...)` solo donde el contrato recupera. `ifNoItem().after(...).fail()` para timeouts.
- Reintentos: `onFailure().retry().withBackOff(...)` solo en idempotentes.
- Combinar: `Uni.combine().all().unis(...)`; `onItem().transformToUni(...)` para dependientes; `Multi` con `onItem().transformToUniAndMerge/Concatenate` según el orden.
- **Sin suscripciones internas**: no usar `.subscribe()` dentro de un flujo; para "disparar y olvidar", un `subscribe().with(ok, error)` explícito con log.
- Persistencia: Hibernate Reactive con Panache solo en el adaptador. Las operaciones corren en un contexto Vert.x y dentro de una transacción reactiva (`Panache.withTransaction`, `@WithTransaction`). No mezclar con Hibernate ORM bloqueante.
- Contexto: Quarkus propaga contexto (transacción, principal) con SmallRye Context Propagation. Sin `ThreadLocal` propio.
- Hilos virtuales: `@RunOnVirtualThread` es una alternativa **imperativa** (el método devuelve un tipo directo). No se usa dentro de un flujo reactivo.
- Fault Tolerance (retry, circuit breaker, timeout) con SmallRye Fault Tolerance, que admite tipos Mutiny.
## Referencias
`references/testing.md`.
## Verificación
- [ ] Ningún `await` ni `.get()` en el flujo.
- [ ] Todo bloqueo inevitable aislado en un worker.
- [ ] Errores traducidos a excepciones de dominio.
