# Plantillas oficiales de despliegue

Se copian **idénticas**. En `azure-pipelines.yml` solo cambia `country`: se conserva el valor del microservicio (`co` o `none`); si no lo tiene, `'none'`.

## deployment/Dockerfile

- Multi-stage con extracción por capas (`-Djarmode=tools ... extract --layers`) y usuario no root `appuser`.
- `#{imageDocker}#` (imagen base JDK 25, con los parches del SO) y `#{java-opts}#` (por ejemplo `-XX:MaxRAMPercentage=70`) se resuelven desde la Library de cada ambiente.
- `UseContainerSupport` está activo por defecto desde JDK 10.

```dockerfile
FROM #{imageDocker}# AS builder

RUN groupadd -r appgroup && useradd -r -g appgroup -s /bin/false appuser

WORKDIR /builder

ARG JAR_FILE=applications/app-service/build/libs/*.jar
COPY ${JAR_FILE} application.jar
RUN chown appuser:appgroup application.jar
RUN java -Djarmode=tools -jar application.jar extract --layers --destination extracted
RUN chown -R appuser:appgroup extracted

# This is the runtime container
FROM #{imageDocker}#

RUN groupadd -r appgroup && useradd -r -g appgroup -s /bin/false appuser

WORKDIR /application
VOLUME /tmp

RUN apt-get update && \
apt-get install -y curl && \
apt-get clean && \
usermod -a -G appgroup appuser && \
chown -R appuser:appgroup /tmp

COPY --from=builder --chown=appuser:appgroup /builder/extracted/dependencies/ ./
COPY --from=builder --chown=appuser:appgroup /builder/extracted/spring-boot-loader/ ./
COPY --from=builder --chown=appuser:appgroup /builder/extracted/snapshot-dependencies/ ./
COPY --from=builder --chown=appuser:appgroup /builder/extracted/application/ ./

ENV TZ=America/Bogota
ENV JAVA_OPTS="#{java-opts}#"

USER appuser
ENTRYPOINT [ "sh", "-c", "java $JAVA_OPTS  -jar application.jar" ]
```

## azure-pipelines.yml

```yaml
trigger:
  branches:
    include:
      - main
      - release
      - develop
  paths:
    exclude:
      - .azure-pipelines
      - README.md
      - azure-pipelines.yml

pr:
  branches:
    exclude:
      - '*'

pool:
  name: 'Nequi Build'

parameters:
  - name: rollbackImageTag
    displayName: "Rollback Revision o Image Tag (Sólo el tag de la imagen ejm: si la imagen es coqr-emvco-engine-ms-dev:20240730.2 el TAG es solo 20240730.2)"
    type: string
    default: 'none'

resources:
  repositories:
    - repository: devops_pipeline_ref
      type: github
      endpoint: 'NequiTI'
      name: NequiTI/devops_pipeline_ref
      ref: refs/heads/trunk

extends:
  template: master-extends.yaml@devops_pipeline_ref
  parameters:
    infra: 'ecs'
    technology: 'java-springboot-jdk-25'
    country: '<co | none>'
    arch: 'arm64'
    rollbackImageTag: ${{ parameters.rollbackImageTag }}
```

## Validación
- `git diff` contra estas plantillas: solo puede variar `country`.
- Confirmar con DevOps que `imageDocker` y `java-opts` existen en DEV, QA y PDN antes de promover.
