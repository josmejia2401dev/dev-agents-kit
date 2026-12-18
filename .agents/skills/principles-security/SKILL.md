---
name: principles-security
description: Reglas de seguridad aplicadas a servicios y APIs en cualquier stack (OWASP, secretos, validación, enmascarado, dependencias). Usar al escribir o revisar código nuevo, configuración o integraciones.
---
# Seguridad por defecto
## Entrada y salida
- Validar en el borde (entry point): tipo, longitud, rango y formato. Rechazar, no "limpiar".
- Consultas parametrizadas; nunca concatenar entrada en SQL, comandos, rutas, expresiones o plantillas.
- Respuestas de error sin stack trace, rutas internas ni mensajes de la librería. El detalle va al log.
- No deserializar tipos arbitrarios; DTOs explícitos con campos permitidos.
## Secretos y datos sensibles
- Secretos solo en variables de entorno o un gestor (vault). Nunca en código, `application.*`, tests, logs ni mensajes de commit.
- Enmascarar en logs y reportes: documentos, cuentas, tarjetas, teléfonos, emails, tokens y cabeceras `Authorization`.
- Si aparece un secreto en la conversación o el repo, recomendar revocarlo.
## Acceso
- Mínimo privilegio en roles, permisos de cloud y usuarios de base de datos.
- Autorización en cada operación, no solo en la ruta. Verificar que el recurso pertenece al usuario (IDOR).
- Contenedores sin root. TLS en toda comunicación externa, sin desactivar la verificación de certificados.
## Integraciones
- Timeouts de conexión, lectura y escritura en todo cliente externo; límites de tamaño de payload.
- Reintentos solo en operaciones idempotentes.
- Firmas y cifrado: serializar el body con el mismo mecanismo que lo firma.
## Dependencias
- Versión verificada en el repositorio oficial. Sin dependencias abandonadas.
- Lockfiles versionados. CVE de severidad alta o crítica se corrigen con `dependency-cve-remediation`.
## OWASP (referencia rápida)
Control de acceso roto, fallas criptográficas, inyección, diseño inseguro, configuración incorrecta, componentes vulnerables, fallas de autenticación, integridad de datos, logging insuficiente, SSRF.
## Revisión rápida
- [ ] Toda entrada externa validada en el borde.
- [ ] Sin secretos ni datos sensibles en claro.
- [ ] Timeouts explícitos en clientes externos.
- [ ] Errores sin detalle interno.
- [ ] Dependencias nuevas verificadas.
