---
name: test-reactive
description: Patrones para probar código reactivo sin bloquear ni usar esperas reales. Usar solo al escribir tests de un proyecto reactivo. Para proyectos imperativos ver test-imperative.
---
# Tests reactivos
Base: `test-strategy`. Las herramientas concretas están en las referencias del stack (`stack-spring-webflux/references/testing.md`, `stack-quarkus-reactive/references/testing.md`).
## Reglas
- Verificar el flujo con el verificador del stack (`StepVerifier`, `UniAssertSubscriber` o `UniAsserter`), nunca esperando el resultado con un bloqueo.
- Éxito, vacío y error son tres escenarios distintos; probar cada uno con el tipo de error exacto.
- Tiempo: reloj virtual para delays, timeouts y reintentos. Sin `sleep`.
- Verificar que el flujo **no se ejecuta hasta la suscripción** cuando el diseño lo exige (efectos diferidos).
- Efectos: confirmar con `verify(...)` que los puertos se llaman con los argumentos esperados, y que no se llaman en las ramas de error.
- Adaptadores de salida: servidor HTTP simulado que devuelva 4xx, 5xx, cuerpo malformado y respuesta lenta (timeout).
- Detección de bloqueos: si el proyecto trae detector (por ejemplo BlockHound), mantenerlo activo. Un fallo es un bloqueo real: corregir el código, no el test.
- Pruebas de concurrencia o backpressure: acotarlas con tamaño y tiempo virtual.
## Anti-patrones
- Esperar con `block`/`await` para aserciones.
- `sleep` para "dar tiempo".
- Ignorar el flujo devuelto (el test pasa sin ejecutar nada).
- Mockear el operador en lugar del puerto.
## Cierre
- [ ] Cada flujo se verifica hasta su terminación (completa o con error esperado).
- [ ] Sin bloqueos ni esperas reales.
