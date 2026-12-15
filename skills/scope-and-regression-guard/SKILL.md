---
name: scope-and-regression-guard
description: Mantener el diff acotado y detectar cambios de comportamiento en código productivo existente. Usar antes de editar src/main y antes de entregar cualquier cambio.
---
# Alcance y no-regresión
## Antes de editar
1. Definir en una frase qué archivos y comportamientos cubre la tarea. Lo demás queda fuera.
2. Comparar con la base: `git show <base>:<archivo>` de cada archivo de `src/main` a tocar.
3. Si la tarea necesita un cambio que altera comportamiento, parar y pedir aprobación con esta plantilla:
   | Caso | Entrada | Antes | Después |
   |---|---|---|---|
   | Ej.: proveedor responde 422 | `POST /x` con campo inválido | `BusinessException` → HTTP 400 | `TechnicalException` → HTTP 500 |
   Cuentan como cambio de comportamiento: tipo de excepción, código HTTP, código de error, estructura o mensaje de respuesta, orden de propiedades JSON/XML, valores por defecto de configuración, timeouts y reintentos.
## Mientras se edita
- Cambiar solo las líneas necesarias. Sin reformatear, reordenar imports, renombrar ni "limpiar" lo adyacente.
- No cambiar la versión de ninguna librería ni los lockfiles salvo que la tarea sea de dependencias.
- Cambio obligado por una librería: mínimo cambio y mismo comportamiento (imports, excepciones renombradas, APIs removidas).
- Mantener la convención del módulo (Lombok o records, estilo de logs, mappers) aunque no sea la preferida.
## Antes de entregar
```powershell
git status --short
git diff --stat
git diff -w --stat   # si difiere de la anterior, hay cambios solo de espacios o fin de línea
```
- [ ] Solo aparecen archivos de la tarea.
- [ ] Sin cambios solo de formato o fin de línea. Revertir los que reescriben herramientas (por ejemplo el `.gitignore` del scaffold).
- [ ] Sin imports, variables ni código nuevo sin usar.
- [ ] Cada cambio de comportamiento figura en la tabla aprobada.
- [ ] Observaciones sobre código no tocado informadas, no editadas.
## Riesgos reactivos de regresión
- Mover una operación de dentro a fuera de `defer`, o cambiar `flatMap` por `concatMap` (orden y concurrencia).
- Cambiar `onErrorResume` por `onErrorMap` (o al revés): altera si el flujo termina vacío o con error.
- Cambiar el mapper de Jackson sin cambiar el codec del WebClient: rompe firmas (SigV4) y el orden del body.
