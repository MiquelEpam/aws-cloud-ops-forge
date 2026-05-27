# Seguridad (AWS)

## Principios

- **Least privilege** (IAM): roles por servicio, permisos mínimos, separación de duties.
- **Encrypt everywhere**: S3 SSE-KMS, RDS encryption, TLS en tránsito.
- **Defense in depth**: VPC segmentation, SG restrictivos, endpoints privados.
- **Auditability**: CloudTrail + retención + integridad (log file validation).

## IAM

- Evitar usuarios IAM para workloads. Preferir **roles** (EC2 instance profile, Lambda execution role, roles de CI).
- Políticas:
  - `00-foundation.yaml`: rol EC2 con acceso mínimo a SSM path del proyecto.
  - `50-serverless-lambda.yaml`: rol Lambda con logs + `s3:GetObject` sólo en el bucket requerido.
  - `80-cicd-codepipeline.yaml`: roles separados para CodeBuild y CodePipeline.

## KMS / cifrado

- `00-foundation.yaml` define keys separadas (S3 / RDS) con rotación.
- `20-storage.yaml` y `60-audit-cloudtrail.yaml` usan SSE-KMS para buckets.
- `30-data-rds.yaml` cifra RDS con KMS y activa backups.

## Security Groups

Patrón recomendado:

- **ALB SG**: entrada `80/443` desde Internet (en real, sólo `443`).
- **App SG**: entrada `8000` sólo desde SG del ALB.
- **RDS SG**: entrada `5432` sólo desde App SG (en la plantilla se deja SG creado; la regla se añade cuando se conoce el App SG).

## Secrets

- No hardcodear secrets en repositorios.
- Para labs: parámetros `NoEcho` como placeholder.
- Para real: **Secrets Manager** o **SSM SecureString** con KMS, rotación y acceso mínimo.

## Endurecimiento adicional (cuando se aplique)

- ALB HTTPS (ACM) + HSTS
- WAF (reglas managed)
- ECR scanning + SBOM en CI
- GuardDuty + Security Hub (evidencias)

