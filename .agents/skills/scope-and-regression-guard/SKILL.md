---
name: scope-and-regression-guard
description: Mantener el diff acotado y detectar cambios de comportamiento en código productivo existente. Usar antes de editar código productivo y antes de entregar cualquier cambio.
---
# Alcance y no-regresión
## Antes de editar
1. Definir en una frase qué archivos y comportamientos cubre la tarea. Lo demás queda fuera.
2. Comparar con la base: `git show <base>:<archivo>` de cada archivo productivo a tocar.
3. Si el cambio altera comportamiento, parar y pedir aprobación con esta plantilla:
   | Caso | Entrada | Antes | Después |
   |---|---|---|---|
   | Ej.: proveedor responde 422 | `POST /x` con campo inválido | excepción de negocio → HTTP 400 | excepción técnica → HTTP 500 |
   Cuentan como cambio de comportamiento: tipo de excepción, código HTTP, código de error, estructura o mensaje de respuesta, orden de propiedades JSON/XML, valores por defecto de configuración, timeouts y reintentos.
## Mientras se edita
- Cambiar solo las líneas necesarias. Sin reformatear, reordenar imports, renombrar ni "limpiar" lo adyacente.
- Sin cambiar versiones de librerías ni lockfiles, salvo que la tarea sea de dependencias.
- Cambio obligado por una librería: mínimo cambio y mismo comportamiento.
- Mantener la convención del módulo (modelos, logs, mappers) aunque no sea la preferida.
## Antes de entregar
```powershell
git status --short
git diff --stat
git diff -w --stat   # si difiere de la anterior, hay cambios solo de espacios o fin de línea
```
- [ ] Solo aparecen archivos de la tarea.
- [ ] Sin cambios solo de formato o fin de línea. Revertir los que reescriben herramientas.
- [ ] Sin imports, variables ni código nuevo sin usar.
- [ ] Cada cambio de comportamiento figura en la tabla aprobada.
- [ ] Observaciones sobre código no tocado informadas, no editadas.
## Riesgos de regresión que se pasan por alto
- Mover una operación de dentro a fuera de una evaluación diferida, o cambiar concurrente por secuencial (orden y paralelismo).
- Cambiar recuperar-con-valor por traducir-error (o al revés): altera si el flujo termina vacío o con error.
- Cambiar el serializador de un lado sin cambiarlo del otro (cliente y servidor, o cuerpo firmado y enviado).
- Cambiar un valor por defecto de configuración que otro ambiente usa sin definir.
