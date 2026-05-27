# Compliance (GDPR / DORA) con AWS

> Esta guía no sustituye asesoramiento legal. Es un “blueprint” técnico de controles/evidencias.

## Objetivo

Mantener **trazabilidad**, **seguridad**, **retención** y **capacidad de respuesta** con evidencias auditables.

## GDPR (orientación práctica)

Aspectos típicos a cubrir:

- **Minimización**: no loggear PII innecesaria.
- **Acceso**: IAM least privilege + trazabilidad.
- **Retención**: políticas claras de logs y datos (S3 lifecycle, CloudWatch retention).
- **Cifrado**: at-rest (KMS) y in-transit (TLS).
- **Breach response**: runbooks + tiempos de respuesta + comunicación.

Evidencias técnicas en este repo:

- CloudTrail habilitado (`infra/cloudformation/60-audit-cloudtrail.yaml`)
- S3 con cifrado y versionado (`infra/cloudformation/20-storage.yaml`)
- RDS cifrado y backups (`infra/cloudformation/30-data-rds.yaml`)
- Retención en CloudWatch Logs (`infra/cloudformation/50-serverless-lambda.yaml`, `70-monitoring-cloudwatch.yaml`)

## DORA (resiliencia operacional)

Controles frecuentes:

- **Observabilidad**: métricas, alertas, dashboards, logs.
- **Gestión de cambios**: CI/CD, revisiones, aprobaciones.
- **Respuesta a incidentes**: runbooks, on-call, postmortems.
- **Continuidad**: backups, pruebas de restore, RTO/RPO documentados.

Evidencias técnicas en este repo:

- CloudWatch alarms/dashboards (`infra/cloudformation/70-monitoring-cloudwatch.yaml`)
- CI con CodePipeline/CodeBuild (`infra/cloudformation/80-cicd-codepipeline.yaml`, `ci/buildspec.yml`)
- Runbooks (`docs/runbooks/`)

## CloudTrail como “fuente de verdad”

Recomendaciones:

- **Multi-region** y con **Global Service Events**
- **Log file validation**
- Bucket dedicado con SSE-KMS + versionado
- Control de acceso al bucket (policy específica)

## Retención y costes

- CloudTrail/S3/CloudWatch pueden generar costes si se aplican.
- En labs, ajustar:
  - retención de CloudWatch
  - lifecycle de S3
  - habilitación por entornos

