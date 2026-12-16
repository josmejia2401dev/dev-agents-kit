---
name: webflux-bugfix
description: Diagnóstico de causa raíz y corrección de bugs en servicios Spring WebFlux con Arquitectura Hexagonal, con pausa obligatoria de aprobación. Usar ante errores, timeouts o comportamientos incorrectos. No usar para funcionalidades nuevas (ver webflux-hexagonal-dev).
---
# Corrección de bugs (WebFlux / Hexagonal)
Complementan: `reactive-non-blocking`, `scope-and-regression-guard`.
## Reglas
- **Mínimo cambio**: corregir la causa raíz y nada más.
- **Errores explícitos**: `onErrorMap` / `onErrorResume` coherentes con las excepciones de dominio existentes. Evitar `onErrorContinue`.
- **Contrato de respuesta**: si la corrección cambia HTTP, código de error, tipo de excepción o mensaje, declararlo en el plan con la tabla entrada → antes → después.
- **Observabilidad**: logs con `{}`, datos sensibles enmascarados y el tipo de excepción (`error.getClass().getName()`) cuando pueda no traer mensaje (por ejemplo `ReadTimeoutException`).
## Flujo
### Fase 1: diagnóstico y plan (solo lectura)
1. **Reproducir**: log, stack trace o escenario mínimo (WireMock con retardo, error HTTP o respuesta malformada). Anotar el resultado actual.
2. **Causa raíz**: dónde y por qué, con evidencia.
3. **Plan**: estrategia, archivos, impacto en comportamiento y validación. Sin código corregido en esta fase.
### Fase 2: pausa
Esperar confirmación explícita.
### Fase 3: aplicación
- Código completo y compilable en cada archivo afectado.
- Repetir la reproducción: debe fallar antes y pasar después.
## Restricciones
- Sin tests nuevos salvo que se pidan. Si un cambio de firma rompe tests existentes, ajustarlos al mínimo.
- Sin comentarios que expliquen la corrección en el código; va en el commit y el PR.
## Cierre
`delivery-checklist` más: reproducción verificada antes y después.
