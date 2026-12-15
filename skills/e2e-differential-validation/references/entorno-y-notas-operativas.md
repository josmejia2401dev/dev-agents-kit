# Entorno y notas operativas (Windows)
## Herramientas
- Herramientas locales en `%USERPROFILE%\.cache\coalternativas-e2e\` (`wiremock.jar`, venv de Python con `moto[server]`). Ajustar la ruta si el servicio usa otra.
- Puertos de referencia: base `:8081`, candidata `:8080`, WireMock `:8089`, Moto `:5000`.
- Con Docker disponible, LocalStack o Testcontainers sustituyen a Moto.
## Notas
- Usar `127.0.0.1`, no `localhost`: `localhost` resuelve primero a IPv6 y cada llamada a Moto tarda unos 4 s.
- Moto deja entradas huérfanas en los GSI al borrar ítems: recrear las tablas en cada escenario.
- Esperar ~2 s entre pasos cuando el servicio actualiza estado con `.subscribe()` asíncrono.
- No lanzar dos runners a la vez contra los mismos dobles; verificar procesos antes de relanzar.
- WireMock cierra conexiones inactivas a los 30 s. Para medir pools (`maxIdleTime`), arrancarlo con `--jetty-idle-timeout 600000` y contar conexiones `Established` por proceso.
- Si `moto_server.exe` no existe en el venv, usar `python -m moto.server`.
- Logs en UTF-8: arrancar el jar con `-Dfile.encoding=UTF-8 -Dstdout.encoding=UTF-8`.
