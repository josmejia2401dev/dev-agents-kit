# Entorno y notas operativas (Windows)
## Herramientas
- Guardar `wiremock.jar` y un venv de Python con `moto[server]` en una carpeta de caché del usuario (por ejemplo `%USERPROFILE%\.cache\e2e-tools\`).
- Puertos de referencia: base `:8081`, candidata `:8080`, WireMock `:8089`, Moto `:5000`. Ajustar si colisionan.
- Con Docker disponible, LocalStack o Testcontainers sustituyen a Moto.
## Notas
- Usar `127.0.0.1`, no `localhost`: `localhost` resuelve primero a IPv6 y cada llamada a Moto tarda unos 4 s.
- Moto deja entradas huérfanas en los índices secundarios al borrar ítems: recrear las tablas en cada escenario.
- Esperar ~2 s entre pasos cuando el servicio actualiza estado con una suscripción asíncrona "disparar y olvidar".
- No lanzar dos runners a la vez contra los mismos dobles; verificar procesos antes de relanzar.
- WireMock cierra conexiones inactivas a los 30 s. Para medir pools (`maxIdleTime`), arrancarlo con `--jetty-idle-timeout 600000` y contar conexiones `Established` por proceso.
- Si `moto_server.exe` no existe en el venv, usar `python -m moto.server`.
- Logs en UTF-8: arrancar el jar con `-Dfile.encoding=UTF-8 -Dstdout.encoding=UTF-8`.
