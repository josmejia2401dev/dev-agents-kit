---
name: port-feature-branch
description: Llevar a la rama base solo el código productivo de una rama antigua (creada sobre una base anterior), sin cambios de librerías ni historia obsoleta. Usar cuando una funcionalidad quedó en una rama que no se pudo desplegar.
---
# Portar cambios de una rama antigua a la rama base
`<base>` es la rama de integración (`develop`, `main` o `trunk`). **La base prima**: es la que funciona. De la rama antigua solo se trae el código productivo de la funcionalidad. Reglas Git en `git-workflow`.
## Diagnóstico (solo lectura)
1. `git fetch origin` (lo ejecuta el usuario si el agente no tiene credenciales).
2. Commits pendientes: `git log --oneline --no-merges origin/<base>..origin/<rama>`.
3. Base común: `git merge-base origin/<base> origin/<rama>`.
4. Archivos por commit: `git show --stat <sha>`; clasificar en productivo, configuración, tests y build.
5. Conflictos sin tocar nada: `git merge-tree --write-tree --name-only --merge-base=<ancestro> origin/<base> <sha>`.
6. Si agrega variables de entorno, revisar la IaC y confirmar que los defaults equivalen a la configuración actual.
## Ejecución (tras aprobación)
1. `git checkout -b <rama-nueva> origin/<base> --no-track`.
2. `git cherry-pick -n <sha>`.
3. Conflictos: conservar lo de la base (imports y APIs de las versiones actuales) y agregar solo lo nuevo. Verificar que no entren imports ni APIs de otra generación de librerías.
4. Descartar lo no pedido: build, lockfiles y tests nuevos no solicitados. Mantener ajustes mínimos de tests existentes si un cambio de constructor los rompe.
5. Validar con `delivery-checklist` y E2E diferencial (base vs. rama) de los escenarios afectados, más uno que demuestre la corrección.
6. Commit con `--author` y `(cherry picked from commit <sha-completo>)`.
7. Push lo hace el usuario salvo orden explícita. PR a la base.
## Descripción del PR
Contexto (rama origen y motivo), cambios por archivo, tabla de propiedades nuevas con defaults, resolución de conflictos, validación con números e impacto en IaC.
