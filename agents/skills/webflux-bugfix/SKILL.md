---
name: webflux-bugfix
description: Diagnóstico de causa raíz y corrección de bugs en servicios Spring WebFlux con Arquitectura Hexagonal, con pausa obligatoria de aprobación. Usar ante errores, timeouts o comportamientos incorrectos en producción o pruebas. No usar para funcionalidades nuevas (ver webflux-hexagonal-dev).
---
# Resolución y Corrección de Bugs (Spring WebFlux / Hexagonal)

Aplica las reglas de AGENTS.md (prioridad, código productivo existente, Git). Esta skill agrega el flujo de diagnóstico.

## Reglas
- **Mínimo cambio**: corrige la causa raíz y nada más; sin refactors de oportunidad.
- **Sin bloqueos**: sin `.block()` ni I/O síncrono; si es inevitable, `Mono.fromCallable(...).subscribeOn(Schedulers.boundedElastic())`.
- **Errores explícitos**: `onErrorMap` / `onErrorResume` coherentes con las excepciones de dominio existentes. Evitar `onErrorContinue`, que tiene efectos laterales en operadores aguas arriba.
- **Contrato de respuesta**: si la corrección cambia códigos HTTP, códigos de error, tipo de excepción o mensajes que ven web/app, dilo en el plan con el caso afectado.
- **Observabilidad**: logs con `{}`, datos sensibles enmascarados y el tipo de excepción (`error.getClass().getName()`) cuando el error pueda no traer mensaje (por ejemplo `ReadTimeoutException`).

## Flujo obligatorio
### Fase 1: Diagnóstico y plan
1. **Causa raíz**: dónde y por qué ocurre, con evidencia (log, stack trace, reproducción).
2. **Plan**: estrategia, archivos afectados, impacto en comportamiento (entrada → antes → después) y cómo se validará.
- Sin código corregido en esta fase.

### Fase 2: Pausa de aprobación
- Detente tras el plan y espera confirmación explícita.

### Fase 3: Aplicación (tras aprobación)
- Código completo y compilable de cada archivo afectado, sin pseudocódigo.
- Valida con build, tests y, si el bug es de integración, reproduce el escenario (WireMock con retardo, error HTTP, respuesta malformada) antes y después del cambio.

## Restricciones
- No generar tests salvo que se pidan. Si un cambio de firma rompe tests existentes, ajústalos al mínimo.
- Sin comentarios explicativos de la corrección en el código; la explicación va en el commit y en el PR.

## Verificación final
- [ ] La reproducción del bug falla antes y pasa después del cambio.
- [ ] Sin cambios de comportamiento no aprobados.
- [ ] `./gradlew clean build` en verde.
