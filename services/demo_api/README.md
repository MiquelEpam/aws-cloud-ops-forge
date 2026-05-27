# demo-api (FastAPI)

API mínima para practicar:
- logging estructurado (JSON)
- métricas Prometheus (`/metrics`)
- runbooks/alerting basados en señales

## Ejecutar local

```bash
python -m venv .venv
source .venv/bin/activate
python -m pip install -U pip
pip install -r requirements.txt
uvicorn app.main:app --reload
```

## Tests + lint

```bash
pip install -e ".[dev]"
ruff check .
pytest -q
```

