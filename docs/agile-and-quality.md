# Agile y calidad (zero-defect)

## Principios operativos

- **Zero-defect culture**: prevenir rework con estándares claros y feedback temprano.
- **Definition of Done (DoD)**: no “done” si no hay tests, observabilidad básica y runbook mínimo.
- **Shift-left**: seguridad y compliance desde IaC/CI.

## DoD sugerida (ejemplo)

- PR revisada (2 eyes) y checks verdes.
- Lint + tests ejecutados en CI.
- Logging estructurado + métricas mínimas.
- Alertas básicas definidas (p. ej. 5xx, latency).
- Runbook para el fallo más probable.
- Riesgos/costes documentados.

## Trabajo en equipo (self-organizing)

- Rotación de ownership por componentes (infra, app, observabilidad).
- Rituals: planning, daily, retro, refinement.
- Comunicación: “technical concepts at all levels” (resúmenes ejecutivos + detalles técnicos).

## Soporte / procesos (L1/L2)

- **L1**: triage, recopilar señales, aplicar runbooks, escalar con contexto.
- **L2**: investigar root cause, mitigar, proponer fixes, mejorar alertas.
- Postmortem sin culpa (blameless) con acciones concretas.

