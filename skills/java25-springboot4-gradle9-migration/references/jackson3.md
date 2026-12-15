# Jackson 3 en la migración
## Cambios obligados
- Imports `com.fasterxml.jackson.core|databind|dataformat` → `tools.jackson.*`. Las anotaciones siguen en `com.fasterxml.jackson.annotation`.
- `JsonProcessingException` → `tools.jackson.core.JacksonException` (unchecked). En tests, simular con `InvalidDefinitionException.class`.
- `lombok.config`: `lombok.jacksonized.jacksonVersion += 3`. Verificar la versión mínima de Lombok que soporta `@Jacksonized` con Jackson 3.
- BOMs en `subprojects` (excepto `model` y `usecase`): `ext['jackson-2-bom.version']`, `ext['jackson-bom.version']` y `enforcedPlatform` de ambos. Jackson 2 sigue llegando por transitivas.
## Valores por defecto distintos (riesgo de contrato)
No rompen la compilación; cambian la salida.
- `MapperFeature.SORT_PROPERTIES_ALPHABETICALLY` activo: JSON y XML salen en orden alfabético.
- `XmlWriteFeature.WRITE_NULLS_AS_XSI_NIL` activo: nulos en XML como `xsi:nil="true"`.
- Validar con cada proveedor externo.
- Si se cambia el orden del JSON, hacerlo en el mapper de Spring **y** en los codecs del WebClient a la vez. Si no, se rompe la firma AWS SigV4 (el body firmado y el enviado difieren).
Confirmar estos valores contra las notas de versión de Jackson 3 el día de la migración.
