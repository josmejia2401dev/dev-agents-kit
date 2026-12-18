<!-- Plantilla para una skill nueva. Copiar a .agents/skills/<prefijo>-<nombre>/SKILL.md y borrar este comentario.
Prefijos: stack- (framework), lang- (lenguaje), build- (herramienta de build), test- (pruebas), arch- (arquitectura),
principles- (principios transversales), quality- (herramienta de calidad, con el lenguaje al final: quality-<herramienta>-<lenguaje>), workflow- (flujo de trabajo).
Reglas: ≤2,5 KB; detalle largo en references/; una skill agnóstica no nombra frameworks; sin nombres de empresa. -->
---
name: <prefijo>-<nombre>
description: <Qué cubre en una frase>. Usar cuando <señal concreta que activa la skill>. No usar para <skill vecina>.
---
# <Título>
## Señales de detección
<Archivos, dependencias o imports que indican que aplica. Añadir la misma fila en stack-detection.>
## Reglas
- <Imperativas, verificables, sin relleno.>
## Convenciones del stack
<Estilo y ubicación de clases, configuración, errores, logs.>
## Pruebas
<Herramientas y patrones; detalle en references/testing.md.>
## Verificación
- [ ] <Criterio comprobable>
