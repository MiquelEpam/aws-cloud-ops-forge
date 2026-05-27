# Runbook: API 5xx spike

## Señales típicas

- Alarma `api-5xx` (CloudWatch)
- Aumento de latencia / timeouts

## Triage

1. Confirmar si es un despliegue reciente (cambios en CI/CD).
2. Revisar logs estructurados: filtrar por `status_code >= 500` y agrupar por `path`.
3. Revisar dependencia: RDS, S3, Lambda, red.

## Mitigación rápida

- Rollback (si existe stage de deploy).
- Feature flag off (si aplica).
- Reducir presión: rate limit / degrade.

## Investigación

- Buscar exceptions correlacionadas por `request_id`.
- Revisar errores en Lambda si hay flujo asíncrono.

## Post-incident

- Añadir test de regresión.
- Ajustar alertas para reducir ruido y mejorar precisión.

