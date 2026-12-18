# Tests en Quarkus reactivo
Reglas generales en `test-strategy` y `test-reactive`. Complementa `stack-quarkus/references/testing.md`.
## Herramientas
- Dominio y casos de uso: JUnit 5 + Mockito, verificando el `Uni`/`Multi` con `UniAssertSubscriber` / `AssertSubscriber` (`io.smallrye.mutiny.helpers.test`), sin Quarkus.
- Con Hibernate Reactive y Vert.x: extensión `quarkus-test-vertx`, con `@RunOnVertxContext` y `UniAsserter` para ejecutar y verificar en el contexto correcto. **Verificar la API vigente en la guía de Hibernate Reactive del release usado antes de escribir estos tests.**
- Recursos REST: `@QuarkusTest` + REST Assured, igual que en imperativo.
- Artefacto construido: `@QuarkusIntegrationTest`.
## Patrones
- `uni.subscribe().withSubscriber(UniAssertSubscriber.create()).awaitItem().assertItem(...)` para éxito; `.awaitFailure().assertFailedWith(Tipo.class)` para el error exacto.
- Probar separadamente: ítem, ítem nulo/vacío y fallo.
- Verificar que el flujo no se ejecuta hasta suscribirse cuando el diseño lo exige.
- `awaitItem()` con timeout acotado; sin `sleep`.
- Simular puertos con Mockito devolviendo `Uni.createFrom().item(...)` o `Uni.createFrom().failure(...)`.
