# Observabilidad

## Señales

- **Logs**: estructurados (JSON) con campos consistentes (`service`, `env`, `request_id`, `status_code`).
- **Metrics**: contadores/latencia para SLI (request rate, error rate, p95).
- **Traces**: opcional (OpenTelemetry) para dependencias y latencias.

## CloudWatch (AWS nativo)

Plantillas:

- `infra/cloudformation/70-monitoring-cloudwatch.yaml`
  - LogGroup de app
  - MetricFilter para 5xx (requiere logs estructurados)
  - Alarm + Dashboard base

Buenas prácticas:

- Retención explícita en LogGroups.
- Filtros/metric filters para señales críticas (auth failures, 5xx, timeouts).
- Alarmas con *treatMissingData* adecuado para evitar ruido.

## Prometheus (local / opcional)

La demo API expone métricas en `GET /metrics`.

En `observability/prometheus/` hay una configuración local (compose) para practicar scraping y dashboards.

## Datadog (opcional)

Patrones comunes:

- Logs: enviar stdout/stderr del servicio (agente o integración).
- Metrics: DogStatsD o OpenTelemetry.
- Traces: APM con OTLP/agent.

Checklist:

- Definir *service*, *env*, *version*.
- Alertas: 5xx rate, latency p95, saturation (CPU/mem), errores Lambda.

## New Relic (opcional)

Patrones comunes:

- Ingesta de logs + tracing (OTLP).
- Golden metrics por servicio.
- Alert policies con condiciones por entorno.

## Alerting y on-call

Recomendación de mínimos:

- **P1**: 5xx sostenido / error budget burn.
- **P2**: latencia p95 elevada sostenida.
- **P3**: degradación de dependencia (DB errors, S3 errors, Lambda errors).

Runbooks: ver `docs/runbooks/`.

