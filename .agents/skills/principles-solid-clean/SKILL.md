---
name: principles-solid-clean
description: Criterios aplicables de SOLID, Clean Code, KISS, DRY y YAGNI para escribir y revisar código nuevo en cualquier lenguaje. Usar al diseñar, implementar o revisar código nuevo.
---
# SOLID, Clean Code, KISS, DRY, YAGNI
Aplican al código nuevo y al que la tarea ya modifica. No justifican reescribir código existente (ver `scope-and-regression-guard`).
## SOLID
| Principio | Criterio | Señal de violación |
|---|---|---|
| S | Una clase tiene una razón de cambio | El nombre lleva "And", "Manager" o "Util" genérico; mezcla reglas de negocio con I/O |
| O | Se extiende agregando, no editando | Cadenas de `if/else` o `switch` por tipo que crecen con cada caso |
| L | Un subtipo sustituye al tipo base sin sorpresas | Subclases que lanzan "no soportado" |
| I | Interfaces pequeñas y por cliente | Implementaciones con métodos vacíos |
| D | El negocio depende de abstracciones (puertos) | `new` de clientes concretos dentro del dominio |
## Clean Code
- Nombres que dicen la intención; sin abreviaturas ni comentarios que repitan el código.
- Métodos de una responsabilidad: extraer si pasan de ~20 líneas o 3 parámetros y mejora la lectura.
- Guard clauses en lugar de anidar. Sin parámetros booleanos que cambian el comportamiento.
- Sin números ni textos mágicos repetidos: constantes con nombre.
- Errores con excepciones del dominio, no códigos de retorno. Sin `catch` vacíos ni excepciones genéricas.
- Inmutabilidad por defecto en modelos y colecciones (copias defensivas).
## KISS
La solución más simple que cumple el requisito actual. Si hay dos opciones equivalentes, elegir la que tiene menos piezas.
## DRY
Una sola fuente por regla o constante. Extraer **tras la tercera repetición** y solo si las copias cambian por la misma razón. Dos fragmentos parecidos que evolucionan distinto no se unifican.
## YAGNI
Sin parámetros, capas, interfaces con una sola implementación sin motivo de aislamiento, ni configuración "por si acaso". Se implementa lo que pide la tarea.
## Revisión rápida
- [ ] Cada clase y método tiene una responsabilidad nombrable en una frase.
- [ ] Ninguna abstracción nueva sin dos usos reales o un puerto de aislamiento.
- [ ] Sin duplicación de reglas de negocio.
- [ ] Nada fuera del alcance pedido.
