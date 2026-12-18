# Tests en Quarkus (imperativo)
Reglas generales en `test-strategy` y `test-imperative`. Verificar en quarkus.io/guides/getting-started-testing.
| Capa | Herramientas |
|---|---|
| Use case / dominio | JUnit 5 + Mockito, sin Quarkus |
| Recurso REST y aplicación | `@QuarkusTest` + REST Assured; Dev Services levanta la base y el broker en contenedores |
| Artefacto construido | `@QuarkusIntegrationTest` (JAR, ejecutable nativo o imagen de contenedor): caja negra, perfil `prod` por defecto |
## Patrones
- `@QuarkusTest` arranca la aplicación una vez para todos los tests; un perfil distinto (`QuarkusTestProfile`) provoca un reinicio: agrupar tests por perfil.
- `@InjectMock` (`quarkus-junit-mockito`) para simular beans CDI.
- Datos: `@TestTransaction` revierte los cambios de la base al final del test; `@Transactional` los deja persistentes.
- Recursos externos: `QuarkusTestResourceLifecycleManager` con `@WithTestResource` o Dev Services.
- `@QuarkusIntegrationTest` se ejecuta en la fase de integración (Gradle: `quarkusIntTest`, fuentes en `src/integrationTest/java`; Maven: Failsafe). No se ejecuta en la misma fase que `@QuarkusTest`.
- Un `@QuarkusIntegrationTest` que extiende un `@QuarkusTest` reutiliza los mismos escenarios contra el artefacto, pero no puede inyectar beans.
- REST Assured: validar status y `body(...)` con el contrato exacto; sin `assert` de Java.
