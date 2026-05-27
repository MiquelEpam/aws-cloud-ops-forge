# aws-cloud-ops-forge

Proyecto demostrativo (plantillas + documentación) para **diseñar y operar** infraestructura en AWS con foco en:

- **Core AWS**: EC2, S3, RDS, Lambda
- **Networking**: VPC, subnets, security groups, endpoints
- **Seguridad**: IAM least-privilege, cifrado con KMS, hardening de SG, auditabilidad
- **Compliance**: GDPR / DORA (CloudTrail como fuente de evidencias)
- **IaC**: **AWS CloudFormation** (stacks por dominios)
- **CI/CD**: **AWS CodePipeline/CodeBuild** + Git (pipeline definido como IaC)
- **Observabilidad**: **CloudWatch** (logs/metrics/alarms/dashboards) + guías opcionales para Prometheus, Datadog y New Relic
- **Operación**: runbooks, incident response, on-call, calidad/zero-defect

> Este repo está pensado para ser **“dry”**: no aplica nada por defecto. Todas las plantillas se pueden validar/lintar, y la demo API se puede ejecutar localmente.

## Contenido

- `infra/cloudformation/`: stacks CloudFormation (network, security, storage, rds, ec2/alb, lambda, cloudtrail, cloudwatch, cicd)
- `services/demo_api/`: API de ejemplo en Python (FastAPI) con métricas/logging/tracing opcional
- `ci/`: `buildspec.yml` para CodeBuild
- `docs/`: arquitectura, seguridad, compliance, observabilidad y runbooks
- `observability/`: assets locales (Prometheus/Grafana) para practicar instrumentación

## Cómo usarlo (sin desplegar)

### Validar plantillas (opcional)

Si tienes `cfn-lint` instalado:

```bash
python -m pip install cfn-lint
cfn-lint infra/cloudformation/*.yaml
```

### Ejecutar la demo API localmente

```bash
cd services/demo_api
python -m venv .venv
source .venv/bin/activate
python -m pip install -U pip
pip install -r requirements.txt
uvicorn app.main:app --reload
```

Endpoints:
- `GET /health`
- `GET /orders`
- `GET /metrics`

## Docs principales

- `docs/architecture.md`
- `docs/security.md`
- `docs/compliance-gdpr-dora.md`
- `docs/observability.md`
- `docs/agile-and-quality.md`
- `docs/runbooks/`
