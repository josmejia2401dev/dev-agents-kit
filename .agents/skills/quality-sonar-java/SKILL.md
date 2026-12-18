---
name: quality-sonar-java
description: Reglas de Sonar para código Java nuevo, de producción y de tests. Usar al escribir código Java y al corregir issues de Sonar de un PR. No usar en proyectos de otro lenguaje.
---
# Calidad: reglas de Sonar (Java)
Todo código nuevo sale sin issues. Revisar mientras se escribe, no al final.
## Reglas
| Regla | Qué hacer |
|---|---|
| Tests sin aserciones (S2699) | Cada test verifica algo |
| Palabra clave `assert` | Prohibida, también en lambdas. Usar las aserciones del framework de tests |
| Literales duplicados (S1192) | Constante desde 3 repeticiones |
| Salida estándar (S106) | Sin `System.out` ni `printStackTrace`; logger con placeholders |
| Sin uso (S1128, S1481, S1068, S1144, S1172) | Eliminar imports, variables, campos, métodos y parámetros. Un parámetro impuesto por una interfaz se mantiene |
| Complejidad cognitiva (S3776) | Métodos simples; extraer privados con nombre claro |
| Excepciones genéricas (S112) | Excepciones de dominio |
| Logs (S2629) | Sin concatenar ni calcular argumentos costosos |
| Código comentado y TODO (S125, S1135) | No dejarlos |
| `Thread.sleep()` en tests (S2925) | Tiempo virtual o esperas del framework |
| Test deshabilitado sin motivo (S1607) | Indicar motivo o eliminar |
| Genéricos sin parametrizar (S3740) | Parametrizar |
| Recursos sin cerrar (S2095) | `try-with-resources` |
## Al corregir issues reportados
1. Ubicar archivo y línea del reporte.
2. ¿Es código de la tarea o existente? Si la tarea no lo tocó, informar y no modificar sin orden explícita.
3. Corregir con el mínimo cambio y sin alterar el comportamiento. Si es un test, que siga verificando lo mismo.
4. Validar con `delivery-checklist`.
5. Commit solo si se pide, con tipo `fix` o `test`.
