---
name: delivery-checklist
description: Checklist único de cierre antes de declarar una tarea terminada. Usar al finalizar cualquier cambio de código o build.
---
# Checklist de entrega
Marca solo lo verificado. Lo no comprobado, repórtalo como tal. El comando de build y test lo da la skill `build-*` del perfil.
## Siempre
- [ ] Build y tests completos del proyecto en verde, sin regenerar archivos de bloqueo de dependencias. Reportar nº de tests (antes y después si hay línea base).
- [ ] Archivos de bloqueo de dependencias (lockfiles) sin cambios, salvo que la tarea sea de dependencias.
- [ ] `git diff --stat` solo con archivos de la tarea (`scope-and-regression-guard`).
- [ ] Sin cambios de comportamiento no aprobados.
## Código nuevo
- [ ] Paradigma coherente con el proyecto. Si es reactivo: sin bloqueos, `subscribe` interno ni I/O síncrono (`reactive-principles`).
- [ ] Sin fugas entre capas (`arch-hexagonal`).
- [ ] Logs con placeholders y datos sensibles enmascarados.
- [ ] Sin imports, variables o campos sin usar, ni literales repetidos (`quality-sonar-java`).
- [ ] Entrada validada y sin secretos (`principles-security`).
## Tests
- [ ] Cada test verifica algo; sin `assert` de Java; sin bloqueos ni esperas reales.
## Integraciones
- [ ] E2E diferencial de los escenarios afectados (`e2e-differential-validation`).
- [ ] Variables de entorno nuevas documentadas para la IaC, con defaults equivalentes al comportamiento actual.
## Reporte final
Resultado en una o dos líneas con números, bloqueos y lo no verificado. Sin pegar código.
