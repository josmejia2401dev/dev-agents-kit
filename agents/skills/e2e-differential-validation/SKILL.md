---
name: e2e-differential-validation
description: Validación E2E diferencial de un microservicio levantando la versión base y la candidata contra los mismos dobles de prueba (WireMock para REST/XML, Moto o LocalStack para AWS) y comparando respuestas, llamadas salientes, firma SigV4, SQS, DynamoDB y logs. Usar para validar migraciones, upgrades de librerías o cambios de integración sin modificar src/main.
---
# Validación E2E diferencial

## Objetivo
Demostrar que la versión candidata se comporta igual que la base (o que las diferencias son las esperadas), sin tocar código productivo.

## Ubicación y alcance
- Harness local en `e2e/` (no versionado, ver AGENTS.md) y herramientas en `%USERPROFILE%\.cache\coalternativas-e2e\` (wiremock.jar, venv de Python con `moto[server]`).
- Versión base: `git worktree add --detach <ruta> <commit-base>` y `bootJar` ahí. Nunca cambiar de rama en el repo de trabajo.
- Dos instancias con los mismos dobles: base en `:8081` y candidata en `:8080`, cada una con su log (`e2e/logs/app-<target>.log`).

## Preparación
1. **Variables**: un script con todas las variables que exige `application.yaml` (los `${VAR}` sin valor por defecto) apuntando a WireMock (`:8089`) y Moto (`:5000`). Solo valores ficticios.
2. **AWS**: tablas DynamoDB con sus GSI, colas SQS y datos semilla mínimos.
3. **Stubs**: un mapping por proveedor con la respuesta OK real (JSON o XML). Los errores se agregan por escenario con prioridad 1 (`POST /__admin/mappings`).
4. **Payloads**: requests reales del canal (cifrados y planos).

## Qué comparar por escenario
- Respuesta: HTTP, `status.code` y body (decodificando campos cifrados si el stub de cifrado es reversible).
- Llamadas salientes (journal de WireMock): método, URL, cabeceras y body. En XML, contenido canónico, **orden de elementos** y atributos (por ejemplo `xsi:nil`). En JSON, contenido y orden de propiedades por separado.
- Firma SigV4: recalcularla sobre el body enviado.
- SQS: mensajes publicados por cola. DynamoDB: ítems resultantes.
- Logs: errores, datos sensibles en claro y número de ejecuciones del handler.
- Normalizar campos volátiles (fechas, UUID, epoch, `messageDate`, `transactionId`).

## Escenarios
- **Fase 1, éxito**: flujos completos por canal y variantes de negocio relevantes.
- **Fase 2, errores**: validaciones de entrada (400), 4xx/5xx y timeouts por proveedor, respuestas malformadas, reintentos/DLQ.
- Para cambios puntuales, ejecutar solo los escenarios del código modificado (`--only`).

## Notas operativas (Windows)
- Usar `127.0.0.1`, no `localhost`: `localhost` resuelve primero a IPv6 y cada llamada a Moto tarda unos 4 s.
- Moto deja entradas huérfanas en los GSI al borrar ítems: recrear las tablas en cada escenario.
- Esperar entre pasos (~2 s) cuando el servicio actualiza estado con `.subscribe()` asíncrono.
- No lanzar dos runners a la vez contra los mismos dobles; verificar procesos antes de relanzar.
- WireMock cierra conexiones inactivas a los 30 s por defecto; para medir pools (`maxIdleTime`), arrancarlo con `--jetty-idle-timeout 600000` y contar conexiones `Established` por proceso.
- Si `moto_server.exe` no existe en el venv, usar `python -m moto.server`.
- Logs en UTF-8: arrancar el jar con `-Dfile.encoding=UTF-8 -Dstdout.encoding=UTF-8`.

## Reporte
- Tabla por escenario: resultado base, resultado candidata y diferencias.
- Hallazgos clasificados (Alta/Media/Baja/Info), separando los causados por el cambio de los previos (presentes en ambas versiones).
- Al terminar, apagar todos los procesos (java, python, wiremock).
