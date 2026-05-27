# New Relic

## Objetivo

- Provisionar **dashboards** y (en siguientes iteraciones) **alert policies** vía API.
- Mantener credenciales fuera del repo usando variables de entorno.

## Requisitos

- `NEW_RELIC_API_KEY`
- `NEW_RELIC_ACCOUNT_ID`

## Crear dashboard (API GraphQL)

```bash
export NEW_RELIC_API_KEY="..."
export NEW_RELIC_ACCOUNT_ID="123456"

python3 scripts/vendor/newrelic_bootstrap.py --dry-run
python3 scripts/vendor/newrelic_bootstrap.py
```

Dashboard de ejemplo:
- `monitoring/newrelic/dashboards/aws-cloud-ops-forge.json`

