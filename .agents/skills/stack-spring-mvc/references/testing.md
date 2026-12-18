# Tests en Spring MVC
Reglas generales en `test-strategy` y `test-imperative`.
| Capa | Herramientas |
|---|---|
| Use case / dominio | JUnit 5 + Mockito, sin Spring |
| Controlador | `@WebMvcTest` + `MockMvc` + `@MockitoBean` (o `@MockBean` si el módulo ya lo usa) |
| Persistencia | `@DataJpaTest` o `@JdbcTest` con base real en contenedor (Testcontainers) |
| Cliente externo | `MockRestServiceServer` o `MockWebServer` |
| Aplicación completa | `@SpringBootTest` con puerto aleatorio, solo para flujos críticos |
## Paquetes según la versión
- Boot 3: `org.springframework.boot.test.autoconfigure.web.servlet.WebMvcTest`.
- Boot 4: verificar el paquete y el starter de test en las notas de versión.
## Patrones
- `MockMvc`: `.andExpect(status().isBadRequest())` y `jsonPath(...)` para el contrato exacto.
- Transacciones: `@Transactional` en el test hace rollback; con contenedor efímero basta recrear datos.
- Sin `Thread.sleep`; asincronía real con `Awaitility`.
