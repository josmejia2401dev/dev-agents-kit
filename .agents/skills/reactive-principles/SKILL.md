---
name: reactive-principles
description: Principios de programación reactiva sin bloqueo, independientes de la librería y del lenguaje. Usar al escribir o revisar flujos reactivos, clientes externos o propagación de contexto. No usar para código imperativo.
---
# Reactividad sin bloqueo
Aplica solo si el proyecto es reactivo. Los operadores y las herramientas concretas están en el perfil del stack detectado (`stack-*`).
## Principios
1. **El hilo de eventos nunca se bloquea.** Prohibido esperar un resultado (`block`, `await`, `join`, `get`) dentro de un flujo o en un hilo de eventos.
2. **El flujo es la única salida.** Cada rama devuelve el tipo reactivo; no devuelve `null` ni valores sueltos ni dispara trabajo "aparte".
3. **Nada se ejecuta al ensamblar.** Lo costoso o con efectos se difiere hasta la suscripción.
4. **Sin suscripciones internas.** Componer en lugar de suscribirse dentro de un flujo (se pierden errores, contexto y cancelación). Un "disparar y olvidar" explícito lleva su propio manejo de error y log.
5. **Errores explícitos.** Traducir a excepciones de dominio; recuperar solo donde el contrato lo define; no tragar errores.
6. **Límites explícitos.** Timeouts por llamada, concurrencia acotada y backpressure definidos.
7. **Aislar lo bloqueante.** Si una librería no tiene versión reactiva, ejecutarla en el pool dedicado a bloqueo del stack, nunca en el hilo de eventos.
## Bloqueos habituales
| Evitar | Alternativa |
|---|---|
| Esperar el resultado de un futuro o flujo | Componer y devolver el flujo |
| `sleep` | Operador de retardo del stack |
| Acceso a base de datos, clientes HTTP o SDK síncronos, I/O de archivos síncrono | Cliente reactivo; si no existe, pool de bloqueo |
| Estado compartido mutable, `synchronized`, locks | Estado inmutable; estado por suscripción |
| Cómputo largo en el hilo de eventos | Scheduler/pool de cómputo |
## Contexto
El contexto ligado al hilo (variables de hilo, MDC) no sobrevive a cambios de hilo. Usar el mecanismo de contexto del stack, no uno propio.
## Hilos virtuales
Los hilos ligeros del lenguaje (virtuales, corrutinas, goroutines) no sustituyen un flujo reactivo ni resuelven un bloqueo dentro de él. Son una alternativa imperativa; no se mezclan en el mismo flujo.
## Detección en un diff
Buscar esperas del resultado (`block`, `await`, `join`, `get` sobre futuros), `sleep`, suscripciones dentro de un flujo y clientes o I/O síncronos. Las firmas exactas están en el `stack-*` del proyecto.
## Revisión rápida
- [ ] Todas las ramas devuelven el flujo.
- [ ] Sin bloqueos ni suscripciones internas.
- [ ] Errores traducidos a excepciones de dominio existentes.
- [ ] Timeouts y límites de concurrencia en llamadas externas.
- [ ] Lo diferido está diferido.
