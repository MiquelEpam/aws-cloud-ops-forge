# Alerting best practices (SRE)

## Objetivo

Reducir ruido y asegurar que cada alerta tenga:
- **Acción clara**
- **Owner** y ruta de escalado
- **Severidad** consistente
- **Runbook** enlazado

## Diseño de alertas

- **Alertar síntomas, no causas**: p. ej. SLO burn rate, error rate, latencia.
- **Evitar paging por métricas “vanity”** (CPU baja/alta sin impacto).
- **Ventanas y debounce**: evita “flapping” con `for:` / evaluation windows.
- **Severidad por impacto**:
  - P1: caída o corrupción de datos.
  - P2: degradación severa.
  - P3: degradación menor / riesgo.
  - P4/P5: ticket / backlog.

## Reducción de ruido (Opsgenie)

- **Dedupe** por `alias` estable (ejemplo: `cloudwatch::<alarm_name>`).
- **Auto-close**/resolve cuando el estado vuelve a OK (si se implementa update/close).
- **Routing rules** por servicio y severidad.
- **Schedules** con cobertura y escalations en pasos.

## Checklist por alerta

- ¿Qué acción toma el on-call?
- ¿Cómo validar mitigación?
- ¿Cuál es el impacto si se ignora 1h?
- ¿Hay dashboard y logs enlazados?
- ¿Hay owner / equipo?

