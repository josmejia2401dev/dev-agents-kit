# Tests en Spring WebFlux
Reglas generales en `test-strategy` y `test-reactive`.
| Capa | Herramientas |
|---|---|
| Use case / dominio | JUnit 5 + Mockito + `StepVerifier`, sin Spring |
| Entry point | `@WebFluxTest` + `WebTestClient` + `@MockitoBean` (o `@MockBean` si el módulo ya lo usa) |
| Driven adapter | `MockWebServer` (OkHttp) con `WebClient` real |
| Persistencia / mensajería | Contenedores de pruebas (Testcontainers/LocalStack) si el módulo ya los usa |
## Paquetes según la versión
- Boot 3: `org.springframework.boot.test.autoconfigure.web.reactive.WebFluxTest`.
- Boot 4: `org.springframework.boot.webflux.test.autoconfigure.WebFluxTest` con `spring-boot-webflux-test`.
## Patrones
- `StepVerifier.create(flujo).expectNext(...).verifyComplete()`; `expectErrorMatches` para el tipo exacto.
- `StepVerifier.withVirtualTime(() -> flujo)` para `delay`, `timeout` y `retryWhen`.
- `WebTestClient`: `.expectStatus().isEqualTo(...)` y `.expectBody()...value(...)` con aserciones JUnit dentro; nunca `assert`.
- `MockWebServer`: encolar respuestas 200, 4xx, 5xx, cuerpo malformado y `setBodyDelay` para timeouts; verificar `takeRequest()` (path, headers, body).
- Serialización fallida: `JsonProcessingException` (Jackson 2) o `JacksonException` (Jackson 3), según la versión.
- BlockHound activo si el proyecto lo trae.
