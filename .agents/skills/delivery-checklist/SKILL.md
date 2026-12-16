---
name: delivery-checklist
description: Checklist único de cierre antes de declarar una tarea terminada. Usar al finalizar cualquier cambio de código o build.
---
# Checklist de entrega
Marca solo lo verificado. Lo que no pudiste comprobar, repórtalo como tal.
## Siempre
- [ ] `./gradlew clean build` sin `--write-locks` en verde; reportar nº de tests (antes y después si hay línea base).
- [ ] Lockfiles sin cambios, salvo que la tarea sea de dependencias.
- [ ] `git diff --stat` solo con archivos de la tarea (ver `scope-and-regression-guard`).
- [ ] Sin cambios de comportamiento no aprobados.
## Si hay código nuevo
- [ ] Sin `.block()`, `Thread.sleep()`, `.subscribe()` interno ni I/O síncrono (ver `reactive-non-blocking`).
- [ ] Sin fugas entre capas hexagonales (ver `hexagonal-architecture-java25`).
- [ ] Logs con `{}` y datos sensibles enmascarados.
- [ ] Sin imports, variables o campos sin usar, ni literales repetidos (ver `sonar-best-practices`).
## Si hay tests
- [ ] Cada test verifica algo; sin `assert` de Java; sin `.block()` ni `Thread.sleep()`.
## Si hay integraciones o migración
- [ ] E2E diferencial de los escenarios afectados (ver `e2e-differential-validation`).
- [ ] Variables de entorno nuevas documentadas para la IaC, con valores por defecto equivalentes al comportamiento actual.
## Reporte final
Resultado en una o dos líneas con números, bloqueos y lo no verificado. Sin pegar código.
