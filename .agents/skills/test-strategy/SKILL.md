---
name: test-strategy
description: Estrategia de testing independiente del stack: qué probar por capa, contrato, datos de prueba, calidad y cobertura. Usar solo cuando el usuario pida tests o para reglas de dominio y casos límite. No usar para E2E de caja negra (ver e2e-differential-validation).
---
# Estrategia de testing
Complementos: `test-reactive` o `test-imperative` (según el paradigma) y las referencias de tests del stack detectado.
## Alcance
- Solo si se piden tests, o para reglas de dominio y casos límite del código nuevo.
- Tests solo de lo trabajado en la sesión. Sin modificar producción para facilitar pruebas.
- Si un cambio de firma rompe tests existentes, ajustarlos al mínimo.
## Qué probar por capa
| Capa | Tipo | Qué validar |
|---|---|---|
| Dominio y casos de uso | Unitario, sin framework, puertos simulados | Reglas, bordes, propagación de errores |
| Adaptador de entrada | Test de slice web o de endpoint | Status, estructura, validaciones de entrada |
| Adaptador de salida | Servidor HTTP simulado o contenedor | Request (ruta, cabeceras, body), mapeo de respuesta, 4xx/5xx y timeouts |
| Sistema completo | E2E de caja negra sobre el artefacto | Comportamiento extremo a extremo (`e2e-differential-validation`) |
## Reglas
- **Contrato exacto**: status HTTP, códigos de error de negocio, tipo de excepción y campos obligatorios con su valor exacto.
- **Datos volátiles**: no validar textos libres, fechas generadas ni IDs aleatorios; validar presencia y tipo.
- **Mocks**: matcher genérico si el argumento no es lo que se prueba; igualdad o captor si lo es.
- **Datos de prueba**: Object Mothers o Test Data Builders.
- **Estilo**: AAA, un concepto por test, nombres `should<Resultado>_when<Condición>`.
- **Aserciones**: las del framework de tests, esperado primero. Prohibida la palabra clave `assert`. Todo test verifica algo. Sin `System.out`, esperas por tiempo real, tests deshabilitados sin motivo ni código comentado.
- **Aislamiento**: sin orden entre tests ni estado compartido.
- **Cobertura**: objetivo 90% de las clases nuevas (meta, no bloqueante). Reportar el valor medido.
## Flujo
1. Análisis de `src/test` y utilidades existentes.
2. Plan: clases de test y matriz de escenarios (éxito, errores, bordes).
3. Pausa de aprobación.
4. Implementación completa y compilable.
## Cierre
- [ ] Suite en verde con el nº de tests reportado.
- [ ] Cada test tiene verificación; sin `assert` de Java.
- [ ] Sin issues de Sonar nuevos en los tests (`quality-sonar-java`).
