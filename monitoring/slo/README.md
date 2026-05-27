# SLO / SLI (demo)

## Config

- `monitoring/slo/slo.yaml`: SLIs y SLOs (ejemplo) orientados a New Relic NRQL.

## Error budget

```bash
python3 -m venv .venv && source .venv/bin/activate
pip install -r requirements.txt
python3 scripts/slo/error_budget.py --slo availability_30d
```

## Burn rate (referencia)

En producción, se recomienda alertar por *burn rate* (rápido/lento) en ventanas
por ejemplo 5m/1h y 1h/6h, y rutar a Opsgenie con severidad según impacto.

