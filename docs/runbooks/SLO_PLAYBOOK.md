# SLO playbook

## Señales

- **Disponibilidad** (éxitos vs fallos)
- **Latencia** (p95/p99)
- **Errores** (4xx/5xx, excepciones)

## Respuesta ante burn rate alto

1) Confirmar: ¿es real o un falso positivo?
2) Mitigar: rollback, escala, degradación controlada, feature flags.
3) Diagnosticar: logs (ELK), métricas (CloudWatch/New Relic), cambios recientes (CloudTrail).
4) Comunicación: status page / stakeholders según severidad.
5) Post-incident: RCA, acciones correctivas y mejora de alertas.

## Error budgets

- Si el error budget se consume rápido, priorizar fiabilidad sobre features.
- Usar el budget como “mecanismo de decisión” para cambios de riesgo.

