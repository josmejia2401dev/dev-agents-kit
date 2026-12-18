---
name: workflow-bugfix
description: Diagnóstico de causa raíz y corrección de bugs con pausa obligatoria de aprobación, en cualquier stack. Usar ante errores, timeouts o comportamientos incorrectos. No usar para funcionalidades nuevas.
---
# Corrección de bugs
Complementos: `scope-and-regression-guard` y, si el proyecto es reactivo, `reactive-principles`.
## Reglas
- **Mínimo cambio**: corregir la causa raíz y nada más.
- **Errores explícitos**: traducir y recuperar de forma coherente con las excepciones de dominio existentes.
- **Contrato de respuesta**: si la corrección cambia HTTP, código de error, tipo de excepción o mensaje, declararlo con la tabla entrada → antes → después.
- **Observabilidad**: logs con placeholders, datos sensibles enmascarados y el tipo de excepción cuando pueda no traer mensaje (por ejemplo un timeout).
## Flujo
### Fase 1: diagnóstico y plan (solo lectura)
1. **Reproducir**: log, stack trace o escenario mínimo (doble de prueba con retardo, error HTTP o respuesta malformada). Anotar el resultado actual.
2. **Causa raíz**: dónde y por qué, con evidencia.
3. **Plan**: estrategia, archivos, impacto en comportamiento y validación. Sin código corregido.
### Fase 2: pausa
Esperar confirmación explícita.
### Fase 3: aplicación
- Código completo y compilable en cada archivo afectado.
- Repetir la reproducción: debe fallar antes y pasar después.
## Restricciones
- Sin tests nuevos salvo que se pidan. Sin comentarios en el código que expliquen la corrección: va en el commit y el PR.
## Cierre
`delivery-checklist` más: reproducción verificada antes y después.
