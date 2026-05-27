import base64
import json
import os
import urllib.request
from typing import Any, Dict


def _opsgenie_request(url: str, api_key: str, payload: Dict[str, Any]) -> Dict[str, Any]:
    body = json.dumps(payload).encode("utf-8")
    req = urllib.request.Request(
        url=url,
        data=body,
        headers={
            "Content-Type": "application/json",
            "Authorization": f"GenieKey {api_key}",
        },
        method="POST",
    )
    with urllib.request.urlopen(req, timeout=10) as resp:
        data = resp.read().decode("utf-8")
        return {"status": resp.status, "body": data}


def _normalize_alarm_event(event: Dict[str, Any]) -> Dict[str, Any]:
    # Handles both SNS->Lambda and direct invocation for testing.
    if "Records" not in event:
        return {"raw": event}

    record = event["Records"][0]
    if record.get("EventSource") != "aws:sns":
        return {"raw": event}

    message = record.get("Sns", {}).get("Message", "")
    try:
        return json.loads(message)
    except Exception:
        return {"message": message}


def handler(event: Dict[str, Any], context: Any) -> Dict[str, Any]:
    api_key = os.environ.get("OPSGENIE_API_KEY", "")
    if not api_key:
        raise RuntimeError("Missing OPSGENIE_API_KEY env var")

    region = os.environ.get("OPSGENIE_REGION", "us")
    # us: api.opsgenie.com, eu: api.eu.opsgenie.com
    api_host = "api.eu.opsgenie.com" if region.lower() == "eu" else "api.opsgenie.com"
    api_url = f"https://{api_host}/v2/alerts"

    team = os.environ.get("OPSGENIE_TEAM", "")
    priority = os.environ.get("OPSGENIE_PRIORITY", "P3")

    alarm = _normalize_alarm_event(event)

    alarm_name = (
        alarm.get("AlarmName")
        or alarm.get("alarmName")
        or alarm.get("Trigger", {}).get("MetricName")
        or "cloudwatch-alarm"
    )
    alarm_desc = alarm.get("AlarmDescription") or alarm.get("alarmDescription") or ""
    new_state = alarm.get("NewStateValue") or alarm.get("newStateValue") or "UNKNOWN"
    reason = alarm.get("NewStateReason") or alarm.get("newStateReason") or ""

    # Dedupe key: stable per alarm; lets Opsgenie group repeats.
    alias = f"cloudwatch::{alarm_name}"

    details = {
        "state": new_state,
        "reason": reason[:2000],
        "alarm": json.dumps(alarm)[:4000],
    }

    payload: Dict[str, Any] = {
        "message": f"[CloudWatch] {alarm_name} -> {new_state}",
        "alias": alias,
        "description": (alarm_desc + "\n" + reason).strip()[:15000],
        "details": details,
        "priority": priority,
        "tags": ["cloudwatch", "aws", "sre-demo"],
    }
    if team:
        payload["responders"] = [{"type": "team", "name": team}]

    result = _opsgenie_request(api_url, api_key, payload)
    return {"ok": True, "opsgenie": result}

