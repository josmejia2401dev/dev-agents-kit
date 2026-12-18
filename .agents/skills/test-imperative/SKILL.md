---
name: test-imperative
description: Patrones para probar código imperativo (bloqueante) con tests unitarios y de integración. Usar solo al escribir tests de un proyecto imperativo. Para proyectos reactivos ver test-reactive.
---
# Tests imperativos
Base: `test-strategy`. Las herramientas concretas están en las referencias del stack (`stack-spring-mvc/references/testing.md`, `stack-quarkus/references/testing.md`).
## Reglas
- Unitarios sin framework de aplicación: construir la clase con sus puertos simulados.
- Integración con el contexto mínimo que necesite (slice web, persistencia) y recursos reales aislados (contenedores de pruebas) en lugar de simulacros de la base de datos.
- Excepciones: verificar tipo y mensaje relevante con `assertThrows` y el contrato exacto.
- Tiempo y azar: inyectar `Clock` y fuentes de aleatoriedad; sin `sleep`. Para asincronía real, esperas con condición y tiempo máximo (`Awaitility`) y solo si no hay alternativa.
- Transacciones: cada test deja la base limpia (rollback o recreación).
- Sin dependencia del orden de ejecución ni de datos de otros tests.
- Parametrizados (`@ParameterizedTest`) para variantes de una misma regla.
## Anti-patrones
- Mockear el objeto bajo prueba.
- Verificar solo que "no lanza excepción".
- Un test que valida varios comportamientos no relacionados.
## Cierre
- [ ] Cada test falla si se rompe la regla que dice probar.
- [ ] Sin `sleep`, orden implícito ni estado compartido.
