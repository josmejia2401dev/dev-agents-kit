---
name: git-workflow
description: Reglas de commits, ramas, cherry-pick, lockfiles y push del repositorio. Usar cuando se pida commitear, crear una rama, hacer cherry-pick o preparar un push.
---
# Flujo Git
`<base>` es la rama de integración del proyecto (`develop`, `main` o `trunk`); confirmarla con el repositorio.
## Reglas
- **Commit solo si se solicita.** Tipos: `feat` | `fix` | `docs` | `style` | `refactor` | `test`. Si la tarea pide otro tipo, informarlo y usar uno permitido.
- **Push solo con orden explícita en ese mismo mensaje.** Sin ella, entregar el comando para que lo ejecute el usuario.
- **Historia publicada**: nunca `--amend`, `rebase` ni `push --force` sobre commits ya subidos. Las correcciones van en commits nuevos.
- **Lockfiles** se commitean junto al cambio de dependencias que los genera.
- **No se versionan**: `AGENTS.md`, `.agents/`, `e2e/`.
## Ramas nuevas
`git checkout -b <rama> origin/<base> --no-track` (sin upstream heredado, para que el primer push no apunte a la base). Primer push: `git push -u origin <rama>`.
## Cherry-pick
Conservar autoría y referencia al commit original:
```powershell
git commit --author="<Autor> <email>" -m "<mensaje>" -m "(cherry picked from commit <sha-completo>)"
```
## Antes de commitear
- `git diff --cached --stat` solo con archivos de la tarea.
- Revertir archivos reescritos por herramientas (por ejemplo, solo cambios de fin de línea).
## Credenciales
Git Credential Manager o `gh auth login`. Con varias cuentas, fijar el usuario en la URL del remoto (`https://<usuario>@host/...`). No aceptar ni repetir tokens.
