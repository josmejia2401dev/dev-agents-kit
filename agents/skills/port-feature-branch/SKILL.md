---
name: port-feature-branch
description: Llevar a develop solo el código productivo de una rama antigua (creada sobre una base anterior, por ejemplo antes de una migración), sin traer cambios de librerías ni historia obsoleta. Usar cuando una funcionalidad quedó en una rama que no se pudo desplegar.
---
# Portar cambios de una rama antigua a develop

## Principio
**develop prima**: es la base que funciona. De la rama antigua solo se trae el código productivo de la funcionalidad.

## Diagnóstico (solo lectura)
1. `git fetch origin` (lo ejecuta el usuario si el agente no tiene credenciales).
2. Commits pendientes: `git log --oneline --no-merges origin/develop..origin/<rama>`.
3. Base común: `git merge-base origin/develop origin/<rama>`.
4. Archivos por commit: `git show --stat <sha>`; clasificar en productivo, configuración, tests, build/librerías.
5. Conflictos sin tocar nada: `git merge-tree --write-tree --name-only --merge-base=<base> origin/develop <sha>`.
6. Si la funcionalidad agrega variables de entorno, revisar la IaC: si no existen, confirmar que los valores por defecto equivalen a la configuración actual.

## Ejecución
1. Rama nueva desde develop **sin upstream heredado**: `git checkout -b <rama> origin/develop --no-track`.
2. `git cherry-pick -n <sha>` (aplica sin commitear).
3. Conflictos: conservar lo de develop (imports de Jackson 3, APIs migradas) y agregar solo lo nuevo de la funcionalidad. Verificar que no queden `com.fasterxml.jackson.core|databind`, `JsonProcessingException` ni `@MockBean` en los archivos traídos.
4. Descartar lo que no se pidió: cambios de `build.gradle`/lockfiles de la rama antigua y tests nuevos no solicitados (`git rm --cached` + borrar). Mantener ajustes mínimos de tests existentes si un cambio de constructor los rompe.
5. Validar: `./gradlew clean build` sin cambios en lockfiles y E2E diferencial (develop vs. rama) solo de los escenarios afectados, más un escenario que demuestre la corrección.
6. Commit conservando autoría y origen:
   ```powershell
   git commit --author="<Autor> <email>" -m "<mensaje original>" -m "(cherry picked from commit <sha-completo>)"
   ```
7. Push con `git push -u origin <rama>` (lo hace el usuario salvo orden explícita) y PR a develop.

## Descripción del PR
Contexto (rama origen, motivo por el que no se desplegó), cambios por archivo, tabla de propiedades nuevas con valores por defecto, resolución de conflictos, validación con números e impacto en IaC.
