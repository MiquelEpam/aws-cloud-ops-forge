# ELK (self-managed, referencia)

Este repo incluye un camino **self-managed** de ELK en AWS (ECS/Fargate) para poder
demostrar ingestión, dashboards y alerting sin depender de un vendor.

## Acceso

El módulo Terraform `infra/terraform/modules/elk` expone:
- Kibana (ALB listener 5601)
- Elasticsearch (ALB listener 9200)

Por defecto el ALB es **interno**. Define `elk_allowed_ingress_cidrs` en `terraform.tfvars`
o accede mediante bastion/SSM (recomendado en entornos reales).

## Ingesta desde CloudWatch Logs

El módulo soporta (opcional) `create_log_ingest_lambda=true` con una suscripción
de CloudWatch Logs hacia una Lambda que hace bulk insert en Elasticsearch.

Para mantener el ejemplo simple, este camino está pensado para un único log group
de “demo-service”. En producción, preferirías Firehose u OpenTelemetry Collector.

