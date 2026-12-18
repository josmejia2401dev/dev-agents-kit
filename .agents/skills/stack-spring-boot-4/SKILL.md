---
name: stack-spring-boot-4
description: Convenciones de Spring Boot 4.x (Spring Framework 7, Jackson 3, starters modulares). Usar cuando el proyecto use Spring Boot 4.x.
---
# Spring Boot 4.x
Se combina con `stack-spring-webflux` o `stack-spring-mvc`. Contrastar los detalles con las notas de versión oficiales: pueden cambiar entre menores.
## Señales
Plugin `org.springframework.boot` 4.x o BOM 4.x; imports `tools.jackson.*`; starters modulares (`spring-boot-webflux-test`, etc.).
## Convenciones
- Jackson 3: `tools.jackson.*`; excepciones `JacksonException` (unchecked). Las anotaciones siguen en `com.fasterxml.jackson.annotation`.
- Valores por defecto de Jackson 3 distintos (orden alfabético de propiedades, `xsi:nil` para nulos en XML): un cambio de mapper debe aplicarse también al codec del cliente HTTP para no romper firmas ni contratos.
- Mocks de beans: `@MockitoBean` / `@MockitoSpyBean`. `@MockBean` / `@SpyBean` ya no existen.
- Slice web reactivo: `org.springframework.boot.webflux.test.autoconfigure.WebFluxTest` con `spring-boot-webflux-test`.
- AOP: `spring-boot-starter-aspectj` en lugar de `spring-boot-starter-aop`.
- Resilience4j: artefacto para Boot 4 (`resilience4j-spring-boot4`).
- `spring-boot-devtools` como `developmentOnly`, para que no entre en el artefacto.
- Si un servicio ya usa Lombok con Jackson 3, configurar `lombok.jacksonized.jacksonVersion += 3`.
## Verificación
- [ ] Sin `com.fasterxml.jackson.core|databind|dataformat` en código nuevo.
- [ ] Sin `@MockBean`/`@SpyBean` en tests nuevos.
- [ ] Sin `devtools` en el artefacto.
