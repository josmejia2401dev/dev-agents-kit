---
name: arch-hexagonal
description: Ubicar clases por capa y verificar la dirección de dependencias en una Arquitectura Hexagonal (puertos y adaptadores), independiente del lenguaje y del framework. Usar al crear clases o revisar fugas entre capas.
---
# Arquitectura Hexagonal (puertos y adaptadores)
## Capas y dependencias
| Capa | Contiene | Depende de |
|---|---|---|
| Dominio (modelo) | Entidades, value objects, puertos de salida (gateways), excepciones de dominio | Solo el lenguaje base |
| Aplicación (casos de uso) | Orquestación de negocio, puertos de entrada | Dominio |
| Adaptadores de entrada | Controladores, routers, consumidores de mensajes, DTOs de entrada y salida, mappers hacia el dominio | Aplicación y dominio |
| Adaptadores de salida | Implementaciones de los puertos: HTTP, base de datos, colas, SDKs, con sus DTOs | Dominio |
| Ensamblado | Configuración e inyección de dependencias | Todas |
- Dirección: adaptadores → aplicación → dominio. Nunca al revés.
- Los nombres de módulos o paquetes varían (`domain/model`, `usecase`, `entry-points`, `driven-adapters`, o `domain`, `application`, `infrastructure`). Respetar los del proyecto.
## Reglas
- El dominio no importa frameworks, serializadores, SDKs, clientes HTTP ni DTOs de infraestructura.
- El adaptador mapea su DTO externo a un modelo del dominio en el borde; no lo expone al caso de uso.
- El caso de uso depende de puertos (interfaces), no de implementaciones.
- La traducción de errores técnicos a excepciones de dominio ocurre en el adaptador.
- La configuración de beans o instancias vive en el ensamblado, no en el dominio.
- Si el proyecto valida la arquitectura con reglas automáticas, respetarlas; no desactivarlas ni editarlas para que pasen.
## Modelado en el dominio
- Tipos inmutables para value objects, commands y results, con copias defensivas de colecciones. Usar el mecanismo del lenguaje (ver `lang-*`) o la convención que el módulo ya tenga.
- Tipos cerrados con selección por patrones cuando modelan resultados finitos y eliminan comprobaciones de tipo encadenadas (ver `lang-*`).
## Al detectar una fuga
1. Señalar archivo e import.
2. Si es código de la tarea, corregir con el mínimo cambio.
3. Si es código existente que la tarea no tocó, informarlo sin editarlo.
## Revisión rápida
- [ ] Las dependencias apuntan al dominio.
- [ ] Ningún tipo externo cruza al dominio.
- [ ] Los casos de uso dependen de puertos.
