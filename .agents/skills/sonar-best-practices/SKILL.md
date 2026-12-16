---
name: sonar-best-practices
description: Reglas de Sonar para código Java nuevo, de producción y de tests. Usar siempre al escribir código nuevo y al corregir issues de Sonar de un PR.
---
# Buenas prácticas de Sonar (Java / WebFlux)
Todo código nuevo sale sin issues. Revisar mientras se escribe, no al final.
## Reglas
| Regla | Qué hacer |
|---|---|
| Tests sin aserciones (S2699) | Cada test verifica algo: aserción JUnit, `StepVerifier` o `verify(...)` |
| Palabra clave `assert` | Prohibida, también en lambdas (`.value(...)`). Usar `assertEquals(esperado, actual)`, `assertTrue`, `assertThrows`, `assertAll` |
| Literales duplicados (S1192) | Constante `static final` desde 3 repeticiones |
| Salida estándar (S106) | Sin `System.out` ni `printStackTrace`; logger con `{}` |
| Sin uso (S1128, S1481, S1068, S1144, S1172) | Eliminar imports, variables, campos, métodos y parámetros. Un parámetro impuesto por una interfaz se mantiene |
| Complejidad cognitiva (S3776) | Métodos simples; extraer privados con nombre claro |
| Excepciones genéricas (S112) | `BusinessException` o `TechnicalException` del dominio |
| Logs (S2629) | Sin concatenar ni calcular argumentos costosos |
| Código comentado y TODO (S125, S1135) | No dejarlos |
| `Thread.sleep()` en tests (S2925) | `StepVerifier.withVirtualTime` o esperas del framework |
| `@Disabled` sin motivo (S1607) | Indicar motivo o eliminar |
| Genéricos sin parametrizar (S3740) | Parametrizar |
| Recursos sin cerrar (S2095) | `try-with-resources` |
En tests aplica además `reactive-unit-integration-tests`.
## Al corregir issues reportados
1. Ubicar archivo y línea del reporte.
2. ¿Es código de la tarea o existente? Si la tarea no lo tocó, informar y no modificar sin orden explícita.
3. Corregir con el mínimo cambio y sin alterar el comportamiento productivo. Si es un test, que siga verificando lo mismo.
4. Validar con `delivery-checklist`.
5. Commit solo si se pide, con tipo `fix` o `test`.
