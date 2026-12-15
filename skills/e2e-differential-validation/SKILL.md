---
name: e2e-differential-validation
description: Validación E2E diferencial de un microservicio levantando la versión base y la candidata contra los mismos dobles de prueba (WireMock para REST/XML, Moto o LocalStack para AWS) y comparando respuestas, llamadas salientes, firma SigV4, SQS, DynamoDB y logs. Usar para validar migraciones, upgrades de librerías o cambios de integración sin modificar src/main.
---
# Validación E2E diferencial
Demostrar que la candidata se comporta igual que la base (o que las diferencias son las esperadas), sin tocar `src/main` ni usar `@Profile` de prueba.
## Montaje
- Harness local en `e2e/` (no versionado). Detalles de herramientas, puertos y notas de Windows en `references/entorno-y-notas-operativas.md`.
- Base: `git worktree add --detach <ruta> <commit-base>` y `bootJar` allí. Nunca cambiar de rama en el repo de trabajo.
- Dos instancias contra los mismos dobles, cada una con su log (`e2e/logs/app-<target>.log`).
## Preparación
1. **Variables**: un script con todas las variables de `application.yaml` sin valor por defecto, apuntando a los dobles. Solo valores ficticios.
2. **AWS**: tablas DynamoDB (con GSI), colas SQS y datos semilla mínimos.
3. **Stubs**: un mapping por proveedor con la respuesta OK real. Los errores se agregan por escenario con prioridad 1.
4. **Payloads**: requests reales del canal (cifrados y planos).
## Qué comparar por escenario
- **Respuesta**: HTTP, `status.code` y body (decodificar campos cifrados si el stub es reversible).
- **Llamadas salientes** (journal de WireMock): método, URL, cabeceras y body. En XML: contenido canónico, orden de elementos y atributos (`xsi:nil`). En JSON: contenido y orden de propiedades por separado.
- **SigV4**: recalcular sobre el body enviado.
- **SQS** (mensajes por cola) y **DynamoDB** (ítems resultantes).
- **Logs**: errores, datos sensibles en claro y nº de ejecuciones del handler.
- Normalizar campos volátiles (fechas, UUID, epoch, `messageDate`, `transactionId`).
## Escenarios
- **Fase 1, éxito**: flujos completos por canal y variantes de negocio.
- **Fase 2, errores**: validaciones de entrada (400), 4xx/5xx y timeouts por proveedor, respuestas malformadas, reintentos/DLQ.
- Para cambios puntuales, solo los escenarios del código modificado (`--only`) más uno que demuestre la corrección.
## Reporte
- Tabla por escenario: resultado base, candidata y diferencias.
- Hallazgos clasificados (Alta/Media/Baja/Info), separando los causados por el cambio de los previos (presentes en ambas versiones).
- Al terminar, apagar todos los procesos (java, python, wiremock).
