---
name: stack-quarkus
description: Desarrollo en Quarkus imperativo (CDI, Quarkus REST, Panache): estructura, configuración, errores y compilación nativa. Usar cuando el proyecto use Quarkus sin Mutiny. No usar para Quarkus reactivo (ver stack-quarkus-reactive).
---
# Quarkus (imperativo)
Complementos: `arch-hexagonal`, `principles-solid-clean`, `principles-security`, `test-imperative`. Verificar versiones y APIs en quarkus.io/guides; cambian entre menores.
## Señales
`io.quarkus` en el build; extensiones `quarkus-rest` o `quarkus-resteasy*`; `@QuarkusTest`; `application.properties` con `quarkus.*`.
## Modelo de ejecución
Quarkus recibe la petición en un hilo de I/O y, según la firma del método, la despacha a un worker (bloqueante) o la deja en el event loop. En Quarkus REST, un método que devuelve un tipo directo se considera bloqueante.
## Estilo
- **Inyección**: por constructor (CDI) con campos `final`. Sin `@Inject` en atributos.
- **Beans**: `@ApplicationScoped` por defecto; `@Singleton` solo si no necesita proxies. Productores `@Produces` en una clase de configuración.
- **Configuración**: `@ConfigMapping` con interfaz y valores por defecto, en lugar de `@ConfigProperty` disperso. Perfiles `%dev`, `%test`, `%prod`. Secretos solo por variables de entorno.
- **REST**: recursos delgados (`@Path`) que delegan en el caso de uso. Errores con `@ServerExceptionMapper` mapeando a la respuesta existente.
- **Validación**: Hibernate Validator (`@Valid`) en parámetros y DTOs.
- **Persistencia**: Hibernate ORM con Panache solo en el adaptador; las entidades no cruzan al dominio. Transacciones con `@Transactional` en el caso de uso.
- **Clientes**: REST Client con timeouts configurados; tolerancia a fallos con SmallRye Fault Tolerance si ya está.
- **Hilos virtuales**: `@RunOnVirtualThread` es opcional y explícito; no usarlo para trabajo de CPU. Revisar `ThreadLocal`, pinning y pools de las librerías.
- **Compilación nativa**: evitar reflexión dinámica; registrar clases necesarias con `@RegisterForReflection` solo cuando haga falta. Probar el nativo si el proyecto lo despliega.
- **Observabilidad**: logging con placeholders (JBoss Logging o SLF4J), datos sensibles enmascarados.
## Referencias
`references/testing.md`.
## Verificación
- [ ] Sin lógica de negocio en recursos REST.
- [ ] Configuración con `@ConfigMapping` y defaults equivalentes.
- [ ] Entidades de persistencia dentro del adaptador.
