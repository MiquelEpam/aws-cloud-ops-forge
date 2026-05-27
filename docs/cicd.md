# CI/CD (CodePipeline + CodeBuild)

Este repo define el pipeline como IaC en `infra/cloudformation/80-cicd-codepipeline.yaml`.

## Filosofía “dry”

- El pipeline está listo para **compilar/lint/test** la demo API.
- No incluye despliegue automático por defecto para evitar cambios reales en AWS.
- Si quieres añadir un stage de deploy, la recomendación es hacerlo como **stage opcional** y controlado por parámetros.

## Fuente (Source) y credenciales

La plantilla usa un **SourcePlaceholder** (S3) para evitar guardar credenciales/token en el repo.

Opciones reales habituales:

- **GitHub**: conectar CodePipeline con GitHub (vía conexión/CodeStar Connections) y restringir repos/branch.
- **CodeCommit**: repositorio en AWS para entornos cerrados.

## BuildSpec

`ci/buildspec.yml`:
- instala dependencias
- ejecuta `ruff`
- ejecuta `pytest`

## Buenas prácticas

- Separar roles de `CodePipeline` y `CodeBuild`.
- Artefactos cifrados (S3 SSE-KMS).
- Logs en CloudWatch con retención.
- Branch protection + PR checks (si GitHub).

