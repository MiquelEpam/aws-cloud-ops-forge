# Runbook: RDS down / DB connections failing

## Señales típicas

- Errores 5xx en la API
- Timeouts al conectar a DB
- Alarmas de RDS (CPU, storage, connections) si están configuradas

## Triage (primeros 5 minutos)

1. Confirmar impacto: ¿todas las rutas o solo endpoints que tocan DB?
2. Revisar logs de la app (CloudWatch log group `/project/env/app`).
3. Revisar estado de RDS en consola (o CLI) y eventos recientes.

## Hipótesis comunes

- Saturación de conexiones
- Storage full
- Cambios de seguridad (SG) bloqueando tráfico
- Failover/maintenance en curso

## Mitigación

- Si es **conexiones**: reducir carga (rate limit), aumentar pool o escalar app temporalmente.
- Si es **SG**: verificar que RDS permite `5432` desde el SG de la app.
- Si es **storage**: liberar espacio / aumentar storage.

## Recuperación y follow-up

- Documentar línea temporal y señales.
- Añadir/ajustar alarmas para detección más temprana.
- Revisar runbook con aprendizajes.

